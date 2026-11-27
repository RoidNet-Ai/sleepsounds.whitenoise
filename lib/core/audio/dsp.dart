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
  RainGenerator({this.heavy = false});
  final bool heavy;
  final _lp = OnePoleLowPass(2800);
  final _hp = OnePoleHighPass(250);
  double _drop = 0; // current droplet envelope
  final _dropBp = OnePoleHighPass(3000);

  @override
  void render(List<double> out, int frames, Random random) {
    final dropChance = heavy ? 0.004 : 0.0016;
    final body = heavy ? 1.15 : 0.8;
    for (var i = 0; i < frames; i++) {
      final w = random.nextDouble() * 2 - 1;
      var s = _hp.next(_lp.next(w)) * 2.4 * body;
      // Droplet: short bright tick with fast decay.
      if (random.nextDouble() < dropChance) _drop = 0.5 + random.nextDouble() * 0.5;
      _drop *= 0.9965;
      s += _dropBp.next(_drop * (random.nextDouble() * 2 - 1)) * (heavy ? 0.9 : 0.7);
      out[i] = s.clamp(-1.0, 1.0);
    }
  }
}

/// Thunderstorm: rain bed plus scheduled low-frequency thunder rumbles.
class ThunderstormGenerator extends SoundGenerator {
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
      out[i] = (out[i] * 0.75 + _rumbleLp.next(w) * _rumbleEnv * 2.6)
          .clamp(-1.0, 1.0);
    }
  }
}

/// Ocean waves: pink noise with a slow swell LFO driving both amplitude and
/// brightness. The LFO period always divides the loop length, so the loop is
/// seamless before crossfading.
class OceanGenerator extends SoundGenerator {
  OceanGenerator({int loopSeconds = 30, int swellCycles = 4})
      : _swellPhaseStep =
            2 * pi * swellCycles / (loopSeconds * kSampleRate);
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
  final _lp = OnePoleLowPass(2400);
  final _hp = OnePoleHighPass(700);
  double _modPhase = 0;
  final double _modRate = 2 * pi * 7 / kSampleRate;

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
  final _lp = OnePoleLowPass(600);
  double _gustPhase = 0;
  final double _gustRate = 2 * pi * 0.07 / kSampleRate;
  double _y = 0;

  @override
  void render(List<double> out, int frames, Random random) {
    for (var i = 0; i < frames; i++) {
      _gustPhase += _gustRate * (0.6 + random.nextDouble() * 0.8);
      if (_gustPhase > 2 * pi) _gustPhase -= 2 * pi;
      final gust = 0.45 + 0.55 * (0.5 + 0.5 * sin(_gustPhase));
      _lp.cutoff = 250 + 700 * gust;
      final w = random.nextDouble() * 2 - 1;
      _y = (_y + 0.03 * w) / 1.03;
      out[i] = (_lp.next(_y * 8) * gust * 1.5).clamp(-1.0, 1.0);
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
        _samplesToPattern = (kSampleRate * (0.4 + random.nextDouble() * 1.4)).round();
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
  final _lp = OnePoleLowPass(500);
  final _crackleBp = OnePoleHighPass(1800);
  double _crackle = 0;

  @override
  void render(List<double> out, int frames, Random random) {
    for (var i = 0; i < frames; i++) {
      final w = random.nextDouble() * 2 - 1;
      var s = _lp.next(w) * 2.6;
      if (random.nextDouble() < 0.0007) {
        _crackle = 0.4 + random.nextDouble() * 0.6;
      }
      _crackle *= 0.9955;
      s += _crackleBp.next(_crackle * (random.nextDouble() * 2 - 1)) * 0.8;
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
        _samplesToBump = (kSampleRate * (2.5 + random.nextDouble() * 5)).round();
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

  // out has length frames - fadeFrames; the last fadeFrames of the output
  // blend the tail of the render into its own head, so when the player wraps
  // to sample 0 the waveform continues smoothly.
  final out = List<double>.filled(outFrames * 2, 0);
  for (var i = 0; i < outFrames; i++) {
    out[i * 2] = left[i];
    out[i * 2 + 1] = right[i];
  }
  // Overwrite the output's last fadeFrames with the tail-to-head blend.
  for (var j = 0; j < fadeFrames; j++) {
    final t = j / fadeFrames;
    final tailIndex = outFrames + j; // within [frames - fade, frames)
    final headIndex = j;
    final i = outFrames - fadeFrames + j;
    out[i * 2] = left[tailIndex] * (1 - t) + left[headIndex] * t;
    out[i * 2 + 1] = right[tailIndex] * (1 - t) + right[headIndex] * t;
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
