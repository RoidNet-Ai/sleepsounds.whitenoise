import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../audio/audio_engine.dart';
import '../store/app_store.dart';

const _kAlarm = 'alarmMinutes';

/// Wake-up alarm time as minutes after midnight, null = off. Stored locally.
class AlarmController extends Notifier<int?> {
  @override
  int? build() => ref.read(prefsProvider).getInt(_kAlarm);

  Future<void> set(int? minutes) async {
    state = minutes;
    final prefs = ref.read(prefsProvider);
    if (minutes == null) {
      await prefs.remove(_kAlarm);
    } else {
      await prefs.setInt(_kAlarm, minutes);
    }
  }
}

final alarmProvider = NotifierProvider<AlarmController, int?>(
  AlarmController.new,
);

/// Soft morning mix used when the user has no saved last mix.
const kWakeMix = {'wind_chimes': 0.5, 'brook': 0.5, 'crickets': 0.25};

/// Starts the wake-up sounds with a slow fade-in.
Future<void> startWakeUp(ProviderContainer container) {
  final mixer = container.read(mixerProvider);
  final target = mixer.volumes.isNotEmpty ? mixer.volumes : kWakeMix;
  return container
      .read(mixerProvider.notifier)
      .wakeUp(Map<String, double>.of(target), seconds: 90);
}
