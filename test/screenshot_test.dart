import 'dart:io';
import 'dart:ui' show ImageByteFormat;
import 'package:flutter/rendering.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sleep_sounds/app.dart';
import 'package:sleep_sounds/core/audio/audio_engine.dart';
import 'package:sleep_sounds/core/l10n/strings.dart';
import 'package:sleep_sounds/core/store/app_store.dart';
import 'package:sleep_sounds/features/player/mixer_sheet.dart';
import 'package:sleep_sounds/features/night/night_clock_page.dart';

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
  for (final w in ['Bold', 'ExtraBold']) {
    final f = await File('assets/fonts/Almarai-$w.ttf').readAsBytes();
    almaraiLoader.addFont(Future.value(ByteData.sublistView(f)));
  }
  await almaraiLoader.load();
  final quicksand = FontLoader('Quicksand');
  for (final w in ['Light', 'Regular', 'Medium', 'SemiBold']) {
    final f = await File('assets/fonts/quicksand/Quicksand-$w.ttf').readAsBytes();
    quicksand.addFont(Future.value(ByteData.sublistView(f)));
  }
  await quicksand.load();
}

Map<String, Object> _seed(
    {required bool onboarded,
    String language = 'en',
    bool extras = false,
    Map<String, Object> more = const {}}) {
  return {
    ...more,
    if (extras) 'favoriteSounds': ['rain', 'ocean', 'heartbeat'],
    if (extras) 'favoriteMixes': ['curated_night_train'],
    if (extras) 'reminderMinutes': 1350,
    'onboarded': onboarded,
    'languageCode': language,
    'themeCode': 'dark',
    // Pre-seed an active (paused) mix so the mini-player shows.
    'lastMixVolumes': '{"rain":0.7,"ocean":0.4}',
  };
}

