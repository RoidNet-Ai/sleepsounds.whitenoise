import 'dart:math';

/// Procedural sound generators.
///
/// Every sound in the app is synthesized in real time (no bundled audio
/// files), which keeps the APK small, avoids any licensing issues and lets
/// loops be rendered seamlessly at any length.
///
/// Generators are stateful (filter memory, LFO phases) and render mono
/// floating point samples in [-1, 1]. The [renderStereo] helper runs two
/// independent instances for left/right so the result has natural width.

const int kSampleRate = 44100;

abstract class SoundGenerator {
  /// Render [frames] mono samples into [out] (out.length == frames).
  void render(List<double> out, int frames, Random random);
}

/// One-pole low-pass filter.
class OnePoleLowPass {
  OnePoleLowPass(double cutoffHz, {int sampleRate = kSampleRate})
    : _a = 1 - exp(-2 * pi * cutoffHz / sampleRate);
  double _a;
  double _y = 0;

  set cutoff(double cutoffHz) =>
      _a = 1 - exp(-2 * pi * cutoffHz / kSampleRate).clamp(0.0001, 1.0);

  double next(double x) {
    _y += _a * (x - _y);
    return _y;
  }
}

/// One-pole high-pass filter.
class OnePoleHighPass {
  OnePoleHighPass(double cutoffHz) : _lp = OnePoleLowPass(cutoffHz);
  final OnePoleLowPass _lp;
  double next(double x) => x - _lp.next(x);
}

/// White noise: full-spectrum uniform random.
class WhiteNoiseGenerator extends SoundGenerator {
  @override
  void render(List<double> out, int frames, Random random) {
    for (var i = 0; i < frames; i++) {
      out[i] = (random.nextDouble() * 2 - 1) * 0.5;
    }
  }
}

/// Pink noise (Paul Kellet's economical approximation): -3 dB/octave.
class PinkNoiseGenerator extends SoundGenerator {
  double _b0 = 0, _b1 = 0, _b2 = 0;

  @override
  void render(List<double> out, int frames, Random random) {
    for (var i = 0; i < frames; i++) {
      final w = random.nextDouble() * 2 - 1;
      _b0 = 0.99765 * _b0 + w * 0.0990460;
      _b1 = 0.96300 * _b1 + w * 0.2965164;
      _b2 = 0.57000 * _b2 + w * 1.0526913;
      out[i] = ((_b0 + _b1 + _b2 + w * 0.1848) * 0.18).clamp(-1.0, 1.0);
    }
  }
}

/// Brown (red) noise: integrated white noise with leak, -6 dB/octave.
class BrownNoiseGenerator extends SoundGenerator {
  double _y = 0;

  @override
  void render(List<double> out, int frames, Random random) {
    for (var i = 0; i < frames; i++) {
      final w = random.nextDouble() * 2 - 1;
      _y = (_y + 0.02 * w) / 1.02;
      out[i] = _y * 3.5;
    }
  }
}

/// Gentle rain: shaped broadband noise with random droplet transients.
class RainGenerator extends SoundGenerator {
  RainGenerator({
    this.heavy = false,
    this.lpHz = 2800,
    this.hpHz = 250,
    this.dropChance,
    this.dropDecay = 0.9965,
    this.dropHpHz = 3000,
    this.bodyGain,
    this.dropGain,
  });
  final bool heavy;
  final double lpHz;
  final double hpHz;
  final double? dropChance;
  final double dropDecay;
  final double dropHpHz;
  final double? bodyGain;
  final double? dropGain;
  late final _lp = OnePoleLowPass(lpHz);
  late final _hp = OnePoleHighPass(hpHz);
  double _drop = 0; // current droplet envelope
  late final _dropBp = OnePoleHighPass(dropHpHz);

  @override
  void render(List<double> out, int frames, Random random) {
    final chance = dropChance ?? (heavy ? 0.004 : 0.0016);
    final body = bodyGain ?? (heavy ? 1.15 : 0.8);
    final dg = dropGain ?? (heavy ? 0.9 : 0.7);
    for (var i = 0; i < frames; i++) {
      final w = random.nextDouble() * 2 - 1;
      var s = _hp.next(_lp.next(w)) * 2.4 * body;
      // Droplet: short bright tick with fast decay.
      if (random.nextDouble() < chance) _drop = 0.5 + random.nextDouble() * 0.5;
      _drop *= dropDecay;
      s += _dropBp.next(_drop * (random.nextDouble() * 2 - 1)) * dg;
      out[i] = s.clamp(-1.0, 1.0);
    }
  }
}

