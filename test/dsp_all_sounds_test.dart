import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:sleep_sounds/core/audio/dsp.dart';
import 'package:sleep_sounds/core/audio/wav_writer.dart';
import 'package:sleep_sounds/core/audio/sound_catalog.dart';

void main() {
  test('every catalog sound renders a valid 30s WAV', () {
    for (final def in kSoundCatalog) {
      if (def.asset != null) continue;
      final samples = renderSeamlessStereoLoop(
          make: def.make!, seconds: 30, seed: def.id.hashCode & 0x7fffffff);
      normalize(samples);
      final bytes = buildWavBytes(samples);
      expect(samples.any((s) => s.isNaN || s.isInfinite), false,
          reason: def.id);
      expect(String.fromCharCodes(Uint8List.sublistView(bytes, 0, 4)), 'RIFF',
          reason: def.id);
      expect(bytes.length, greaterThan(44 + 44100 * 20 * 2 * 2), reason: def.id);
      // ignore: avoid_print
      print('ok ${def.id}');
    }
  });
}
