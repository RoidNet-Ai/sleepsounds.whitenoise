import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:audio_session/audio_session.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';

import '../ads/ad_service.dart';
import '../firebase/firebase_service.dart';
import '../reminder/bedtime_reminder.dart';
import '../l10n/strings.dart';
import '../config/iap_config.dart';
import '../pro/pro_store.dart';
import '../review_prompt.dart';
import '../stats/sleep_stats.dart';
import '../store/app_store.dart';
import 'dsp.dart';
import 'mixer_audio_handler.dart';
import 'sound_catalog.dart';
import 'wav_writer.dart';
import 'package:clock/clock.dart';

/// Playback state exposed to the UI.
class MixerState {
  const MixerState({
    required this.volumes, // soundId -> volume 0..1 (active sounds)
    required this.playing,
    required this.preparing, // soundIds currently being generated
    required this.timerEndsAt, // null = no timer
    required this.fadeSeconds,
    this.failedId, // last sound that failed to prepare
    this.errorSeq = 0, // bumps on every prepare failure
    this.lastError, // description of the last prepare failure (diagnostics)
  });

  final Map<String, double> volumes;
  final bool playing;
  final Set<String> preparing;
  final DateTime? timerEndsAt;
  final int fadeSeconds;
  final String? failedId;
  final int errorSeq;
  final String? lastError;

  bool get hasActive => volumes.isNotEmpty;

  static const initial = MixerState(
    volumes: {},
    playing: false,
    preparing: {},
    timerEndsAt: null,
    fadeSeconds: 120,
  );

  MixerState copyWith({
    Map<String, double>? volumes,
    bool? playing,
    Set<String>? preparing,
    DateTime? Function()? timerEndsAt,
    int? fadeSeconds,
    String? Function()? failedId,
    int? errorSeq,
    String? Function()? lastError,
  }) => MixerState(
    volumes: volumes ?? this.volumes,
    playing: playing ?? this.playing,
    preparing: preparing ?? this.preparing,
    timerEndsAt: timerEndsAt != null ? timerEndsAt() : this.timerEndsAt,
    fadeSeconds: fadeSeconds ?? this.fadeSeconds,
    failedId: failedId != null ? failedId() : this.failedId,
    errorSeq: errorSeq ?? this.errorSeq,
    lastError: lastError != null ? lastError() : this.lastError,
  );
}

/// Low-level audio backend so widget/unit tests can run without platform
/// audio channels.
abstract class AudioBackend {
  /// True when at least one live player exists. After an app restart the
  /// restored mix has volumes but no players, and resume would be silent.
  bool get hasActivePlayers;

  Future<void> play(
    String soundId,
    String filePath,
    double volume,
    String title,
  );
  Future<void> setVolume(String soundId, double volume);
  Future<void> stop(String soundId);
  Future<void> pauseAll();
  Future<void> resumeAll();
  Future<void> dispose();
}

/// just_audio-backed backend: one looping player per active sound. The
/// [MixerAudioHandler] (audio_service) shows one notification for the mix and
/// keeps playback alive with the screen off.
class JustAudioBackend extends AudioBackend {
  final Map<String, AudioPlayer> _players = {};

  @override
  bool get hasActivePlayers => _players.isNotEmpty;

  @override
  Future<void> play(
    String soundId,
    String filePath,
    double volume,
    String title,
  ) async {
    final player = _players.putIfAbsent(soundId, AudioPlayer.new);
    try {
      await player.setAudioSource(AudioSource.file(filePath));
      await player.setLoopMode(LoopMode.one);
      await player.setVolume(volume);
      MixerAudioHandler.instance?.publish(playing: true);
      // Do not await: play() completes only when playback ends.
      unawaited(player.play());
    } catch (_) {
      // A failed prepare can leave the player unusable. Drop it so the next
      // tap retries with a fresh instance instead of the broken one.
      if (identical(_players[soundId], player)) {
        _players.remove(soundId);
        await player.dispose();
      }
      rethrow;
    }
  }

  @override
  Future<void> setVolume(String soundId, double volume) async {
    await _players[soundId]?.setVolume(volume);
  }

