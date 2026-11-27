import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sleep_sounds/app.dart';
import 'package:sleep_sounds/core/audio/audio_engine.dart';
import 'package:sleep_sounds/core/store/app_store.dart';

import 'store_test.dart' show FakeBackend, FakeCache;

Future<void> _loadFonts() async {
  final data = await File('test/fonts/InterVariable.ttf').readAsBytes();
  final loader = FontLoader('Roboto')
    ..addFont(Future.value(ByteData.sublistView(data)));
  await loader.load();
  final icons =
      await File('test/fonts/MaterialIcons-Regular.otf').readAsBytes();
  final iconLoader = FontLoader('MaterialIcons')
    ..addFont(Future.value(ByteData.sublistView(icons)));
  await iconLoader.load();
  final almarai = await File('test/fonts/Almarai-Regular.ttf').readAsBytes();
  final almaraiLoader = FontLoader('Almarai')
    ..addFont(Future.value(ByteData.sublistView(almarai)));
  await almaraiLoader.load();
}

Map<String, Object> _seed({required bool onboarded, String language = 'en'}) {
  return {
    'onboarded': onboarded,
    'languageCode': language,
    'themeCode': 'dark',
    // Pre-seed an active (paused) mix so the mini-player shows.
    'lastMixVolumes': '{"rain":0.7,"ocean":0.4}',
  };
}

Future<void> _pumpApp(WidgetTester tester,
    {required bool onboarded, String language = 'en'}) async {
  tester.view.physicalSize = const Size(1080, 1920);
  tester.view.devicePixelRatio = 2.0;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues(
      _seed(onboarded: onboarded, language: language));
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(ProviderScope(
    overrides: [
      prefsProvider.overrideWithValue(prefs),
      audioBackendProvider.overrideWithValue(FakeBackend()),
      soundFileCacheProvider.overrideWithValue(FakeCache()),
    ],
    child: const SleepSoundsApp(),
  ));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 2600));
  await _settle(tester);
}

Future<void> _settle(WidgetTester tester) async {
  // Animations loop (equalizer bars); bounded pumps instead of pumpAndSettle.
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 120));
  }
}

void _go(WidgetTester tester, String path) {
  final ctx = tester.element(find.byType(RepaintBoundary).first);
  GoRouter.of(ctx).go(path);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(_loadFonts);

  testWidgets('store screenshots - english', tags: ['screenshots'],
      (tester) async {
    await _pumpApp(tester, onboarded: true);

    _go(tester, '/sounds');
    await _settle(tester);
    await expectLater(find.byType(RepaintBoundary).first,
        matchesGoldenFile('goldens/shot_sounds.png'));

    _go(tester, '/mixes');
    await _settle(tester);
    await expectLater(find.byType(RepaintBoundary).first,
        matchesGoldenFile('goldens/shot_mixes.png'));

    _go(tester, '/settings');
    await _settle(tester);
    await expectLater(find.byType(RepaintBoundary).first,
        matchesGoldenFile('goldens/shot_settings.png'));
  });

  testWidgets('store screenshots - onboarding', tags: ['screenshots'],
      (tester) async {
    await _pumpApp(tester, onboarded: false);
    _go(tester, '/onboarding');
    await _settle(tester);
    await expectLater(find.byType(RepaintBoundary).first,
        matchesGoldenFile('goldens/shot_onboarding.png'));
  });

  testWidgets('store screenshots - arabic', tags: ['screenshots'],
      (tester) async {
    await _pumpApp(tester, onboarded: true, language: 'ar');

    _go(tester, '/sounds');
    await _settle(tester);
    await expectLater(find.byType(RepaintBoundary).first,
        matchesGoldenFile('goldens/shot_sounds_ar.png'));

    _go(tester, '/mixes');
    await _settle(tester);
    await expectLater(find.byType(RepaintBoundary).first,
        matchesGoldenFile('goldens/shot_mixes_ar.png'));

    _go(tester, '/settings');
    await _settle(tester);
    await expectLater(find.byType(RepaintBoundary).first,
        matchesGoldenFile('goldens/shot_settings_ar.png'));
  });

  testWidgets('store screenshots - arabic onboarding',
      tags: ['screenshots'], (tester) async {
    await _pumpApp(tester, onboarded: false, language: 'ar');
    _go(tester, '/onboarding');
    await _settle(tester);
    await expectLater(find.byType(RepaintBoundary).first,
        matchesGoldenFile('goldens/shot_onboarding_ar.png'));
  });
}
