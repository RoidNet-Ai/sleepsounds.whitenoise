import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:sleep_sounds/core/audio/dsp.dart';
import 'package:sleep_sounds/core/audio/sound_catalog.dart';

/// Quality gate for every catalog sound, run through the real loop pipeline
/// (render, seamless blend, peak normalize). Prints a table and asserts the
/// limits that matter for sleep: no clipping, even loudness, clean loop seam,
/// no long dropouts, no harsh high-frequency dominance.
void main() {
  test('every sound passes the loop quality gate', () {
    final rows = <String>[];
    final failures = <String>[];
    for (final def in kSoundCatalog) {
      if (def.asset != null) continue;
      final s = renderSeamlessStereoLoop(
        make: def.make!,
        seconds: 30,
        seed: def.id.hashCode & 0x7fffffff,
      );
      normalize(s);
      final n = s.length ~/ 2;
      final l = List<double>.generate(n, (i) => s[i * 2]);
      var peak = 0.0, sq = 0.0, dc = 0.0;
      for (var i = 0; i < n; i++) {
        final v = l[i];
        peak = max(peak, v.abs());
        sq += v * v;
        dc += v;
      }
      final rms = sqrt(sq / n);
      final rmsDb = 20 * log(rms) / ln10;
      dc /= n;
      // Seam: the step from the last to the first sample vs the 99th percentile
      // step elsewhere in the loop (a real click would exceed it by a lot).
      final steps = <double>[
        for (var i = 1; i < n; i++) (l[i] - l[i - 1]).abs()
      ]..sort();
      final p99 = steps[(steps.length * 0.99).floor()];
      final seam = (l.last - l.first).abs() / (p99 + 1e-9);
      // Loudness change across the seam: RMS of the last vs first 0.5 s.
      double rmsAt(int from) {
        var a = 0.0;
        for (var i = from; i < from + 22050; i++) {
          a += l[i] * l[i];
        }
        return sqrt(a / 22050);
      }
      final seamLevelDb =
          20 * log((rmsAt(n - 22050) + 1e-9) / (rmsAt(0) + 1e-9)) / ln10;
      // 1 s window loudness spread.
      final win = <double>[];
      for (var w = 0; w + 44100 <= n; w += 44100) {
        var a = 0.0;
        for (var i = w; i < w + 44100; i++) {
          a += l[i] * l[i];
        }
        win.add(10 * log(a / 44100 + 1e-12) / ln10);
      }
      final mean = win.reduce((a, b) => a + b) / win.length;
      final sd = sqrt(
          win.map((x) => (x - mean) * (x - mean)).reduce((a, b) => a + b) /
              win.length);
      final minWin = win.reduce(min);
      // Band split with one-pole filters: <300 Hz, 300-3000, >3000.
      final lp1 = OnePoleLowPass(300), lp2 = OnePoleLowPass(3000);
      var eLow = 0.0, eMid = 0.0, eHigh = 0.0;
      for (final v in l) {
        final a = lp1.next(v);
        final b = lp2.next(v);
        eLow += a * a;
        eMid += (b - a) * (b - a);
        eHigh += (v - b) * (v - b);
      }
      final tot = eLow + eMid + eHigh;
      final hi = eHigh / tot;
      rows.add('${def.id.padRight(16)} peak ${peak.toStringAsFixed(2)} '
          'rms ${rmsDb.toStringAsFixed(1)}dB sd ${sd.toStringAsFixed(1)} '
          'minWin ${(minWin - mean).toStringAsFixed(1)} seam ${seam.toStringAsFixed(1)} '
          'seamLvl ${seamLevelDb.toStringAsFixed(1)}dB dc ${dc.toStringAsFixed(3)} low ${(eLow / tot * 100).round()}% '
          'mid ${(eMid / tot * 100).round()}% high ${(hi * 100).round()}%');
      if (peak > 0.99) failures.add('${def.id}: clipping');
      // Sounds that swell or ring by design may vary in loudness.
      const swells = {'ocean', 'soft_surf', 'wind_chimes', 'crickets', 'gentle_surf', 'deep_swell', 'stormy_sea', 'ocean_wind', 'thunder_ocean', 'storm_wind', 'rolling_thunder', 'approaching_storm', 'heavy_storm'};
      if (rmsDb < -24 || rmsDb > -5) failures.add('${def.id}: rms ${rmsDb.toStringAsFixed(1)}');
      if (!swells.contains(def.id) && sd > 2.5) failures.add('${def.id}: uneven loudness sd ${sd.toStringAsFixed(1)}');
      if (!swells.contains(def.id) && mean - minWin > 4.5) failures.add('${def.id}: dropout window');
      if (seam > 3) failures.add('${def.id}: loop seam step ${seam.toStringAsFixed(1)}x');
      const sparse = {'wind_chimes', 'heartbeat', 'cave_drips', 'crickets', 'ocean', 'soft_surf', 'gentle_surf', 'deep_swell', 'stormy_sea', 'ocean_wind', 'thunder_ocean', 'storm_wind', 'rolling_thunder', 'approaching_storm', 'heavy_storm'};
      if (!sparse.contains(def.id) && seamLevelDb.abs() > 3) failures.add('${def.id}: level jump at seam ${seamLevelDb.toStringAsFixed(1)}dB');
      if (dc.abs() > 0.02) failures.add('${def.id}: dc offset');
      if (hi > 0.7 && def.id != 'white_noise') failures.add('${def.id}: harsh, high band ${(hi * 100).round()}%');
    }
    // The report lands in the repo, not in /tmp: a measurement nobody can find
    // afterwards is the same as no measurement.
    Directory('build/sound_quality').createSync(recursive: true);
    File('build/sound_quality/report.txt').writeAsStringSync(rows.join('\n'));
    // ignore: avoid_print
    print(rows.join('\n'));
    expect(failures, isEmpty, reason: failures.join('\n'));
  }, timeout: const Timeout(Duration(minutes: 5)));
}