  @override
  Future<void> stop(String soundId) async {
    final p = _players.remove(soundId);
    if (p != null) {
      await p.stop();
      await p.dispose();
    }
    if (_players.isEmpty) await MixerAudioHandler.instance?.end();
  }

  @override
  Future<void> pauseAll() async {
    for (final p in _players.values) {
      await p.pause();
    }
    MixerAudioHandler.instance?.publish(playing: false);
  }

  @override
  Future<void> resumeAll() async {
    for (final p in _players.values) {
      unawaited(p.play());
    }
    MixerAudioHandler.instance?.publish(playing: true);
  }

  @override
  Future<void> dispose() async {
    for (final p in _players.values) {
      await p.dispose();
    }
    _players.clear();
  }
}

/// Provides generated, seamlessly-looping WAV files for the catalog.
class SoundFileCache {
  SoundFileCache({this.directoryProvider = getApplicationSupportDirectory});

  final Future<Directory> Function() directoryProvider;
  final Map<String, Future<String>> _inFlight = {};

  static const loopSeconds = 30;

  Future<String> fileFor(SoundDef def) {
    final fut = _inFlight.putIfAbsent(def.id,
        () => def.asset != null ? _materializeAsset(def) : _generate(def));
    // A failed generate must not poison the cache: evict it so the next tap
    // retries with a fresh render instead of replaying the same error.
    return fut.catchError((Object e) {
      if (identical(_inFlight[def.id], fut)) _inFlight.remove(def.id);
      throw e;
    });
  }

  /// Drops any cached/generated file for [def] and renders it from scratch.
  Future<String> regenerate(SoundDef def) async {
    _inFlight.remove(def.id);
    try {
      final dir = await directoryProvider();
      for (final name in [
        'loop_${def.id}_$loopSeconds.wav',
        'asset_${def.id}.ogg',
      ]) {
        final f = File('${dir.path}/$name');
        if (await f.exists()) await f.delete();
      }
    } catch (_) {}
    return fileFor(def);
  }

  /// Copies a bundled real recording to the support directory once so
  /// just_audio can play it from a file path (same path as generated loops).
  Future<String> _materializeAsset(SoundDef def) async {
    final dir = await directoryProvider();
    final path = '${dir.path}/asset_${def.id}.ogg';
    final f = File(path);
    // A truncated copy (app killed mid-write) must be re-copied.
    if (await f.exists() && await f.length() > 10 * 1024) return path;
    final data = await rootBundle.load(def.asset!);
    await f.writeAsBytes(
        data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
        flush: true);
    return path;
  }

  Future<String> _generate(SoundDef def) async {
    final dir = await directoryProvider();
    final path = '${dir.path}/loop_${def.id}_$loopSeconds.wav';
    final f = File(path);
    // Reuse only a sane file: a truncated or corrupt cache (app killed
    // mid-write, failed update) must be regenerated, not replayed forever.
    if (await f.exists() && await _isSaneWav(f)) return path;
    // Heavy DSP off the UI isolate is unnecessary at this size (30 s stereo
    // renders in well under a second), but keep it async-friendly.
    final samples = renderSeamlessStereoLoop(
      make: def.make!,
      seconds: loopSeconds,
      seed: def.id.hashCode & 0x7fffffff,
    );
    normalize(samples);
    await writeWavFile(path, samples);
    return path;
  }

  static Future<bool> _isSaneWav(File f) async {
    try {
      // Header plus at least one second of stereo 16-bit audio.
      if (await f.length() < 44 + 44100 * 2 * 2) return false;
      final raf = await f.open();
      try {
        final head = await raf.read(4);
        return String.fromCharCodes(head) == 'RIFF';
      } finally {
        await raf.close();
      }
    } catch (_) {
      return false;
    }
  }

  void invalidateForTests() => _inFlight.clear();
}

/// Central playback controller: mixing, per-sound volume, sleep timer with
/// fade-out, and persistence of the last played mix.
class MixerController extends Notifier<MixerState> {
  static const _kLastMix = 'lastMixVolumes';

  late final AudioBackend _backend = ref.read(audioBackendProvider);
  late final SoundFileCache _cache = ref.read(soundFileCacheProvider);

