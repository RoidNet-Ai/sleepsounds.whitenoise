import 'dart:typed_data';
import 'dart:math';

import 'package:sleep_sounds/core/audio/dsp.dart';
import 'package:sleep_sounds/core/audio/sound_catalog.dart';
import 'package:sleep_sounds/core/audio/wav_writer.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('generators', () {
    test('every catalog sound renders finite samples in range', () {
      for (final def in kSoundCatalog) {
        if (def.asset != null) continue;
        final gen = def.make!();
        final out = List<double>.filled(44100, 0);
        gen.render(out, 44100, Random(7));
        var peak = 0.0;
        for (final s in out) {
          expect(s.isFinite, isTrue, reason: def.id);
          expect(s.abs() <= 1.0, isTrue, reason: def.id);
          if (s.abs() > peak) peak = s.abs();
        }
        // Not silence.
        expect(peak, greaterThan(0.01), reason: def.id);
      }
    });

    test('white noise has flat spectrum (high mean absolute diff)', () {
      final out = List<double>.filled(44100, 0);
      WhiteNoiseGenerator().render(out, 44100, Random(1));
      var diff = 0.0;
      for (var i = 1; i < out.length; i++) {
        diff += (out[i] - out[i - 1]).abs();
      }
      expect(diff / out.length, greaterThan(0.2));
    });

    test('brown noise is smoother than white noise', () {
      double meanDiff(List<double> o) {
        var d = 0.0;
        for (var i = 1; i < o.length; i++) {
          d += (o[i] - o[i - 1]).abs();
        }
        return d / o.length;
      }

      final white = List<double>.filled(44100, 0);
      WhiteNoiseGenerator().render(white, 44100, Random(1));
      final brown = List<double>.filled(44100, 0);
      BrownNoiseGenerator().render(brown, 44100, Random(1));
      expect(meanDiff(brown), lessThan(meanDiff(white)));
    });

    test('thunderstorm contains low-frequency rumble events', () {
      final gen = ThunderstormGenerator();
      final out = List<double>.filled(44100 * 20, 0);
      gen.render(out, out.length, Random(3));
      // Long render must stay in range and produce some loud samples.
      var peak = 0.0;
      for (final s in out) {
        expect(s.abs() <= 1.0, isTrue);
        if (s.abs() > peak) peak = s.abs();
      }
      expect(peak, greaterThan(0.2));
    });
  });

  group('seamless loop rendering', () {
    test('loop boundary is continuous', () {
      final samples = renderSeamlessStereoLoop(
        make: OceanGenerator.new,
        seconds: 6,
        sampleRate: 8000,
        seed: 5,
      );
      final frames = samples.length ~/ 2;
      // The wrap point: last frame -> first frame must not jump harder than
      // typical consecutive-frame movement.
      var typical = 0.0;
      for (var i = 1; i < frames; i++) {
        typical += (samples[i * 2] - samples[(i - 1) * 2]).abs();
      }
      typical /= frames;
      final wrapJump =
          (samples[0] - samples[(frames - 1) * 2]).abs();
      expect(wrapJump, lessThan(typical * 3 + 0.05));
    });

    test('output length is seconds * rate - fade', () {
      final samples = renderSeamlessStereoLoop(
        make: WhiteNoiseGenerator.new,
        seconds: 4,
        sampleRate: 8000,
        fadeSeconds: 0.5,
      );
      expect(samples.length, (4 * 8000 - 4000) * 2);
    });
  });

  group('wav writer', () {
    test('header is a valid RIFF/WAVE with correct sizes', () {
      final samples = List<double>.filled(2000, 0.5);
      final bytes = buildWavBytes(samples, sampleRate: 44100);
      expect(String.fromCharCodes(bytes.sublist(0, 4)), 'RIFF');
      expect(String.fromCharCodes(bytes.sublist(8, 12)), 'WAVE');
      final dataSize = 1000 * 2 * 2;
      expect(bytes.length, 44 + dataSize);
      // RIFF chunk size field
      final riffSize = bytes.buffer
          .asByteData()
          .getUint32(4, Endian.little);
      expect(riffSize, 36 + dataSize);
      // Channel count and sample rate
      expect(
          bytes.buffer.asByteData().getUint16(22, Endian.little), 2);
      expect(bytes.buffer.asByteData().getUint32(24, Endian.little),
          44100);
    });

    test('samples clamp to 16-bit range', () {
      final bytes = buildWavBytes([2.0, -2.0, 0.0, 1.0]);
      final data = bytes.buffer.asByteData();
      expect(data.getInt16(44, Endian.little), 32767);
      expect(data.getInt16(46, Endian.little), -32767);
      expect(data.getInt16(48, Endian.little), 0);
    });
  });

  group('normalize', () {
    test('scales to the requested peak', () {
      final s = [0.1, -0.2, 0.05];
      normalize(s, peak: 0.9);
      expect(s.map((e) => e.abs()).reduce(max), closeTo(0.9, 1e-9));
    });
  });

test('shush generator: bounded, rhythmic, quieter between swells', () {
  final g = ShushGenerator();
  final r = Random(1);
  final out = List<double>.filled(kSampleRate * 3, 0);
  g.render(out, out.length, r);
  expect(out.every((s) => s.abs() <= 1.0), isTrue);
  double energy(int from, int to) {
    var e = 0.0;
    for (var i = from; i < to; i++) {
      e += out[i] * out[i];
    }
    return e / (to - from);
  }

  // The swell starts each 1.2 s period; the tail is quiet.
  final swell = energy((kSampleRate * 0.1).round(), (kSampleRate * 0.35).round());
  final tail = energy((kSampleRate * 1.05).round(), (kSampleRate * 1.19).round());
  expect(swell, greaterThan(tail * 4));
});

test('baby sounds exist in the catalog and are constructible', () {
  final baby = kSoundCatalog.where((d) => d.category == SoundCategory.baby);
  expect(baby.map((d) => d.id),
      [
        'baby_shush',
        'baby_womb',
        'baby_pink',
        'baby_fan',
        'shush_rain',
        'heartbeat_shush',
      ]);
  for (final d in baby) {
    final g = d.make!();
    final out = List<double>.filled(2048, 0.0);
    g.render(out, out.length, Random(7));
    expect(out.every((s) => s.abs() <= 1.0), isTrue, reason: d.id);
  }
});
}
