import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:audio_service/audio_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/audio/audio_engine.dart';
import 'core/audio/mixer_audio_handler.dart';
import 'core/config/app_config.dart';
import 'core/firebase/firebase_service.dart';
import 'core/pro/pro_store.dart';
import 'core/reminder/bedtime_reminder.dart';
import 'core/reminder/wake_alarm.dart';
import 'core/store/app_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await FirebaseService.init();

  // Background audio with a media notification (screen-off playback).
  try {
    MixerAudioHandler.instance = await AudioService.init(
      builder: MixerAudioHandler.new,
      config: AudioServiceConfig(
        androidNotificationChannelId: '${AppConfig.packageName}.channel.audio',
        androidNotificationChannelName: 'Sleep sounds playback',
        androidNotificationOngoing: true,
      ),
    );
    await configureAudioSession();
  } catch (e, st) {
    debugPrint('Audio init failed: $e\n$st');
  }

  final prefs = await SharedPreferences.getInstance();
  final opens = (prefs.getInt('open_count') ?? 0) + 1;
  await prefs.setInt('open_count', opens);

  final container = ProviderContainer(
    overrides: [prefsProvider.overrideWithValue(prefs)],
  );
  // Purchases init is quiet and safe without a key; ads follow consent.
  container.read(proProvider.notifier).init();

  // Wake-up alarm: tapping its notification, or launching from it, starts the
  // wake sounds with a fade-in.
  BedtimeReminder.onWakeAlarm = () => startWakeUp(container);
  if (await BedtimeReminder.launchedByAlarm()) {
    Future.delayed(const Duration(seconds: 1), () => startWakeUp(container));
  }

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const SleepSoundsApp(),
    ),
  );
}