/// Thunderstorm: rain bed plus scheduled low-frequency thunder rumbles.
class ThunderstormGenerator extends SoundGenerator {
  ThunderstormGenerator({this.rainMix = 0.75, this.rumble = 2.6});
  final double rainMix;
  final double rumble;
  final RainGenerator _rain = RainGenerator();
  final OnePoleLowPass _rumbleLp = OnePoleLowPass(120);
  double _rumbleEnv = 0;
  int _samplesToNext = kSampleRate * 4;
  double _rumbleDecay = 0.9995;

  @override
  void render(List<double> out, int frames, Random random) {
    _rain.render(out, frames, random);
    for (var i = 0; i < frames; i++) {
      _samplesToNext--;
      if (_samplesToNext <= 0) {
        _rumbleEnv = 0.85 + random.nextDouble() * 0.15;
        _rumbleDecay = 0.99990 + random.nextDouble() * 0.00008;
        _samplesToNext = (kSampleRate * (7 + random.nextDouble() * 11)).round();
      }
      _rumbleEnv *= _rumbleDecay;
      final w = random.nextDouble() * 2 - 1;
      out[i] = (out[i] * rainMix + _rumbleLp.next(w) * _rumbleEnv * rumble)
          .clamp(-1.0, 1.0);
    }
  }
}

/// Ocean waves: pink noise with a slow swell LFO driving both amplitude and
/// brightness. The LFO period always divides the loop length, so the loop is
/// seamless before crossfading.
class OceanGenerator extends SoundGenerator {
  OceanGenerator({int loopSeconds = 30, int swellCycles = 4})
    : _swellPhaseStep = 2 * pi * swellCycles / (loopSeconds * kSampleRate);
  final double _swellPhaseStep;
  double _phase = 0;
  final _lp = OnePoleLowPass(900);
  final _hp = OnePoleHighPass(60);
  double _b0 = 0, _b1 = 0, _b2 = 0;

  double _pink(Random r) {
    final w = r.nextDouble() * 2 - 1;
    _b0 = 0.99765 * _b0 + w * 0.0990460;
    _b1 = 0.96300 * _b1 + w * 0.2965164;
    _b2 = 0.57000 * _b2 + w * 1.0526913;
    return (_b0 + _b1 + _b2 + w * 0.1848) * 0.18;
  }

  @override
  void render(List<double> out, int frames, Random random) {
    for (var i = 0; i < frames; i++) {
      _phase += _swellPhaseStep;
      if (_phase > 2 * pi) _phase -= 2 * pi;
      // Swell: 0..1, eased so the crash is faster than the retreat.
      final s = (1 - cos(_phase)) / 2;
      final swell = s * s * (3 - 2 * s);
      _lp.cutoff = 350 + 1500 * swell;
      final body = _pink(random);
      final s2 = _hp.next(_lp.next(body)) * (0.35 + 1.9 * swell);
      out[i] = s2.clamp(-1.0, 1.0);
    }
  }
}

/// River / stream: bright, lively babble from fast-wandering band filtering.
class StreamGenerator extends SoundGenerator {
  StreamGenerator({double lowHz = 2400, double highHz = 700, double rateHz = 7})
    : _lp = OnePoleLowPass(lowHz),
      _hp = OnePoleHighPass(highHz),
      _modRate = 2 * pi * rateHz / kSampleRate;
  final OnePoleLowPass _lp;
  final OnePoleHighPass _hp;
  double _modPhase = 0;
  final double _modRate;

  @override
  void render(List<double> out, int frames, Random random) {
    for (var i = 0; i < frames; i++) {
      _modPhase += _modRate * (0.7 + random.nextDouble() * 0.6);
      if (_modPhase > 2 * pi) _modPhase -= 2 * pi;
      final gurgle = 0.75 + 0.25 * sin(_modPhase);
      final w = random.nextDouble() * 2 - 1;
      out[i] = (_hp.next(_lp.next(w)) * 2.6 * gurgle).clamp(-1.0, 1.0);
    }
  }
}

/// Waterfall: steady, dense broadband wash with low-end body.
class WaterfallGenerator extends SoundGenerator {
  final _lp = OnePoleLowPass(5000);
  final _low = OnePoleLowPass(180);
  final _hp = OnePoleHighPass(80);

