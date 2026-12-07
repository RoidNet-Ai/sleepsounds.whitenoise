import 'dart:io';
import 'dart:math';
import 'package:sleep_sounds/core/audio/dsp.dart';

typedef Make = SoundGenerator Function();

void main() {
  final gens = <String, Make>{
    'white_noise': () => WhiteNoiseGenerator(),
    'pink_noise': () => PinkNoiseGenerator(),
    'brown_noise': () => BrownNoiseGenerator(),
    'rain': () => RainGenerator(),
    'heavy_rain': () => RainGenerator(heavy: true),
    'thunderstorm': () => ThunderstormGenerator(),
    'ocean': () => OceanGenerator(),
    'stream': () => StreamGenerator(),
    'waterfall': () => WaterfallGenerator(),
    'wind': () => WindGenerator(),
    'crickets': () => CricketsGenerator(),
    'fan': () => FanGenerator(),
    'air_conditioner': () => AirConditionerGenerator(),
    'hair_dryer': () => FanGenerator(toneHz: 900, wobbleHz: 2.4),
    'airplane': () => AirplaneGenerator(),
    'car_ride': () => CarRideGenerator(),
    'green_noise': () => GreenNoiseGenerator(),
    'brook': () => StreamGenerator(lowHz: 1700, highHz: 380, rateHz: 4),
    'wind_chimes': () => WindChimesGenerator(),
    'tin_roof_rain': () => RainGenerator( lpHz: 5200, hpHz: 700, dropChance: 0.007, dropDecay: 0.994, dropHpHz: 4200, bodyGain: 0.55, dropGain: 0.9, ),
    'window_rain': () => RainGenerator( lpHz: 2000, hpHz: 220, dropChance: 0.0024, dropDecay: 0.9985, dropHpHz: 1800, bodyGain: 0.55, dropGain: 1.0, ),
    'soft_surf': () => OceanGenerator(loopSeconds: 30, swellCycles: 7),
    'mountain_river': () => StreamGenerator(lowHz: 3300, highHz: 950, rateHz: 10),
    'snow_wind': () => WindGenerator(baseHz: 120, rangeHz: 380, gustHz: 0.045, level: 1.7),
    'campfire': () => FireplaceGenerator( lowHz: 380, crackleChance: 0.0019, crackleGain: 1.0, bodyGain: 2.2, ),
    'space_hum': () => SpaceHumGenerator(),
    'shower': () => FanGenerator(toneHz: 2200, wobbleHz: 0.35),
    'underwater': () => UnderwaterGenerator(),
    'cave_drips': () => CaveDripsGenerator(),
    'baby_shush': () => ShushGenerator(),
    'baby_womb': () => HeartbeatGenerator(),
    'baby_pink': () => PinkNoiseGenerator(),
    'baby_fan': () => FanGenerator(),
    'drizzle': () => RainGenerator(lpHz: 3200, hpHz: 400, dropChance: 0.004, dropDecay: 0.993, dropHpHz: 3000, bodyGain: 0.4, dropGain: 0.6),
    'monsoon_rain': () => RainGenerator(heavy: true, lpHz: 2400, hpHz: 200, dropChance: 0.02, dropDecay: 0.997, dropHpHz: 2600, bodyGain: 0.7, dropGain: 1.1),
    'porch_rain': () => RainGenerator(lpHz: 2000, hpHz: 180, dropChance: 0.012, dropDecay: 0.985, dropHpHz: 1800, bodyGain: 0.55, dropGain: 0.9),
    'rain_gutter': () => RainGenerator(lpHz: 3600, hpHz: 500, dropChance: 0.009, dropDecay: 0.9965, dropHpHz: 4200, bodyGain: 0.45, dropGain: 1.2),
    'rolling_thunder': () => ThunderstormGenerator(rainMix: 0.35, rumble: 3.4),
    'approaching_storm': () => ThunderstormGenerator(rainMix: 0.55, rumble: 2.2),
    'heavy_storm': () => ThunderstormGenerator(rainMix: 0.95, rumble: 3.0),
    'gentle_surf': () => OceanGenerator(swellCycles: 6),
    'deep_swell': () => OceanGenerator(swellCycles: 2),
    'stormy_sea': () => OceanGenerator(swellCycles: 5),
    'babbling_creek': () => StreamGenerator(lowHz: 3200, highHz: 900, rateHz: 10),
    'slow_river': () => StreamGenerator(lowHz: 1800, highHz: 500, rateHz: 4),
    'fountain': () => StreamGenerator(lowHz: 4000, highHz: 1200, rateHz: 14),
    'breeze': () => WindGenerator(baseHz: 300, rangeHz: 400, gustHz: 0.12, level: 1.0),
    'storm_wind': () => WindGenerator(baseHz: 180, rangeHz: 900, gustHz: 0.05, level: 2.0),
    'canyon_wind': () => WindGenerator(baseHz: 400, rangeHz: 600, gustHz: 0.03, level: 1.3),
    'winter_wind': () => WindGenerator(baseHz: 350, rangeHz: 800, gustHz: 0.09, level: 1.7),
    'crackling_fire': () => FireplaceGenerator(lowHz: 500, crackleChance: 0.0012, crackleGain: 1.0, bodyGain: 2.6),
    'embers': () => FireplaceGenerator(lowHz: 350, crackleChance: 0.0004, crackleGain: 0.6, bodyGain: 2.0),
    'desk_fan': () => FanGenerator(toneHz: 650, wobbleHz: 2.2),
    'ceiling_fan': () => FanGenerator(toneHz: 350, wobbleHz: 0.8),
    'exhaust_fan': () => FanGenerator(toneHz: 450, wobbleHz: 3.0),
    'rain_and_thunder': () => Mix2Generator(a: () => RainGenerator(lpHz: 2800, hpHz: 250, dropChance: 0.006, dropDecay: 0.9965, dropHpHz: 3000, bodyGain: 0.5, dropGain: 0.8), b: () => ThunderstormGenerator(rumble: 3.0)),
    'wind_and_rain': () => Mix2Generator(a: () => WindGenerator(), b: () => RainGenerator(lpHz: 2800, hpHz: 250, dropChance: 0.006, dropDecay: 0.9965, dropHpHz: 3000, bodyGain: 0.5, dropGain: 0.8)),
    'ocean_wind': () => Mix2Generator(a: () => OceanGenerator(), b: () => WindGenerator(level: 0.8)),
    'fire_crickets': () => Mix2Generator(a: () => FireplaceGenerator(), b: () => CricketsGenerator()),
    'rain_crickets': () => Mix2Generator(a: () => RainGenerator(lpHz: 2800, hpHz: 250, dropChance: 0.006, dropDecay: 0.9965, dropHpHz: 3000, bodyGain: 0.5, dropGain: 0.8), b: () => CricketsGenerator()),
    'stream_wind': () => Mix2Generator(a: () => StreamGenerator(), b: () => WindGenerator(level: 0.9)),
    'thunder_ocean': () => Mix2Generator(a: () => OceanGenerator(), b: () => ThunderstormGenerator(rainMix: 0.2)),
    'chimes_breeze': () => Mix2Generator(a: () => WindChimesGenerator(), b: () => WindGenerator(level: 0.7)),
    'waterfall_rain': () => Mix2Generator(a: () => WaterfallGenerator(), b: () => RainGenerator(lpHz: 2800, hpHz: 250, dropChance: 0.004, dropDecay: 0.9965, dropHpHz: 3000, bodyGain: 0.5, dropGain: 0.8)),
    'night_forest': () => Mix2Generator(a: () => CricketsGenerator(), b: () => WindGenerator(baseHz: 300, level: 0.8)),
    'rain_fan': () => Mix2Generator(a: () => RainGenerator(lpHz: 2800, hpHz: 250, dropChance: 0.006, dropDecay: 0.9965, dropHpHz: 3000, bodyGain: 0.5, dropGain: 0.8), b: () => FanGenerator()),
    'train_rain': () => Mix2Generator(a: () => TrainGenerator(), b: () => RainGenerator(lpHz: 2800, hpHz: 250, dropChance: 0.005, dropDecay: 0.9965, dropHpHz: 3000, bodyGain: 0.5, dropGain: 0.8)),
    'shush_rain': () => Mix2Generator(a: () => ShushGenerator(), b: () => RainGenerator(lpHz: 2400, hpHz: 250, dropChance: 0.006, dropDecay: 0.9965, dropHpHz: 3000, bodyGain: 0.4, dropGain: 0.5)),
    'heartbeat_shush': () => Mix2Generator(a: () => HeartbeatGenerator(), b: () => ShushGenerator()),
    'brown_rain': () => Mix2Generator(a: () => BrownNoiseGenerator(), b: () => RainGenerator(lpHz: 2800, hpHz: 250, dropChance: 0.005, dropDecay: 0.9965, dropHpHz: 3000, bodyGain: 0.5, dropGain: 0.8)),
    'pink_ocean': () => Mix2Generator(a: () => PinkNoiseGenerator(), b: () => OceanGenerator()),
    'airplane_rain': () => Mix2Generator(a: () => AirplaneGenerator(), b: () => RainGenerator(lpHz: 2800, hpHz: 250, dropChance: 0.004, dropDecay: 0.9965, dropHpHz: 3000, bodyGain: 0.5, dropGain: 0.5)),
    'car_rain': () => Mix2Generator(a: () => CarRideGenerator(), b: () => RainGenerator(lpHz: 2800, hpHz: 250, dropChance: 0.005, dropDecay: 0.9965, dropHpHz: 3000, bodyGain: 0.5, dropGain: 0.6)),
    'white_fan': () => Mix2Generator(a: () => WhiteNoiseGenerator(), b: () => FanGenerator()),
    'brown_wind': () => Mix2Generator(a: () => BrownNoiseGenerator(), b: () => WindGenerator()),
    'pink_rain': () => Mix2Generator(a: () => PinkNoiseGenerator(), b: () => RainGenerator(lpHz: 2800, hpHz: 250, dropChance: 0.006, dropDecay: 0.9965, dropHpHz: 3000, bodyGain: 0.5, dropGain: 0.8)),
    'fire_wind': () => Mix2Generator(a: () => FireplaceGenerator(), b: () => WindGenerator(level: 0.9)),
    'stream_crickets': () => Mix2Generator(a: () => StreamGenerator(), b: () => CricketsGenerator()),
    'chimes_rain': () => Mix2Generator(a: () => WindChimesGenerator(), b: () => RainGenerator(lpHz: 2800, hpHz: 250, dropChance: 0.004, dropDecay: 0.9965, dropHpHz: 3000, bodyGain: 0.5, dropGain: 0.5)),
    'cave_wind': () => Mix2Generator(a: () => CaveDripsGenerator(), b: () => WindGenerator(level: 0.7))
  };
  final failures = <String>[];
  final rows = <String>[];
  for (final e in gens.entries) {
    final s = renderSeamlessStereoLoop(make: e.value, seconds: 30, seed: e.key.hashCode & 0x7fffffff);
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
    final steps = <double>[for (var i = 1; i < n; i++) (l[i] - l[i - 1]).abs()]..sort();
    final p99 = steps[(steps.length * 0.99).floor()];
    final seam = (l.last - l.first).abs() / (p99 + 1e-9);
    double rmsAt(int from) {
      var a = 0.0;
      for (var i = from; i < from + 22050; i++) { a += l[i] * l[i]; }
      return sqrt(a / 22050);
    }
    final seamLevelDb = 20 * log((rmsAt(n - 22050) + 1e-9) / (rmsAt(0) + 1e-9)) / ln10;
    final win = <double>[];
    for (var w = 0; w + 44100 <= n; w += 44100) {
      var a = 0.0;
      for (var i = w; i < w + 44100; i++) { a += l[i] * l[i]; }
      win.add(10 * log(a / 44100 + 1e-12) / ln10);
    }
    final mean = win.reduce((a, b) => a + b) / win.length;
    final sd = sqrt(win.map((x) => (x - mean) * (x - mean)).reduce((a, b) => a + b) / win.length);
    final minWin = win.reduce(min);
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
    rows.add('%s peak %s rms %sdB sd %s minWin %s seam %s seamLvl %sdB dc %s hi %s%%');
    if (peak > 0.99) failures.add('${e.key}: clipping');
    const swells = {'ocean', 'soft_surf', 'wind_chimes', 'crickets'};
    if (rmsDb < -24 || rmsDb > -5) failures.add('${e.key}: rms ' + rmsDb.toStringAsFixed(1));
    if (!swells.contains(e.key) && sd > 2.5) failures.add('${e.key}: uneven sd ' + sd.toStringAsFixed(1));
    if (!swells.contains(e.key) && mean - minWin > 4.5) failures.add('${e.key}: dropout window');
    if (seam > 3) failures.add('${e.key}: seam ' + seam.toStringAsFixed(1) + 'x');
    const sparse = {'wind_chimes', 'heartbeat', 'cave_drips', 'crickets', 'ocean', 'soft_surf'};
    if (!sparse.contains(e.key) && seamLevelDb.abs() > 3) failures.add('${e.key}: seamLvl ' + seamLevelDb.toStringAsFixed(1));
    if (dc.abs() > 0.02) failures.add('${e.key}: dc offset');
    if (hi > 0.7 && e.key != 'white_noise') failures.add('${e.key}: harsh hi ' + (hi * 100).round().toString());
  }
  if (failures.isEmpty) {
    print('QUALITY GATE PASS: ' + gens.length.toString() + ' generated sounds');
  } else {
    print('QUALITY GATE FAILURES:');
    for (final f in failures) { print('  ' + f); }
    exitCode = 1;
  }
}
