import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sleep_sounds/core/audio/audio_engine.dart';
import 'package:sleep_sounds/core/store/app_store.dart';

import 'test_overrides.dart';

/// Backend stub: records calls, touches no platform channels.
class FakeBackend extends AudioBackend {
  @override
  bool get hasActivePlayers => played.isNotEmpty;
  final Map<String, double> played = {};
  final List<String> stopped = [];
  bool paused = false;

  @override
  Future<void> play(
      String soundId, String filePath, double volume, String title) async {
    played[soundId] = volume;
  }

  @override
  Future<void> setVolume(String soundId, double volume) async {
    if (played.containsKey(soundId)) played[soundId] = volume;
  }

  @override
  Future<void> stop(String soundId) async {
    played.remove(soundId);
    stopped.add(soundId);
  }

  @override
  Future<void> pauseAll() async {
    paused = true;
  }

  @override
  Future<void> resumeAll() async {
    paused = false;
  }

  @override
  Future<void> dispose() async {}
}

/// File-cache stub: no DSP, returns a fake path instantly.
class FakeCache extends SoundFileCache {
  FakeCache() : super(directoryProvider: () async => throw UnimplementedError());

  @override
  // Scratch wavs live under build/, not /tmp: a path outside the repo is one
  // nobody can find afterwards, which is the rule the absolute-path gate holds.
  Future<String> fileFor(def) async {
    Directory('build/store_test').createSync(recursive: true);
    return 'build/store_test/fake_${def.id}.wav';
  }
}

Future<ProviderContainer> _container(
    Map<String, Object> seed, FakeBackend backend) async {
  SharedPreferences.setMockInitialValues(seed);
  final prefs = await SharedPreferences.getInstance();
  final c = ProviderContainer(overrides: [
    prefsProvider.overrideWithValue(prefs),
    audioBackendProvider.overrideWithValue(backend),
    soundFileCacheProvider.overrideWithValue(FakeCache()),
    stringsTestOverride,
  ]);
  addTearDown(c.dispose);
  return c;
}