  @override
  void render(List<double> out, int frames, Random random) {
    for (var i = 0; i < frames; i++) {
      final w = random.nextDouble() * 2 - 1;
      final s = _hp.next(_lp.next(w)) * 1.7 + _low.next(w) * 2.2;
      out[i] = (s * 0.55).clamp(-1.0, 1.0);
    }
  }
}

/// Wind: brown-ish noise through a slowly wandering low-pass with gusts.
class WindGenerator extends SoundGenerator {
  WindGenerator({
    this.baseHz = 250,
    this.rangeHz = 700,
    this.gustHz = 0.07,
    this.level = 1.5,
  });
  final double baseHz;
  final double rangeHz;
  final double gustHz;
  final double level;
  late final _lp = OnePoleLowPass(baseHz + rangeHz);
  double _gustPhase = 0;
  late final double _gustRate = 2 * pi * gustHz / kSampleRate;
  double _y = 0;

  @override
  void render(List<double> out, int frames, Random random) {
    for (var i = 0; i < frames; i++) {
      _gustPhase += _gustRate * (0.6 + random.nextDouble() * 0.8);
      if (_gustPhase > 2 * pi) _gustPhase -= 2 * pi;
      final gust = 0.45 + 0.55 * (0.5 + 0.5 * sin(_gustPhase));
      _lp.cutoff = baseHz + rangeHz * gust;
      final w = random.nextDouble() * 2 - 1;
      _y = (_y + 0.03 * w) / 1.03;
      out[i] = (_lp.next(_y * 8) * gust * level).clamp(-1.0, 1.0);
    }
  }
}

/// Forest night: distant crickets over a dark, quiet noise bed.
class CricketsGenerator extends SoundGenerator {
  final _bedLp = OnePoleLowPass(400);
  double _chirpPhase = 0;
  double _amPhase = 0;
  double _cricketGain = 0;
  int _samplesToPattern = 0;
  double _patternDuty = 0.5;
  double _freq = 4200;

  @override
  void render(List<double> out, int frames, Random random) {
    for (var i = 0; i < frames; i++) {
      _samplesToPattern--;
      if (_samplesToPattern <= 0) {
        // New cricket pattern: chirp rate and tone vary slightly.
        _samplesToPattern = (kSampleRate * (0.4 + random.nextDouble() * 1.4))
            .round();
        _patternDuty = random.nextDouble() < 0.6 ? 1.0 : 0.0;
        _freq = 3900 + random.nextDouble() * 900;
        _cricketGain = 0.25 + random.nextDouble() * 0.45;
      }
      final bed = _bedLp.next(random.nextDouble() * 2 - 1) * 0.5;
      _chirpPhase += 2 * pi * _freq / kSampleRate;
      if (_chirpPhase > 2 * pi) _chirpPhase -= 2 * pi;
      _amPhase += 2 * pi * 34 / kSampleRate; // wingbeat flutter
      if (_amPhase > 2 * pi) _amPhase -= 2 * pi;
      final am = sin(_amPhase) > 0 ? 1.0 : 0.0;
      final chirp = sin(_chirpPhase) * am * _patternDuty * _cricketGain;
      out[i] = (bed + chirp * 0.35).clamp(-1.0, 1.0);
    }
  }
}

/// Fireplace: warm low rumble with random bright crackles.
class FireplaceGenerator extends SoundGenerator {
  FireplaceGenerator({
    this.lowHz = 500,
    this.crackleChance = 0.0007,
    this.crackleGain = 0.8,
    this.bodyGain = 2.6,
  });
  final double lowHz;
  final double crackleChance;
  final double crackleGain;
  final double bodyGain;
  late final _lp = OnePoleLowPass(lowHz);
  final _crackleBp = OnePoleHighPass(1800);
  double _crackle = 0;

  @override
  void render(List<double> out, int frames, Random random) {
    for (var i = 0; i < frames; i++) {
      final w = random.nextDouble() * 2 - 1;
      var s = _lp.next(w) * bodyGain;
      if (random.nextDouble() < crackleChance) {
        _crackle = 0.4 + random.nextDouble() * 0.6;
      }
      _crackle *= 0.9955;
      s +=
          _crackleBp.next(_crackle * (random.nextDouble() * 2 - 1)) *
          crackleGain;
      out[i] = s.clamp(-1.0, 1.0);
    }
  }
}