  Timer? _timer;
  Timer? _fadeTicker;
  DateTime? _sessionStart;
  bool _wasPlayingBeforeInterruption = false;
  bool _askedNotificationPermission = false;

  void _syncAdGuard() => AdService.playbackActive = state.playing;

  /// The media notification keeps playback alive with the screen off;
  /// Android 13+ hides it without the notification permission, which is
  /// one reason rival apps stop in the night. Ask once, on first play.
  Future<void> _askNotificationPermissionOnce() async {
    if (_askedNotificationPermission) return;
    if (!Platform.isAndroid && !Platform.isIOS) return;
    _askedNotificationPermission = true;
    await BedtimeReminder.requestPermission();
  }

  DateTime? _listenStart;

  void _startListen() => _listenStart ??= clock.now();

  void _flushListen() {
    final st = _listenStart;
    _listenStart = null;
    if (st != null) {
      ref
          .read(sleepStatsProvider.notifier)
          .add(clock.now().difference(st).inSeconds, st);
    }
  }

  void _endSession() {
    _flushListen();
    final st = _sessionStart;
    _sessionStart = null;
    if (st != null &&
        clock.now().difference(st).inSeconds >= IAPConfig.sessionSeconds) {
      ref.read(proProvider.notifier).sessionEnded();
      ReviewPrompt.afterSuccess();
    }
  }

  @override
  MixerState build() {
    _listenInterruptions();
    ref.onDispose(() {
      _timer?.cancel();
      _fadeTicker?.cancel();
      _fadeIn?.cancel();
    });
    final fade = ref.read(appProvider).fadeSeconds;
    // Restore the last played mix (paused), so returning users one-tap play.
    final restored = _restoreLastMix();
    return MixerState(
      volumes: restored,
      playing: false,
      preparing: {},
      timerEndsAt: null,
      fadeSeconds: fade,
    );
  }

  /// Resume after a call/alarm/other app takes the audio: the top
  /// competitor complaint is the sound stopping in the night and never
  /// coming back. Headphones unplugged (becoming noisy) pauses instead.
  void _listenInterruptions() {
    AudioSession.instance.then((session) {
      final sub1 = session.interruptionEventStream.listen((event) async {
        if (event.begin) {
          _wasPlayingBeforeInterruption = state.playing;
          if (state.playing &&
              event.type != AudioInterruptionType.duck) {
            await _backend.pauseAll();
            state = state.copyWith(playing: false);
            _syncAdGuard();
          }
        } else if (_wasPlayingBeforeInterruption &&
            event.type != AudioInterruptionType.duck) {
          _wasPlayingBeforeInterruption = false;
          if (state.volumes.isNotEmpty && _backend.hasActivePlayers) {
            await _backend.resumeAll();
            _startListen();
            state = state.copyWith(playing: true);
            _syncAdGuard();
          }
        }
      });
      final sub2 = session.becomingNoisyEventStream.listen((_) async {
        if (state.playing) {
          await _backend.pauseAll();
          _flushListen();
          state = state.copyWith(playing: false);
          _syncAdGuard();
        }
      });
      ref.onDispose(() {
        sub1.cancel();
        sub2.cancel();
      });
    }).catchError((_) {});
  }

  Map<String, double> _restoreLastMix() {
    try {
      final raw = ref.read(prefsProvider).getString(_kLastMix);
      if (raw == null || raw.isEmpty) return {};
      final map = Map<String, dynamic>.from(jsonDecode(raw) as Map)
          .map((k, v) => MapEntry(k, (v as num).toDouble()));
      // Drop sounds that no longer exist.
      map.removeWhere((k, v) => !kSoundCatalog.any((d) => d.id == k));
      return map;
    } catch (_) {
      return {};
    }
  }

  Future<void> _persistLastMix() async {
    await ref
        .read(prefsProvider)
        .setString(_kLastMix, jsonEncode(state.volumes));
  }

  bool isActive(String soundId) => state.volumes.containsKey(soundId);

  Future<void> toggleSound(String soundId) async {
    if (state.volumes.containsKey(soundId)) {
      await removeSound(soundId);
    } else {
      await addSound(soundId, volume: 0.7);
    }
  }

