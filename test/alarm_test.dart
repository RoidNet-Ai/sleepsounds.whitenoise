import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sleep_sounds/core/audio/audio_engine.dart';
import 'package:sleep_sounds/core/reminder/wake_alarm.dart';
import 'package:sleep_sounds/core/store/app_store.dart';

import 'store_test.dart' show FakeBackend, FakeCache;
import 'test_overrides.dart';

void main() {
  test('alarm time persists and clears', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final c = ProviderContainer(
        overrides: [prefsProvider.overrideWithValue(prefs)]);
    addTearDown(c.dispose);
    expect(c.read(alarmProvider), isNull);
    await c.read(alarmProvider.notifier).set(7 * 60 + 15);
    expect(prefs.getInt('alarmMinutes'), 435);
    await c.read(alarmProvider.notifier).set(null);
    expect(prefs.getInt('alarmMinutes'), isNull);
  });

  test('wake-up starts the mix quietly, then stops cleanly', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final c = ProviderContainer(overrides: [
      prefsProvider.overrideWithValue(prefs),
      audioBackendProvider.overrideWithValue(FakeBackend()),
      soundFileCacheProvider.overrideWithValue(FakeCache()),
      stringsTestOverride,
    ]);
    addTearDown(c.dispose);
    await c.read(mixerProvider.notifier).wakeUp(kWakeMix, seconds: 90);
    final v = c.read(mixerProvider).volumes;
    expect(v.keys.toSet(), kWakeMix.keys.toSet());
    expect(v.values.every((x) => x <= 0.05), isTrue);
    await c.read(mixerProvider.notifier).stopAll();
    expect(c.read(mixerProvider).volumes, isEmpty);
  });
}