void main() {
  group('root container (no test overrides)', () {
    test('addSound works without a strings override (field failure 6 Dec)',
        () async {
      // Regression: stringsProvider threw UnimplementedError in the root
      // container, so every sound tap on a real phone failed to prepare.
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final backend = FakeBackend();
      final c = ProviderContainer(overrides: [
        prefsProvider.overrideWithValue(prefs),
        audioBackendProvider.overrideWithValue(backend),
        soundFileCacheProvider.overrideWithValue(FakeCache()),
      ]);
      addTearDown(c.dispose);
      await c.read(mixerProvider.notifier).addSound('rain');
      expect(c.read(mixerProvider).volumes.containsKey('rain'), isTrue);
      expect(backend.played['rain'], isNotNull);
      expect(c.read(mixerProvider).errorSeq, 0);
    });

    test('restored mix: playPause rebuilds players instead of silent resume',
        () async {
      // Regression (7 Dec field failure): after an app restart the mix is
      // restored as volumes but the players are gone; resuming played
      // nothing and the big play button felt dead.
      final backend = FakeBackend();
      final c = await _container({'lastMixVolumes': '{"ocean":0.5}'}, backend);
      expect(c.read(mixerProvider).volumes, {'ocean': 0.5});
      expect(backend.played, isEmpty);
      await c.read(mixerProvider.notifier).playPause();
      expect(backend.played.keys, contains('ocean'));
      expect(c.read(mixerProvider).playing, isTrue);
    });

    test('playPause with nothing selected starts the default sound', () async {
      final backend = FakeBackend();
      final c = await _container({}, backend);
      await c.read(mixerProvider.notifier).playPause();
      expect(c.read(mixerProvider).volumes.containsKey('white_noise'), isTrue);
      expect(c.read(mixerProvider).playing, isTrue);
    });
  });

  group('AppStore', () {
    test('saves and deletes mixes with persistence', () async {
      final backend = FakeBackend();
      final c = await _container({}, backend);
      final store = c.read(appProvider.notifier);

      await store.saveMix('Night', {'rain': 0.8, 'ocean': 0.4});
      expect(c.read(appProvider).savedMixes, hasLength(1));

      // Rebuild from prefs: a fresh container must see the mix.
      final prefs = c.read(prefsProvider);
      final c2 = ProviderContainer(overrides: [
        prefsProvider.overrideWithValue(prefs),
        audioBackendProvider.overrideWithValue(backend),
        soundFileCacheProvider.overrideWithValue(FakeCache()),
        stringsTestOverride,
      ]);
      addTearDown(c2.dispose);
      expect(c2.read(appProvider).savedMixes, hasLength(1));
      expect(c2.read(appProvider).savedMixes.first.name, 'Night');
      expect(c2.read(appProvider).savedMixes.first.volumes['rain'], 0.8);

      await c2.read(appProvider.notifier).deleteMix(
          c2.read(appProvider).savedMixes.first.id);
      expect(c2.read(appProvider).savedMixes, isEmpty);
    });

    test('settings round-trip', () async {
      final c = await _container({}, FakeBackend());
      final store = c.read(appProvider.notifier);
      await store.setLanguageCode('ar');
      await store.setFadeSeconds(300);
      await store.setThemeCode('dark');
      expect(c.read(appProvider).languageCode, 'ar');
      expect(c.read(appProvider).fadeSeconds, 300);
      expect(c.read(appProvider).themeCode, 'dark');
    });
  });

  group('MixerController', () {
    test('add, setVolume, remove keep state and backend in sync', () async {
      final backend = FakeBackend();
      final c = await _container({}, backend);
      final mixer = c.read(mixerProvider.notifier);

      await mixer.addSound('rain', volume: 0.7);
      expect(c.read(mixerProvider).volumes['rain'], 0.7);
      expect(backend.played['rain'], 0.7);
      expect(c.read(mixerProvider).playing, isTrue);

      await mixer.setVolume('rain', 0.3);
      expect(backend.played['rain'], 0.3);

      await mixer.removeSound('rain');
      expect(c.read(mixerProvider).volumes, isEmpty);
      expect(backend.played, isEmpty);
    });

    test('playMix stops previous sounds and plays the new set', () async {
      final backend = FakeBackend();
      final c = await _container({}, backend);
      final mixer = c.read(mixerProvider.notifier);

      await mixer.addSound('fan');
      await mixer.playMix({'ocean': 0.5, 'thunderstorm': 0.2});
      expect(backend.played.keys, containsAll(['ocean', 'thunderstorm']));
      expect(backend.played.containsKey('fan'), isFalse);
    });

    test('last mix persists across containers and unknown ids drop',
        () async {
      final backend = FakeBackend();
      final c = await _container({}, backend);
      await c.read(mixerProvider.notifier).addSound('ocean', volume: 0.5);

      final prefs = c.read(prefsProvider);
      await prefs.setString('lastMixVolumes', '{"ocean":0.5,"ghost":0.9}');
      final c2 = ProviderContainer(overrides: [
        prefsProvider.overrideWithValue(prefs),
        audioBackendProvider.overrideWithValue(backend),
        soundFileCacheProvider.overrideWithValue(FakeCache()),
        stringsTestOverride,
      ]);
      addTearDown(c2.dispose);
      final restored = c2.read(mixerProvider).volumes;
      expect(restored.keys, ['ocean']);
      expect(c2.read(mixerProvider).playing, isFalse);
    });

    test('transient prepare failure self-heals silently on the retry',
        () async {
      final backend = _FlakyBackend(); // fails once, then works
      final c = await _container({}, backend);
      final mixer = c.read(mixerProvider.notifier);

      await mixer.addSound('rain', volume: 0.7);
      final st = c.read(mixerProvider);
      expect(st.volumes['rain'], 0.7);
      expect(st.playing, isTrue);
      expect(st.errorSeq, 0); // no user-facing error
      expect(backend.played['rain'], 0.7);
    });

    test('persistent prepare failure rolls back, records the error, and a retry works',
        () async {
      final backend = _FlakyBackend(failures: 2); // attempt + self-heal retry
      final c = await _container({}, backend);
      final mixer = c.read(mixerProvider.notifier);

      await mixer.addSound('rain');
      var st = c.read(mixerProvider);
      expect(st.volumes, isEmpty);
      expect(st.failedId, 'rain');
      expect(st.errorSeq, 1);
      expect(st.lastError, contains('no audio output'));

      // The next tap must be able to succeed (fresh attempt, not stuck).
      await mixer.addSound('rain', volume: 0.7);
      st = c.read(mixerProvider);
      expect(st.volumes['rain'], 0.7);
      expect(st.playing, isTrue);
      expect(backend.played['rain'], 0.7);
    });
  });
}

class _FlakyBackend extends FakeBackend {
  _FlakyBackend({this.failures = 1});
  int failures;

  @override
  Future<void> play(
      String soundId, String filePath, double volume, String title) {
    if (failures > 0) {
      failures--;
      throw StateError('no audio output on this device');
    }
    return super.play(soundId, filePath, volume, title);
  }
}