  Future<void> addSound(String soundId, {double volume = 0.7}) async {
    // Defense in depth: every entry point (grid, mixes, routines, wake
    // alarm, restored mix) passes here, so a locked sound can never play
    // for a non-Pro user even if a screen forgets to gate.
    if (!ref.read(proProvider).soundUnlocked(soundId)) return;
    final def = soundById(soundId);
    state = state.copyWith(
      volumes: {...state.volumes, soundId: volume},
      preparing: {...state.preparing, soundId},
    );
    await _persistLastMix();
    try {
      await _prepareAndPlay(soundId, def, volume);
    } catch (e, st) {
      // One self-healing retry: drop the cached loop file and the player and
      // start from scratch. Covers a corrupt cached WAV and a player left
      // unusable by an earlier failed prepare.
      _logPrepareError(e, st, soundId, 'first attempt');
      try {
        await _cache.regenerate(def);
        await _backend.stop(soundId);
        await _prepareAndPlay(soundId, def, volume);
      } catch (e2, st2) {
        // Roll back a sound that failed to prepare and flag it to the UI.
        // Keep the real error visible in logs and Crashlytics: the old empty
        // catch made field failures undiagnosable.
        debugPrint('Sound prepare failed for $soundId: $e2\n$st2');
        _logPrepareError(e2, st2, soundId, 'retry');
        final v = {...state.volumes}..remove(soundId);
        state = state.copyWith(
          volumes: v,
          preparing: {...state.preparing}..remove(soundId),
          failedId: () => soundId,
          errorSeq: state.errorSeq + 1,
          lastError: () => '$e2',
        );
        await _persistLastMix();
      }
    }
  }

  Future<void> _prepareAndPlay(String soundId, SoundDef def, double volume) async {
    final path = await _cache.fileFor(def);
    if (!state.volumes.containsKey(soundId)) return; // removed meanwhile
    final title = def.nameOf(ref.read(stringsProvider));
    await _backend.play(soundId, path, volume, title);
    _sessionStart ??= clock.now();
    _startListen();
    state = state.copyWith(
      preparing: {...state.preparing}..remove(soundId),
      playing: true,
    );
    _syncAdGuard();
    unawaited(_askNotificationPermissionOnce());
  }

  static void _logPrepareError(
    Object e,
    StackTrace st,
    String soundId,
    String phase,
  ) {
    final msg = '$e';
    FirebaseService.log('sound_prepare_failed', {
      'sound': soundId,
      'phase': phase,
      'error': msg.length > 100 ? msg.substring(0, 100) : msg,
    });
    if (!FirebaseService.ready) return;
    try {
      FirebaseCrashlytics.instance.recordError(
        e,
        st,
        reason: 'sound prepare $soundId ($phase)',
      );
    } catch (_) {}
  }

  Future<void> removeSound(String soundId) async {
    final v = {...state.volumes}..remove(soundId);
    state = state.copyWith(volumes: v, playing: v.isNotEmpty && state.playing);
    _syncAdGuard();
    await _backend.stop(soundId);
    await _persistLastMix();
    if (v.isEmpty) {
      await cancelTimer();
      _endSession();
    }
  }

  Future<void> setVolume(
    String soundId,
    double volume, {
    bool persist = true,
  }) async {
    if (!state.volumes.containsKey(soundId)) return;
    state = state.copyWith(volumes: {...state.volumes, soundId: volume});
    await _backend.setVolume(soundId, volume);
    if (persist) await _persistLastMix();
  }

  Future<void> playPause() async {
    if (state.playing) {
      await _backend.pauseAll();
      _flushListen();
      state = state.copyWith(playing: false);
      _syncAdGuard();
    } else if (state.volumes.isNotEmpty) {
      if (_backend.hasActivePlayers) {
        await _backend.resumeAll();
        _startListen();
        state = state.copyWith(playing: true);
        _syncAdGuard();
      } else {
        // The mix was restored from the last session but its players died
        // with the app: resuming would start nothing (silent play button).
        // Rebuild the mix; cached loop files make this fast.
        final mix = Map<String, double>.from(state.volumes);
        await stopAll();
        for (final e in mix.entries) {
          await addSound(e.key, volume: e.value);
        }
      }
    } else {
      // Nothing selected: the big play button starts a sensible default
      // (White Noise) instead of doing nothing.
      await addSound(IAPConfig.defaultSoundId);
    }
  }

