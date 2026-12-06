import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sleep_sounds/core/audio/sound_catalog.dart';

void main() {
  test('asset-backed sounds: file exists, >10KB, credited in CREDITS.md', () {
    final credits = File('assets/sounds/CREDITS.md').readAsStringSync();
    final assetDefs = kSoundCatalog.where((d) => d.asset != null).toList();
    expect(assetDefs.length, greaterThanOrEqualTo(20));
    for (final d in assetDefs) {
      final f = File(d.asset!);
      expect(f.existsSync(), isTrue, reason: d.id);
      expect(f.lengthSync(), greaterThan(10 * 1024), reason: d.id);
      final oggName = d.asset!.split('/').last.replaceAll('.ogg', '');
      expect(credits.contains('- $oggName:'), isTrue,
          reason: '${d.id} missing from CREDITS.md');
    }
  });

  test('generated-only sounds have a make function', () {
    for (final d in kSoundCatalog) {
      expect(d.make != null || d.asset != null, isTrue, reason: d.id);
    }
  });

  test('catalog ids are unique', () {
    final ids = kSoundCatalog.map((d) => d.id).toSet();
    expect(ids.length, kSoundCatalog.length);
  });
}