/// Steady fan: mid-band noise with a slow mechanical wobble.
class FanGenerator extends SoundGenerator {
  FanGenerator({this.toneHz = 500, this.wobbleHz = 1.6});
  final double toneHz;
  final double wobbleHz;
  late final _lp = OnePoleLowPass(toneHz * 1.9);
  late final _hp = OnePoleHighPass(toneHz * 0.5);
  double _phase = 0;

  @override
  void render(List<double> out, int frames, Random random) {
    for (var i = 0; i < frames; i++) {
      _phase += 2 * pi * wobbleHz / kSampleRate;
      if (_phase > 2 * pi) _phase -= 2 * pi;
      final wobble = 0.9 + 0.1 * sin(_phase);
      final w = random.nextDouble() * 2 - 1;
      out[i] = (_hp.next(_lp.next(w)) * 2.8 * wobble).clamp(-1.0, 1.0);
    }
  }
}

/// Air conditioner: low compressor hum plus soft air hiss.
class AirConditionerGenerator extends SoundGenerator {
  final _humLp = OnePoleLowPass(240);
  final _hissLp = OnePoleLowPass(1800);
  final _hissHp = OnePoleHighPass(900);
  double _phase = 0;

  @override
  void render(List<double> out, int frames, Random random) {
    for (var i = 0; i < frames; i++) {
      _phase += 2 * pi * 1.1 / kSampleRate;
      if (_phase > 2 * pi) _phase -= 2 * pi;
      final w = random.nextDouble() * 2 - 1;
      final hum = _humLp.next(w) * (2.4 + 0.5 * sin(_phase));
      final hiss = _hissHp.next(_hissLp.next(w)) * 1.6;
      out[i] = ((hum + hiss) * 0.5).clamp(-1.0, 1.0);
    }
  }
}

/// Airplane cabin: smooth, deep, constant roar.
class AirplaneGenerator extends SoundGenerator {
  final _lp = OnePoleLowPass(700);
  final _hp = OnePoleHighPass(120);
  double _phase = 0;

  @override
  void render(List<double> out, int frames, Random random) {
    for (var i = 0; i < frames; i++) {
      _phase += 2 * pi * 0.4 / kSampleRate;
      if (_phase > 2 * pi) _phase -= 2 * pi;
      final w = random.nextDouble() * 2 - 1;
      final drift = 0.92 + 0.08 * sin(_phase);
      out[i] = (_hp.next(_lp.next(w)) * 3.4 * drift).clamp(-1.0, 1.0);
    }
  }
}

/// Car ride (rain on the highway optional feel): cabin rumble with gentle
/// road texture.
class CarRideGenerator extends SoundGenerator {
  final _lp = OnePoleLowPass(420);
  final _hp = OnePoleHighPass(90);
  double _bumpEnv = 0;
  int _samplesToBump = kSampleRate * 3;

  @override
  void render(List<double> out, int frames, Random random) {
    for (var i = 0; i < frames; i++) {
      _samplesToBump--;
      if (_samplesToBump <= 0) {
        _bumpEnv = 0.25 + random.nextDouble() * 0.2;
        _samplesToBump = (kSampleRate * (2.5 + random.nextDouble() * 5))
            .round();
      }
      _bumpEnv *= 0.9993;
      final w = random.nextDouble() * 2 - 1;
      final s = _hp.next(_lp.next(w)) * (3.0 + _bumpEnv * 2.4);
      out[i] = s.clamp(-1.0, 1.0);
    }
  }
}