Future<void> _pumpApp(WidgetTester tester,
    {required bool onboarded,
    String language = 'en',
    bool extras = false,
    Map<String, Object> more = const {}}) async {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues(
      _seed(
          onboarded: onboarded,
          language: language,
          extras: extras,
          more: more));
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

Future<void> _shot(WidgetTester tester, String name, {Finder? from}) async {
  final ro = tester.renderObject<RenderRepaintBoundary>(
      from ?? find.byType(RepaintBoundary).first);
  await tester.runAsync(() async {
    final img = await ro.toImage(pixelRatio: 3.0);
    final bytes = await img.toByteData(format: ImageByteFormat.png);
    await File('test/goldens/$name').writeAsBytes(bytes!.buffer.asUint8List());
  });
}

void _go(WidgetTester tester, String path) {
  final ctx = tester.element(find.byType(RepaintBoundary).first);
  GoRouter.of(ctx).go(path);
}

/// The category chip row is a lazy horizontal list; Quicksand's wider labels
/// pushed some chips outside the initially built range. Scroll (either
/// direction, RTL-safe) until the chip is visible, then tap it.
Future<void> _tapCategoryChip(WidgetTester tester, String label) async {
  final row = find.ancestor(
      of: find.byType(FilterChip).first, matching: find.byType(Scrollable));
  for (final dx in const [-150.0, 150.0]) {
    try {
      await tester.dragUntilVisible(find.text(label), row, Offset(dx, 0),
          maxIteration: 8);
      break;
    } catch (_) {}
  }
  await tester.tap(find.text(label).first);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
            const MethodChannel('dev.fluttercommunity.plus/package_info'),
            (call) async => <String, dynamic>{
                  'appName': 'Sleep Sounds',
                  'packageName': 'com.roidnet.sleepsounds.whitenoise',
                  'version': '1.0.0',
                  'buildNumber': '1',
                });
    await _loadFonts();
  });

  testWidgets('store screenshots - english', tags: ['screenshots'],
      (tester) async {
    await _pumpApp(tester, onboarded: true);

    _go(tester, '/sounds');
    await _settle(tester);
    await _shot(tester, 'shot_sounds.png');
    await tester.drag(find.byType(GridView).first, const Offset(0, -420));
    await _settle(tester);
    await _shot(tester, 'shot_nature.png');
    await tester.drag(find.byType(GridView).first, const Offset(0, 900));
    await _settle(tester);
    {
      final ctx = tester.element(find.byType(Scaffold).first);
      showMixerSheet(ctx);
      await tester.pump(const Duration(milliseconds: 50));
      await _settle(tester);
      await _shot(tester, 'shot_mixer.png', from: find.ancestor(of: find.byType(MixerSheet), matching: find.byType(RepaintBoundary)).last);
      Navigator.of(ctx, rootNavigator: true).pop();
      await _settle(tester);
    }

    _go(tester, '/mixes');
    await _settle(tester);
    await _shot(tester, 'shot_mixes.png');

    _go(tester, '/settings');
    await _settle(tester);
    await _shot(tester, 'shot_settings.png');
  });

  testWidgets('store screenshots - onboarding', tags: ['screenshots'],
      (tester) async {
    await _pumpApp(tester, onboarded: false);
    _go(tester, '/onboarding');
    await _settle(tester);
    await _shot(tester, 'shot_onboarding.png');
  });

  testWidgets('empty states', tags: ['screenshots'], (tester) async {
    await _pumpApp(tester, onboarded: true);
    _go(tester, '/sounds');
    await _settle(tester);
    // Favorites filter with nothing saved.
    await tester.tap(find.text('★ Favorites'));
    await _settle(tester);
    await _shot(tester, 'empty_favorites.png');
    // Search with no matches.
    await tester.tap(find.text('All'));
    await _settle(tester);
    await tester.enterText(find.byType(SearchBar), 'zzzz');
    await _settle(tester);
    await _shot(tester, 'empty_search.png');
  });

  testWidgets('empty states - arabic', tags: ['screenshots'],
      (tester) async {
    await _pumpApp(tester, onboarded: true, language: 'ar');
    _go(tester, '/sounds');
    await _settle(tester);
    await tester.tap(find.text('★ المفضلة'));
    await _settle(tester);
    await _shot(tester, 'empty_favorites_ar.png');
  });

  testWidgets('store screenshots - arabic', tags: ['screenshots'],
      (tester) async {
    await _pumpApp(tester, onboarded: true, language: 'ar');

    _go(tester, '/sounds');
    await _settle(tester);
    await _shot(tester, 'shot_sounds_ar.png');
    await tester.drag(find.byType(GridView).first, const Offset(0, -420));
    await _settle(tester);
    await _shot(tester, 'shot_nature_ar.png');
    await tester.drag(find.byType(GridView).first, const Offset(0, 900));
    await _settle(tester);
    {
      final ctx = tester.element(find.byType(Scaffold).first);
      showMixerSheet(ctx);
      await tester.pump(const Duration(milliseconds: 50));
      await _settle(tester);
      await _shot(tester, 'shot_mixer_ar.png', from: find.ancestor(of: find.byType(MixerSheet), matching: find.byType(RepaintBoundary)).last);
      Navigator.of(ctx, rootNavigator: true).pop();
      await _settle(tester);
    }

    _go(tester, '/mixes');
    await _settle(tester);
    await _shot(tester, 'shot_mixes_ar.png');

    _go(tester, '/settings');
    await _settle(tester);
    await _shot(tester, 'shot_settings_ar.png');
  });

  testWidgets('store screenshots - arabic onboarding',
      tags: ['screenshots'], (tester) async {
    await _pumpApp(tester, onboarded: false, language: 'ar');
    _go(tester, '/onboarding');
    await _settle(tester);
    await _shot(tester, 'shot_onboarding_ar.png');
  });

  for (final lang in ['en', 'ar']) {
    final suf = lang == 'ar' ? '_ar' : '';
    testWidgets('feature screens - $lang', tags: ['screenshots'],
        (tester) async {
      await _pumpApp(tester, onboarded: true, language: lang, extras: true);
      _go(tester, '/sounds');
      await _settle(tester);
      await tester.tap(find.text(lang == 'ar' ? '★ المفضلة' : '★ Favorites'));
      await _settle(tester);
      await _shot(tester, 'feat_favorites$suf.png');
      await _tapCategoryChip(tester, lang == 'ar' ? 'ماء' : 'Water');
      await _settle(tester);
      await _shot(tester, 'feat_water$suf.png');
      await _tapCategoryChip(tester, lang == 'ar' ? 'الكل' : 'All');
      await _settle(tester);
      await tester.tap(find.byIcon(Icons.nightlight_outlined));
      await tester.pump(const Duration(milliseconds: 600));
      await _settle(tester);
      await _shot(tester, 'feat_night$suf.png',
          from: find.ancestor(
                  of: find.byType(NightClockPage),
                  matching: find.byType(RepaintBoundary))
              .last);
      await tester.tap(find.byType(NightClockPage));
      await tester.pump(const Duration(milliseconds: 600));
      await _settle(tester);
      _go(tester, '/mixes');
      await _settle(tester);
      await _shot(tester, 'feat_mixes$suf.png');
      _go(tester, '/settings');
      await _settle(tester);
      await tester.drag(find.byType(ListView).first, const Offset(0, -260));
      await _settle(tester);
      await _shot(tester, 'feat_settings$suf.png');
    });
  }

  for (final lang in ['tr', 'de', 'es', 'fr']) {
    testWidgets('store screenshots - $lang', tags: ['screenshots'],
        (tester) async {
      final st = stringsFor(lang);
      await _pumpApp(tester, onboarded: true, language: lang, extras: true);
      _go(tester, '/sounds');
      await _settle(tester);
      await _shot(tester, 'shot_sounds_$lang.png');
      await tester.drag(find.byType(GridView).first, const Offset(0, -420));
      await _settle(tester);
      await _shot(tester, 'shot_nature_$lang.png');
      await tester.drag(find.byType(GridView).first, const Offset(0, 900));
      await _settle(tester);
      {
        final ctx = tester.element(find.byType(Scaffold).first);
        showMixerSheet(ctx);
        await tester.pump(const Duration(milliseconds: 50));
        await _settle(tester);
        await _shot(tester, 'shot_mixer_$lang.png',
            from: find
                .ancestor(
                    of: find.byType(MixerSheet),
                    matching: find.byType(RepaintBoundary))
                .last);
        Navigator.of(ctx, rootNavigator: true).pop();
        await _settle(tester);
      }
      await tester.tap(find.text('★ ${st.catFavorites}'));
      await _settle(tester);
      await _shot(tester, 'feat_favorites_$lang.png');
      await _tapCategoryChip(tester, st.catWater);
      await _settle(tester);
      await _shot(tester, 'feat_water_$lang.png');
      await _tapCategoryChip(tester, st.catAll);
      await _settle(tester);
      await tester.tap(find.byIcon(Icons.nightlight_outlined));
      await tester.pump(const Duration(milliseconds: 600));
      await _settle(tester);
      await _shot(tester, 'feat_night_$lang.png',
          from: find
              .ancestor(
                  of: find.byType(NightClockPage),
                  matching: find.byType(RepaintBoundary))
              .last);
      await tester.tap(find.byType(NightClockPage));
      await tester.pump(const Duration(milliseconds: 600));
      await _settle(tester);
      _go(tester, '/mixes');
      await _settle(tester);
      await _shot(tester, 'feat_mixes_$lang.png');
      await _shot(tester, 'shot_mixes_$lang.png');
      _go(tester, '/settings');
      await _settle(tester);
      await _shot(tester, 'shot_settings_$lang.png');
      await tester.drag(find.byType(ListView).first, const Offset(0, -260));
      await _settle(tester);
      await _shot(tester, 'feat_settings_$lang.png');
    });
  }

  for (final lang in ['en', 'ar', 'de', 'tr', 'es', 'fr']) {
    testWidgets('stats card with data - $lang', tags: ['screenshots'],
        (tester) async {
      final now = DateTime.now();
      final d = now.hour < 12 ? now.subtract(const Duration(days: 1)) : now;
      String k(int back) {
        final x = d.subtract(Duration(days: back));
        return '${x.year}-${x.month.toString().padLeft(2, '0')}-${x.day.toString().padLeft(2, '0')}';
      }
      final log = '{"${k(0)}":21600,"${k(1)}":27000,"${k(2)}":0,"${k(3)}":18000,"${k(4)}":25200,"${k(5)}":9000}';
      await _pumpApp(tester,
          onboarded: true, language: lang, more: {'listenLog': log});
      _go(tester, '/settings');
      await _settle(tester);
      await _shot(tester, 'stats_$lang.png');
    });
  }
}
