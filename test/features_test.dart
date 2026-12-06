import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sleep_sounds/core/audio/dsp.dart';
import 'package:sleep_sounds/core/audio/sound_catalog.dart';
import 'package:sleep_sounds/core/store/app_store.dart';

void main() {
  test('catalog has 102 unique sounds and every curated mix resolves', () {
    expect(kSoundCatalog.length, 102);
    expect(kSoundCatalog.map((d) => d.id).toSet().length, 102);
    for (final m in curatedMixes()) {
      for (final id in m.volumes.keys) {
        expect(kSoundCatalog.any((d) => d.id == id), isTrue,
            reason: '${m.id} uses unknown sound $id');
      }
    }
  });

  test('every sound is audible but not clipping hot (RMS 0.01..0.75)', () {
    for (final def in kSoundCatalog) {
      if (def.asset != null) continue;
      final gen = def.make!();
      final out = List<double>.filled(kSampleRate * 3, 0);
      gen.render(out, out.length, Random(5));
      var sum = 0.0;
      for (final v in out) {
        sum += v * v;
      }
      final rms = sqrt(sum / out.length);
      expect(rms, greaterThan(0.01), reason: '${def.id} too quiet ($rms)');
      expect(rms, lessThan(0.75), reason: '${def.id} too loud ($rms)');
    }
  });

  test('favorites and reminder persist', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final c = ProviderContainer(
        overrides: [prefsProvider.overrideWithValue(prefs)]);
    addTearDown(c.dispose);
    final n = c.read(appProvider.notifier);
    await n.toggleFavoriteSound('rain');
    await n.toggleFavoriteMix('curated_focus');
    await n.setReminderMinutes(22 * 60 + 30);
    expect(c.read(appProvider).favoriteSounds, ['rain']);
    expect(prefs.getStringList('favoriteSounds'), ['rain']);
    expect(c.read(appProvider).reminderMinutes, 1350);
    await n.toggleFavoriteSound('rain');
    expect(c.read(appProvider).favoriteSounds, isEmpty);
    await n.setReminderMinutes(null);
    expect(prefs.getInt('reminderMinutes'), isNull);
  });
}