/// Renders a seamless stereo loop for [make].
///
/// Two independent generator instances produce decorrelated channels for
/// natural width. The head of the render is crossfaded into its tail
/// (overlap-add) so the loop wraps with zero discontinuity, for any
/// generator, without needing periodicity.
///
/// Returns interleaved stereo samples (L, R, L, R, ...) in [-1, 1].
List<double> renderSeamlessStereoLoop({
  required SoundGenerator Function() make,
  required int seconds,
  int sampleRate = kSampleRate,
  double fadeSeconds = 1.5,
  int seed = 42,
}) {
  final frames = seconds * sampleRate;
  final fadeFrames = (fadeSeconds * sampleRate).round();
  final outFrames = frames - fadeFrames;
  final rngL = Random(seed);
  final rngR = Random(seed + 1);
  final genL = make();
  final genR = make();

  final left = List<double>.filled(frames, 0);
  final right = List<double>.filled(frames, 0);
  genL.render(left, frames, rngL);
  genR.render(right, frames, rngR);

  // Circular crossfade. The loop is [outFrames] long. Its first fadeFrames
  // blend the render's extra tail (which continues the last output sample)
  // into the render's own samples, so the wrap from the last sample to the
  // first one is as smooth as any two neighbouring samples, even for
  // low-passed sounds where a jump would be an audible click.
  final out = List<double>.filled(outFrames * 2, 0);
  for (var i = 0; i < outFrames; i++) {
    out[i * 2] = left[i];
    out[i * 2 + 1] = right[i];
  }
  for (var j = 0; j < fadeFrames; j++) {
    final t = j / fadeFrames;
    final tailIndex = outFrames + j; // within [frames - fade, frames)
    out[j * 2] = left[tailIndex] * (1 - t) + left[j] * t;
    out[j * 2 + 1] = right[tailIndex] * (1 - t) + right[j] * t;
  }
  return out;
}

/// Peak-normalizes interleaved samples to [peak].
void normalize(List<double> samples, {double peak = 0.89}) {
  var maxAbs = 0.0;
  for (final s in samples) {
    final a = s.abs();
    if (a > maxAbs) maxAbs = a;
  }
  if (maxAbs < 1e-6) return;
  final g = peak / maxAbs;
  for (var i = 0; i < samples.length; i++) {
    samples[i] *= g;
  }
}

/// Green noise: the mid-band of white noise, centered near 500 Hz.
class GreenNoiseGenerator extends SoundGenerator {
  final _lp = OnePoleLowPass(900);
  final _lp2 = OnePoleLowPass(900);
  final _hp = OnePoleHighPass(250);
  final _hp2 = OnePoleHighPass(250);

  @override
  void render(List<double> out, int frames, Random random) {
    for (var i = 0; i < frames; i++) {
      final w = random.nextDouble() * 2 - 1;
      out[i] = (_hp2.next(_hp.next(_lp2.next(_lp.next(w)))) * 4.2).clamp(
        -1.0,
        1.0,
      );
    }
  }
}

/// Rain on leaves: soft, bright patter with many small irregular drops.
class RainLeavesGenerator extends SoundGenerator {
  final _lp = OnePoleLowPass(5200);
  final _hp = OnePoleHighPass(900);
  final _tick = OnePoleHighPass(2200);
  double _drop = 0;

  @override
  void render(List<double> out, int frames, Random random) {
    for (var i = 0; i < frames; i++) {
      final w = random.nextDouble() * 2 - 1;
      var s = _hp.next(_lp.next(w)) * 1.5;
      if (random.nextDouble() < 0.006) _drop = 0.4 + random.nextDouble() * 0.6;
      _drop *= 0.992;
      s += _tick.next(_drop * (random.nextDouble() * 2 - 1)) * 1.1;
      out[i] = s.clamp(-1.0, 1.0);
    }
  }
}

/// Wind chimes: soft pentatonic bell pings that ring out and overlap.
class WindChimesGenerator extends SoundGenerator {
  static const _notes = [523.25, 587.33, 659.25, 783.99, 880.0, 1046.5];
  final List<double> _phase = List.filled(4, 0);
  final List<double> _freq = List.filled(4, 880);
  final List<double> _env = List.filled(4, 0);
  final _air = OnePoleLowPass(300);
  int _next = kSampleRate;

  @override
  void render(List<double> out, int frames, Random random) {
    for (var i = 0; i < frames; i++) {
      if (--_next <= 0) {
        final v = random.nextInt(4);
        _freq[v] = _notes[random.nextInt(_notes.length)];
        _env[v] = 0.35 + random.nextDouble() * 0.4;
        _next = (kSampleRate * (0.5 + random.nextDouble() * 2.5)).round();
      }
      var s = 0.0;
      for (var v = 0; v < 4; v++) {
        if (_env[v] < 0.0005) continue;
        _phase[v] += 2 * pi * _freq[v] / kSampleRate;
        if (_phase[v] > 2 * pi) _phase[v] -= 2 * pi;
        s += (sin(_phase[v]) + 0.25 * sin(_phase[v] * 2.76)) * _env[v];
        _env[v] *= 0.99993;
      }
      final air = _air.next(random.nextDouble() * 2 - 1) * 0.08;
      out[i] = (s * 0.35 + air).clamp(-1.0, 1.0);
    }
  }
}

