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

import 'package:clock/clock.dart';

/// The instant every frame is drawn at: the day the set was shot. These screens
/// print dates and countdowns, so a capture taken on the wall clock asserts that
/// day - a countdown moves a day per day and the frame goes red with no commit
/// to blame. The harness pins the clock here; lib/ reads it through clock.now().
final DateTime kShotAt = DateTime.utc(2026, 12, 21, 9, 30);

/// A capture test with the clock frozen at [kShotAt] for the whole body, so
/// every date on every frame comes from the pin and not from the runner.
void shotTest(String description, Future<void> Function(WidgetTester tester) body,
    {dynamic skip, Timeout? timeout, List<String>? tags}) {
  testWidgets(description,
      (tester) => withClock(Clock.fixed(kShotAt), () => body(tester)),
      skip: skip, timeout: timeout, tags: tags);
}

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
    // The store set shows the app as a paying user has it. Without this the
    // sounds grid leads with the rewarded unlock card, which asks for a video
    // before you see the thing the frame is selling.
    'is_pro': true,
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
  _produced.add(name);
  final ro = tester.renderObject<RenderRepaintBoundary>(
      from ?? find.byType(RepaintBoundary).first);
  await tester.runAsync(() async {
    final img = await ro.toImage(pixelRatio: 3.0);
    final bytes = await img.toByteData(format: ImageByteFormat.png);
    final file = File('test/goldens/$name');
    final rendered = bytes!.buffer.asUint8List();
    // A plain test run must never re-baseline a tracked frame: it silently
    // refreshed the committed set, so a frame that no longer described the app
    // read as current. Written only when SHOT_WRITE=1 is set.
    if (Platform.environment['SHOT_WRITE'] == '1') {
      file.parent.createSync(recursive: true);
      await file.writeAsBytes(rendered);
    } else if (!file.existsSync()) {
      fail('${file.path} is missing. Create the set deliberately with: '
          'SHOT_WRITE=1 flutter test test/screenshot_test.dart');
    } else if (!_sameBytes(await file.readAsBytes(), rendered)) {
      fail('${file.path} no longer matches the app. If the frame should change, '
          're-shoot it deliberately with: SHOT_WRITE=1 flutter test test/screenshot_test.dart');
    }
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
  // dragUntilVisible leaves a chip straddling the edge of the row, so its
  // centre is outside the viewport and `tap` lands nowhere: the run warned
  // "center is off the left edge" and stayed green, and every frame after it
  // showed the previous category. Reveal it fully, tap it, then check the tap
  // actually selected something.
  final chip = find.ancestor(
      of: find.text(label).first, matching: find.byType(FilterChip));
  await tester.ensureVisible(chip);
  await tester.pump();
  await tester.tap(chip);
  await tester.pump();
  if (tester.widget<FilterChip>(chip).selected != true) {
    fail('tapping "$label" left it unselected, so the frames after it show the '
        'wrong category. The chip row is lazy: reveal the chip before tapping.');
  }
}

/// The scrollable the sounds grid actually lives in. It used to be a GridView;
/// the page renders a CustomScrollView with a SliverGrid now, so a drag aimed at
/// `find.byType(GridView)` found nothing and threw `Bad state: No element` in
/// every store-screenshot test. Every frame after that drag was then shot by
/// nothing, and the set still looked maintained because nothing counted it.
Finder _soundList() => find.byType(CustomScrollView).first;

/// The frames the set is meant to contain, so a run that walks fewer of them
/// cannot pass. Keyed off the same per-language list the tests shoot.
Set<String> _plan() {
  const langs = ['en', 'ar', 'de', 'tr', 'es', 'fr'];
  const perLang = [
    'shot_sounds',
    'shot_nature',
    'shot_mixer',
    'shot_mixes',
    'shot_settings',
    'feat_favorites',
    'feat_water',
    'feat_night',
    'feat_mixes',
    'feat_settings',
  ];
  return {
    for (final l in langs)
      for (final n in perLang) l == 'en' ? '$n.png' : '${n}_$l.png',
    for (final l in langs) 'stats_$l.png',
    'shot_onboarding.png',
    'shot_onboarding_ar.png',
    'empty_favorites.png',
    'empty_favorites_ar.png',
    'empty_search.png',
  };
}

/// Every frame this run actually produced.
final Set<String> _produced = <String>{};

/// Byte-for-byte comparison, so a run that changes nothing writes nothing.
bool _sameBytes(List<int> a, List<int> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDownAll(() {
    final plan = _plan();
    final byLang = <String, int>{};
    for (final n in _produced) {
      final m = RegExp(r'_([a-z]{2})\.png$').firstMatch(n);
      final l = m?.group(1) ?? 'en';
      byLang[l] = (byLang[l] ?? 0) + 1;
    }
    final langs = (byLang.keys.toList()..sort())
        .map((l) => '$l=${byLang[l]}')
        .join(' ');
    // Printed whether or not the run is green: a frame count is the only thing
    // that says the capture walked the whole plan.
    print('store frames: ${_produced.length}/${plan.length} ($langs)');
    final missing = plan.difference(_produced).toList()..sort();
    if (missing.isNotEmpty) {
      fail('the capture produced ${_produced.length} of ${plan.length} '
          'frames; never shot: $missing');
    }
  });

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

  shotTest('store screenshots - english', tags: ['screenshots'],
      (tester) async {
    await _pumpApp(tester, onboarded: true);

    _go(tester, '/sounds');
    await _settle(tester);
    await _shot(tester, 'shot_sounds.png');
    await tester.drag(_soundList(), const Offset(0, -420));
    await _settle(tester);
    await _shot(tester, 'shot_nature.png');
    await tester.drag(_soundList(), const Offset(0, 900));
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

  shotTest('store screenshots - onboarding', tags: ['screenshots'],
      (tester) async {
    await _pumpApp(tester, onboarded: false);
    _go(tester, '/onboarding');
    await _settle(tester);
    await _shot(tester, 'shot_onboarding.png');
  });

  shotTest('empty states', tags: ['screenshots'], (tester) async {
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

  shotTest('empty states - arabic', tags: ['screenshots'],
      (tester) async {
    await _pumpApp(tester, onboarded: true, language: 'ar');
    _go(tester, '/sounds');
    await _settle(tester);
    await tester.tap(find.text('★ المفضلة'));
    await _settle(tester);
    await _shot(tester, 'empty_favorites_ar.png');
  });

  shotTest('store screenshots - arabic', tags: ['screenshots'],
      (tester) async {
    await _pumpApp(tester, onboarded: true, language: 'ar');

    _go(tester, '/sounds');
    await _settle(tester);
    await _shot(tester, 'shot_sounds_ar.png');
    await tester.drag(_soundList(), const Offset(0, -420));
    await _settle(tester);
    await _shot(tester, 'shot_nature_ar.png');
    await tester.drag(_soundList(), const Offset(0, 900));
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

  shotTest('store screenshots - arabic onboarding',
      tags: ['screenshots'], (tester) async {
    await _pumpApp(tester, onboarded: false, language: 'ar');
    _go(tester, '/onboarding');
    await _settle(tester);
    await _shot(tester, 'shot_onboarding_ar.png');
  });

  for (final lang in ['en', 'ar']) {
    final suf = lang == 'ar' ? '_ar' : '';
    shotTest('feature screens - $lang', tags: ['screenshots'],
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
    shotTest('store screenshots - $lang', tags: ['screenshots'],
        (tester) async {
      final st = stringsFor(lang);
      await _pumpApp(tester, onboarded: true, language: lang, extras: true);
      _go(tester, '/sounds');
      await _settle(tester);
      await _shot(tester, 'shot_sounds_$lang.png');
      await tester.drag(_soundList(), const Offset(0, -420));
      await _settle(tester);
      await _shot(tester, 'shot_nature_$lang.png');
      await tester.drag(_soundList(), const Offset(0, 900));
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
    shotTest('stats card with data - $lang', tags: ['screenshots'],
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
