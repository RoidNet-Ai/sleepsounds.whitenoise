import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../store/app_store.dart';

const _kLog = 'listenLog';

/// Night key: the date the night started. Before noon counts as the previous
/// night, so a 1 AM session belongs to the evening before.
String nightKey(DateTime t) {
  final d = t.hour < 12 ? t.subtract(const Duration(days: 1)) : t;
  return '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}

/// Read-side helper for the nightly listening log (seconds per night).
class SleepLog {
  SleepLog(this._log);
  final Map<String, int> _log;

  static Map<String, int> parse(String? raw) {
    if (raw == null || raw.isEmpty) return {};
    try {
      return (jsonDecode(raw) as Map).map(
        (k, v) => MapEntry(k as String, (v as num).toInt()),
      );
    } catch (_) {
      return {};
    }
  }

  /// Last 7 nights ending with the current night, oldest first.
  List<(DateTime, int)> week(DateTime now) {
    final end = DateTime(
      now.year,
      now.month,
      now.day,
      18,
    ).subtract(Duration(days: now.hour < 12 ? 1 : 0));
    return [
      for (var i = 6; i >= 0; i--)
        (
          end.subtract(Duration(days: i)),
          _log[nightKey(end.subtract(Duration(days: i)))] ?? 0,
        ),
    ];
  }
}

/// Stored only on the device.
class SleepStatsController extends Notifier<Map<String, int>> {
  @override
  Map<String, int> build() =>
      SleepLog.parse(ref.read(prefsProvider).getString(_kLog));

  /// Adds [seconds] of listening to the night containing [at]. Keeps 60 nights.
  Future<void> add(int seconds, DateTime at) async {
    if (seconds < 30) return;
    final k = nightKey(at);
    final m = {...state, k: (state[k] ?? 0) + seconds};
    if (m.length > 60) {
      final keys = m.keys.toList()..sort();
      for (final old in keys.take(m.length - 60)) {
        m.remove(old);
      }
    }
    state = m;
    await ref.read(prefsProvider).setString(_kLog, jsonEncode(m));
  }
}

final sleepStatsProvider =
    NotifierProvider<SleepStatsController, Map<String, int>>(
      SleepStatsController.new,
    );