/// Night train: steady low rumble with a rhythmic double clack of the rails.
class TrainGenerator extends SoundGenerator {
  final _rumble = OnePoleLowPass(160);
  final _clackLp = OnePoleLowPass(1400);
  final _clackHp = OnePoleHighPass(300);
  int _pos = 0;
  final int _period = (kSampleRate * 0.62).round();

  @override
  void render(List<double> out, int frames, Random random) {
    for (var i = 0; i < frames; i++) {
      _pos = (_pos + 1) % _period;
      final t = _pos / kSampleRate;
      double env(double at) {
        final d = t - at;
        return d < 0 ? 0 : exp(-d * 38);
      }

      final clack = env(0.0) + 0.7 * env(0.14);
      final w = random.nextDouble() * 2 - 1;
      final bed = _rumble.next(w) * 3.0;
      final click = _clackHp.next(_clackLp.next(w)) * clack * 1.6;
      out[i] = (bed * 0.8 + click).clamp(-1.0, 1.0);
    }
  }
}

/// Washing machine: motor hum with a slow sloshing swell.
class WashingMachineGenerator extends SoundGenerator {
  final _lp = OnePoleLowPass(500);
  final _slosh = OnePoleLowPass(1500);
  double _phase = 0;
  double _tone = 0;

  @override
  void render(List<double> out, int frames, Random random) {
    for (var i = 0; i < frames; i++) {
      _phase += 2 * pi * 0.45 / kSampleRate;
      if (_phase > 2 * pi) _phase -= 2 * pi;
      _tone += 2 * pi * 96 / kSampleRate;
      if (_tone > 2 * pi) _tone -= 2 * pi;
      final swell = 0.55 + 0.45 * sin(_phase);
      final w = random.nextDouble() * 2 - 1;
      final s =
          _lp.next(w) * 2.4 + _slosh.next(w) * 0.9 * swell + sin(_tone) * 0.12;
      out[i] = (s * 0.7).clamp(-1.0, 1.0);
    }
  }
}

/// Heartbeat: a slow, warm lub-dub at about 66 bpm over a soft low bed.
class HeartbeatGenerator extends SoundGenerator {
  final _lp = OnePoleLowPass(110);
  final _bed = OnePoleLowPass(180);
  int _pos = 0;
  final int _period = (kSampleRate * 0.9).round();
  double _phase = 0;

  @override
  void render(List<double> out, int frames, Random random) {
    for (var i = 0; i < frames; i++) {
      _pos = (_pos + 1) % _period;
      final t = _pos / kSampleRate;
      double thump(double at, double amp) {
        final d = t - at;
        return d < 0 ? 0 : amp * exp(-d * 24);
      }

      final env = thump(0.0, 1.0) + thump(0.26, 0.7);
      _phase += 2 * pi * 58 / kSampleRate;
      if (_phase > 2 * pi) _phase -= 2 * pi;
      final w = random.nextDouble() * 2 - 1;
      final beat = (sin(_phase) * 0.7 + _lp.next(w) * 2.0) * env;
      final bed = _bed.next(w) * 0.5;
      out[i] = (beat * 0.9 + bed * 0.4).clamp(-1.0, 1.0);
    }
  }
}

/// Rhythmic "shh": high-passed noise with a repeating swell, like a parent
/// shushing. Period about 1.2 seconds.
class ShushGenerator extends SoundGenerator {
  final _hp = OnePoleHighPass(500);
  final _lp = OnePoleLowPass(4000);
  int _pos = 0;
  final int _period = (kSampleRate * 1.2).round();

  @override
  void render(List<double> out, int frames, Random random) {
    for (var i = 0; i < frames; i++) {
      _pos = (_pos + 1) % _period;
      final t = _pos / kSampleRate;
      // Band-shaped noise with a swell that decays to near silence before
      // the period wraps, so the loop seam stays inaudible.
      final env = t < 0.3 ? t / 0.3 : exp(-(t - 0.3) * 5);
      final w = random.nextDouble() * 2 - 1;
      out[i] = (_lp.next(_hp.next(w)) * 1.7 * env * 0.8).clamp(-1.0, 1.0);
    }
  }
}

