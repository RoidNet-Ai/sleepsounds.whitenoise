import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sleep_sounds/core/stats/sleep_stats.dart';
import 'package:sleep_sounds/core/store/app_store.dart';

void main() {
  test('after-midnight listening counts for the evening before', () {
    expect(nightKey(DateTime(2026, 11, 28, 1, 10)), '2026-11-27');
    expect(nightKey(DateTime(2026, 11, 27, 23, 30)), '2026-11-27');
  });

  test('log adds, ignores tiny sessions, persists and shows in the week',
      () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final c = ProviderContainer(
        overrides: [prefsProvider.overrideWithValue(prefs)]);
    addTearDown(c.dispose);
    final n = c.read(sleepStatsProvider.notifier);
    final night = DateTime(2026, 11, 27, 23, 0);
    await n.add(10, night);
    expect(c.read(sleepStatsProvider), isEmpty);
    await n.add(3600, night);
    await n.add(1800, DateTime(2026, 11, 28, 2, 0));
    expect(c.read(sleepStatsProvider)['2026-11-27'], 5400);
    final week = SleepLog(SleepLog.parse(prefs.getString('listenLog')))
        .week(DateTime(2026, 11, 28, 9, 0));
    expect(week.length, 7);
    expect(week.last.$2, 5400);
  });
}
