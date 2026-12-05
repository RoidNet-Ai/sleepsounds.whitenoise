import 'dart:io';
import 'dart:typed_data';

/// Writes interleaved 16-bit PCM stereo samples to a standard RIFF/WAVE file.
Future<void> writeWavFile(
  String path,
  List<double> interleavedStereo, {
  int sampleRate = 44100,
}) async {
  final bytes = buildWavBytes(interleavedStereo, sampleRate: sampleRate);
  await File(path).writeAsBytes(bytes, flush: true);
}

/// Builds the full WAV byte payload (header + PCM data).
Uint8List buildWavBytes(
  List<double> interleavedStereo, {
  int sampleRate = 44100,
  int channels = 2,
}) {
  final frames = interleavedStereo.length ~/ channels;
  final dataSize = frames * channels * 2;
  final byteRate = sampleRate * channels * 2;
  final blockAlign = channels * 2;

  final header = ByteData(44);
  void ascii(int offset, String s) {
    for (var i = 0; i < s.length; i++) {
      header.setUint8(offset + i, s.codeUnitAt(i));
    }
  }

  ascii(0, 'RIFF');
  header.setUint32(4, 36 + dataSize, Endian.little);
  ascii(8, 'WAVE');
  ascii(12, 'fmt ');
  header.setUint32(16, 16, Endian.little); // PCM chunk size
  header.setUint16(20, 1, Endian.little); // PCM format
  header.setUint16(22, channels, Endian.little);
  header.setUint32(24, sampleRate, Endian.little);
  header.setUint32(28, byteRate, Endian.little);
  header.setUint16(32, blockAlign, Endian.little);
  header.setUint16(34, 16, Endian.little); // bits per sample
  ascii(36, 'data');
  header.setUint32(40, dataSize, Endian.little);

  final pcm = ByteData(dataSize);
  for (var i = 0; i < frames * channels; i++) {
    final v = interleavedStereo[i].clamp(-1.0, 1.0);
    pcm.setInt16(i * 2, (v * 32767).round(), Endian.little);
  }

  final out = Uint8List(44 + dataSize);
  out.setRange(0, 44, header.buffer.asUint8List());
  out.setRange(44, out.length, pcm.buffer.asUint8List());
  return out;
}
