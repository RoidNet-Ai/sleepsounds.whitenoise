import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sleep_sounds/app.dart';
import 'package:sleep_sounds/core/audio/audio_engine.dart';
import 'package:sleep_sounds/core/store/app_store.dart';

import 'store_test.dart' show FakeBackend, FakeCache;
import 'test_overrides.dart';

void main() {
  testWidgets('app boots through splash to onboarding on first run',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(ProviderScope(
      overrides: [
        prefsProvider.overrideWithValue(prefs),
        audioBackendProvider.overrideWithValue(FakeBackend()),
        soundFileCacheProvider.overrideWithValue(FakeCache()),
        stringsTestOverride,
      ],
      child: const SleepSoundsApp(),
    ));
    await tester.pump();
    // Splash shows branding, then routes to onboarding after the min delay.
    expect(find.text('Sleep Sounds: White Noise'), findsWidgets);
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(seconds: 1));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 150));
    }
    expect(find.text('Fall asleep faster'), findsOneWidget);
  });

  testWidgets('returning user lands on the sounds grid', (tester) async {
    SharedPreferences.setMockInitialValues({'onboarded': true});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(ProviderScope(
      overrides: [
        prefsProvider.overrideWithValue(prefs),
        audioBackendProvider.overrideWithValue(FakeBackend()),
        soundFileCacheProvider.overrideWithValue(FakeCache()),
        stringsTestOverride,
      ],
      child: const SleepSoundsApp(),
    ));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(seconds: 1));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 150));
    }
    expect(find.text('White Noise'), findsOneWidget);
    expect(find.text('Brown Noise'), findsOneWidget);
  });

  testWidgets('favorites filter with no favorites shows guidance',
      (tester) async {
    SharedPreferences.setMockInitialValues({'onboarded': true});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(ProviderScope(
      overrides: [
        prefsProvider.overrideWithValue(prefs),
        audioBackendProvider.overrideWithValue(FakeBackend()),
        soundFileCacheProvider.overrideWithValue(FakeCache()),
        stringsTestOverride,
      ],
      child: const SleepSoundsApp(),
    ));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(seconds: 1));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 150));
    }
    await tester.tap(find.text('★ Favorites'));
    await tester.pump();
    expect(find.text('No favorite sounds yet'), findsOneWidget);
    expect(find.text('Long-press a sound to add it to Favorites.'),
        findsOneWidget);
  });

  testWidgets('search with no matches shows a no-results state',
      (tester) async {
    SharedPreferences.setMockInitialValues({'onboarded': true});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(ProviderScope(
      overrides: [
        prefsProvider.overrideWithValue(prefs),
        audioBackendProvider.overrideWithValue(FakeBackend()),
        soundFileCacheProvider.overrideWithValue(FakeCache()),
        stringsTestOverride,
      ],
      child: const SleepSoundsApp(),
    ));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(seconds: 1));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 150));
    }
    await tester.enterText(find.byType(SearchBar), 'zzzz');
    await tester.pump();
    expect(find.text('No sounds match your search'), findsOneWidget);
    expect(find.text('White Noise'), findsNothing);
  });

  testWidgets('a sound that fails to prepare shows an error snackbar',
      (tester) async {
    SharedPreferences.setMockInitialValues({'onboarded': true});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(ProviderScope(
      overrides: [
        prefsProvider.overrideWithValue(prefs),
        audioBackendProvider.overrideWithValue(_FailingBackend()),
        soundFileCacheProvider.overrideWithValue(FakeCache()),
        stringsTestOverride,
      ],
      child: const SleepSoundsApp(),
    ));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(seconds: 1));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 150));
    }
    await tester.tap(find.text('White Noise'));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 150));
    }
    expect(
        find.textContaining('This sound could not be prepared'),
        findsOneWidget);
    // The snackbar carries the underlying error while the release-build field
    // failure is being diagnosed (pre-launch).
    expect(find.textContaining('prepare failed'), findsOneWidget);
  });
}

class _FailingBackend extends FakeBackend {
  @override
  Future<void> play(String soundId, String filePath, double volume,
          String title) =>
      throw StateError('prepare failed');
}