  Future<void> playMix(Map<String, double> volumes) async {
    await stopAll();
    final pro = ref.read(proProvider);
    for (final e in volumes.entries.where((e) => pro.soundUnlocked(e.key))) {
      // Sequential add keeps generation load predictable.
      await addSound(e.key, volume: e.value);
    }
  }

  Timer? _fadeIn;

  /// Wake-up: starts [target] silent and raises it to full over [seconds].
  Future<void> wakeUp(Map<String, double> target, {int seconds = 90}) async {
    _fadeIn?.cancel();
    final start = {for (final e in target.entries) e.key: 0.02};
    await playMix(start);
    const tick = Duration(seconds: 1);
    var n = 0;
    _fadeIn = Timer.periodic(tick, (t) async {
      n++;
      final f = (n / seconds).clamp(0.0, 1.0);
      for (final e in target.entries) {
        if (state.volumes.containsKey(e.key)) {
          await setVolume(e.key, (e.value * f).clamp(0.02, 1.0), persist: false);
        }
      }
      if (n >= seconds) {
        t.cancel();
        await _persistLastMix();
      }
    });
  }

  Future<void> stopAll() async {
    _fadeIn?.cancel();
    await cancelTimer();
    for (final id in state.volumes.keys.toList()) {
      await _backend.stop(id);
    }
    state = state.copyWith(
      volumes: {},
      playing: false,
      timerEndsAt: () => null,
    );
    _syncAdGuard();
    await _persistLastMix();
    _endSession();
  }

  // --- Sleep timer ---

  Future<void> startTimer(Duration duration) async {
    await cancelTimer();
    final endsAt = clock.now().add(duration);
    state = state.copyWith(timerEndsAt: () => endsAt);
    _timer = Timer(duration, () => _runFadeOut());
  }

  Future<void> cancelTimer() async {
    _timer?.cancel();
    _fadeTicker?.cancel();
    _timer = null;
    state = state.copyWith(timerEndsAt: () => null);
  }

  Future<void> _runFadeOut() async {
    final fade = Duration(seconds: state.fadeSeconds);
    final endsAt = clock.now().add(fade);
    state = state.copyWith(timerEndsAt: () => endsAt);

    final baseVolumes = Map<String, double>.from(state.volumes);
    const stepMs = 250;
    final totalMs = fade.inMilliseconds;
    var elapsed = 0;
    _fadeTicker?.cancel();
    _fadeTicker = Timer.periodic(const Duration(milliseconds: stepMs), (
      t,
    ) async {
      elapsed += stepMs;
      final k = (1 - elapsed / totalMs).clamp(0.0, 1.0);
      for (final e in baseVolumes.entries) {
        await _backend.setVolume(e.key, e.value * k);
      }
      if (elapsed >= totalMs) {
        t.cancel();
        await stopAll();
      }
    });
  }
}

/// Configures audio focus so playback ducks politely under calls/alarms.
Future<void> configureAudioSession() async {
  final session = await AudioSession.instance;
  await session.configure(const AudioSessionConfiguration.music());
}

final audioBackendProvider = Provider<AudioBackend>((ref) {
  final b = JustAudioBackend();
  final h = MixerAudioHandler.instance;
  if (h != null) {
    h.onPlayRequested = () async {
      if (!ref.read(mixerProvider).playing) {
        await ref.read(mixerProvider.notifier).playPause();
      }
    };
    h.onPauseRequested = () async {
      if (ref.read(mixerProvider).playing) {
        await ref.read(mixerProvider.notifier).playPause();
      }
    };
    h.onStopRequested = () => ref.read(mixerProvider.notifier).stopAll();
  }
  ref.onDispose(b.dispose);
  return b;
});

final soundFileCacheProvider = Provider<SoundFileCache>(
  (ref) => SoundFileCache(),
);

final mixerProvider = NotifierProvider<MixerController, MixerState>(
  MixerController.new,
);
