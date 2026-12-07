import 'dart:math';

import 'package:sleep_sounds/core/audio/dsp.dart';

typedef Make = SoundGenerator Function();

SoundGenerator rain({double lp=2800,double hp=250,double dc=0.006,double dd=0.9965,double dh=3000,double bg=0.5,double dg=0.8,bool heavy=false}) =>
  RainGenerator(heavy: heavy, lpHz: lp, hpHz: hp, dropChance: dc, dropDecay: dd, dropHpHz: dh, bodyGain: bg, dropGain: dg);

void main() {
  final Map<String, Make> gens = <String, Make>{
    'rain variants': () => rain(lp: 3600, hp: 500, dc: 0.02, dh: 4200, bg: 0.7, dg: 1.2),
    'monsoon': () => rain(lp: 2400, hp: 200, dc: 0.02, dd: 0.997, dh: 2600, bg: 0.7, dg: 1.1, heavy: true),
    'thunder r3.4': () => ThunderstormGenerator(rainMix: 0.35, rumble: 3.4),
    'thunder r0.95': () => ThunderstormGenerator(rainMix: 0.95, rumble: 3.0),
    'ocean s2': () => OceanGenerator(swellCycles: 2),
    'ocean s6': () => OceanGenerator(swellCycles: 6),
    'stream fast': () => StreamGenerator(lowHz: 4000, highHz: 1200, rateHz: 14),
    'stream slow': () => StreamGenerator(lowHz: 1800, highHz: 500, rateHz: 4),
    'wind storm': () => WindGenerator(baseHz: 180, rangeHz: 900, gustHz: 0.05, level: 2.0),
    'wind canyon': () => WindGenerator(baseHz: 400, rangeHz: 600, gustHz: 0.03, level: 1.3),
    'fire crackle hi': () => FireplaceGenerator(lowHz: 500, crackleChance: 0.0012, crackleGain: 1.0, bodyGain: 2.6),
    'fire embers': () => FireplaceGenerator(lowHz: 350, crackleChance: 0.0004, crackleGain: 0.6, bodyGain: 2.0),
    'fan 650': () => FanGenerator(toneHz: 650, wobbleHz: 2.2),
    'fan 350': () => FanGenerator(toneHz: 350, wobbleHz: 0.8),
    'mix rain+thunder': () => Mix2Generator(a: () => rain(), b: () => ThunderstormGenerator(rumble: 3.0)),
    'mix fire+crickets': () => Mix2Generator(a: () => FireplaceGenerator(), b: () => CricketsGenerator()),
    'mix heartbeat+shush': () => Mix2Generator(a: () => HeartbeatGenerator(), b: () => ShushGenerator()),
    'mix white+fan': () => Mix2Generator(a: () => WhiteNoiseGenerator(), b: () => FanGenerator()),
    'mix train+rain': () => Mix2Generator(a: () => TrainGenerator(), b: () => rain()),
    'mix chimes+rain': () => Mix2Generator(a: () => WindChimesGenerator(), b: () => rain()),
    'mix cave+wind': () => Mix2Generator(a: () => CaveDripsGenerator(), b: () => WindGenerator(level: 0.7)),
    'mix ocean+thunder': () => Mix2Generator(a: () => OceanGenerator(), b: () => ThunderstormGenerator(rainMix: 0.2)),
  };
  var bad = 0;
  gens.forEach((name, make) {
    final g = make();
    final out = List<double>.filled(44100 * 5, 0);
    g.render(out, out.length, Random(42));
    var peak = 0.0, sum = 0.0;
    var finite = true;
    for (final v in out) {
      if (!v.isFinite) { finite = false; break; }
      if (v.abs() > peak) peak = v.abs();
      sum += v * v;
    }
    final rms = sqrt(sum / out.length);
    final ok = finite && peak <= 1.0 && rms > 0.005;
    if (!ok) { bad++; print('FAIL $name peak=$peak rms=$rms finite=$finite'); }
  });
  print(bad == 0 ? 'ALL ${gens.length} GENERATOR CONFIGS OK' : '$bad FAILURES');
}