/// Deep space hum: slowly beating low sine drone over a dark noise bed.
class SpaceHumGenerator extends SoundGenerator {
  static const _freqs = [55.0, 82.6, 110.3, 164.9];
  final _ph = [0.0, 0.0, 0.0, 0.0];
  double _am = 0;
  final _lp = OnePoleLowPass(180);

  @override
  void render(List<double> out, int frames, Random random) {
    for (var i = 0; i < frames; i++) {
      _am += 2 * pi * 0.045 / kSampleRate;
      if (_am > 2 * pi) _am -= 2 * pi;
      final swell = 0.75 + 0.25 * sin(_am);
      var s = 0.0;
      for (var k = 0; k < _freqs.length; k++) {
        _ph[k] += 2 * pi * _freqs[k] * (1 + 0.0015 * (k - 1.5)) / kSampleRate;
        if (_ph[k] > 2 * pi) _ph[k] -= 2 * pi;
        s += sin(_ph[k]) * (0.30 / (1 + k * 0.6));
      }
      final bed = _lp.next(random.nextDouble() * 2 - 1) * 1.1;
      out[i] = ((s + bed) * swell).clamp(-1.0, 1.0);
    }
  }
}

/// Underwater: muffled low-passed noise with occasional rising bubbles.
class UnderwaterGenerator extends SoundGenerator {
  final _lp = OnePoleLowPass(260);
  final _lp2 = OnePoleLowPass(260);
  double _bubble = 0;
  double _bubFreq = 500;
  double _bubPhase = 0;

  @override
  void render(List<double> out, int frames, Random random) {
    for (var i = 0; i < frames; i++) {
      final w = random.nextDouble() * 2 - 1;
      var s = _lp2.next(_lp.next(w)) * 7.5;
      if (_bubble < 0.001 && random.nextDouble() < 0.00004) {
        _bubble = 0.5 + random.nextDouble() * 0.4;
        _bubFreq = 350 + random.nextDouble() * 500;
      }
      if (_bubble > 0.001) {
        _bubFreq *= 1.00004; // rises as the bubble shrinks
        _bubPhase += 2 * pi * _bubFreq / kSampleRate;
        if (_bubPhase > 2 * pi) _bubPhase -= 2 * pi;
        s += sin(_bubPhase) * _bubble * 0.22;
        _bubble *= 0.9994;
      }
      out[i] = s.clamp(-1.0, 1.0);
    }
  }
}

/// Cave drips: sparse resonant drops over a very quiet damp rumble.
class CaveDripsGenerator extends SoundGenerator {
  final _lp = OnePoleLowPass(220);
  double _env = 0;
  double _freq = 1200;
  double _phase = 0;
  double _echo = 0;
  final _echoBuf = List<double>.filled(14000, 0);
  int _ei = 0;

  @override
  void render(List<double> out, int frames, Random random) {
    for (var i = 0; i < frames; i++) {
      if (_env < 0.002 && random.nextDouble() < 0.00009) {
        _env = 0.6 + random.nextDouble() * 0.4;
        _freq = 900 + random.nextDouble() * 1100;
      }
      _phase += 2 * pi * _freq / kSampleRate;
      if (_phase > 2 * pi) _phase -= 2 * pi;
      final drop = sin(_phase) * _env;
      _env *= 0.9992;
      _echo = _echoBuf[_ei];
      _echoBuf[_ei] = (drop + _echo * 0.45);
      _ei = (_ei + 1) % _echoBuf.length;
      final bed = _lp.next(random.nextDouble() * 2 - 1) * 0.9;
      out[i] = (bed + drop * 0.45 + _echo * 0.3).clamp(-1.0, 1.0);
    }
  }
}
/// Mixes two generators into one layered ambience. Each layer renders
/// independently; the sum is scaled to stay clear of clipping.
class Mix2Generator extends SoundGenerator {
  Mix2Generator({required this.a, required this.b, this.gainB = 0.8});

  final SoundGenerator Function() a;
  final SoundGenerator Function() b;
  final double gainB;

  late final SoundGenerator _a = a();
  late final SoundGenerator _b = b();

  @override
  void render(List<double> out, int frames, Random random) {
    _a.render(out, frames, random);
    final tmp = List<double>.filled(out.length, 0);
    _b.render(tmp, frames, random);
    for (var i = 0; i < out.length; i++) {
      out[i] = (out[i] + tmp[i] * gainB) * 0.5;
    }
  }
}
