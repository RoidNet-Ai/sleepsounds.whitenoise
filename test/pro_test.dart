import 'dart:io';
import 'dart:ui' show ImageByteFormat;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sleep_sounds/app.dart';
import 'package:sleep_sounds/core/audio/audio_engine.dart';
import 'package:sleep_sounds/core/config/iap_config.dart';
import 'package:sleep_sounds/core/l10n/strings.dart';
import 'package:sleep_sounds/core/pro/pro_store.dart';
import 'package:sleep_sounds/core/store/app_store.dart';

import 'store_test.dart' show FakeBackend, FakeCache;

class FakePro extends ProBackend {
  FakePro({this.configuredFlag = true, this.withWelcome = true});
  final bool configuredFlag;
  final bool withWelcome;
  bool pro = false;
  void Function(bool)? cb;

  @override
  bool get configured => configuredFlag;
  @override
  Future<void> init(void Function(bool) onChanged) async => cb = onChanged;
  @override
  Future<ProCatalog> offers() async => ProCatalog([
        const ProOffer(
            id: 'w', kind: ProKind.weekly, priceString: r'$2.99', price: 2.99, currencyCode: 'USD'),
        const ProOffer(
            id: 'm', kind: ProKind.monthly, priceString: r'$7.99', price: 7.99, currencyCode: 'USD'),
        const ProOffer(
            id: 'y', kind: ProKind.yearly, priceString: r'$29.99', price: 29.99, currencyCode: 'USD', trialDays: 7),
        const ProOffer(
            id: 'l', kind: ProKind.lifetime, priceString: r'$59.99', price: 59.99, currencyCode: 'USD'),
      ], withWelcome
          ? [
              const ProOffer(
                  id: 'wy', kind: ProKind.yearly, priceString: r'$17.99', price: 17.99, currencyCode: 'USD')
            ]
          : []);
  @override
  Future<bool?> purchase(ProOffer offer) async {
    pro = true;
    return true;
  }

  @override
  Future<bool> restore() async => pro;
}

Future<void> _fonts() async {
  Future<void> f(String fam, String path) async {
    final d = await File(path).readAsBytes();
    final l = FontLoader(fam)..addFont(Future.value(ByteData.sublistView(d)));
    await l.load();
  }

  await f('Roboto', 'test/fonts/InterVariable.ttf');
  await f('MaterialIcons', 'test/fonts/MaterialIcons-Regular.otf');
  await f('Almarai', 'test/fonts/Almarai-Regular.ttf');
}

Future<ProviderContainer> _pump(WidgetTester tester, FakePro fake,
    {String lang = 'en', bool onboarded = true}) async {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues(
      {'onboarded': onboarded, 'languageCode': lang, 'themeCode': 'dark'});
  final prefs = await SharedPreferences.getInstance();
  final c = ProviderContainer(overrides: [
    prefsProvider.overrideWithValue(prefs),
    audioBackendProvider.overrideWithValue(FakeBackend()),
    soundFileCacheProvider.overrideWithValue(FakeCache()),
    proBackendProvider.overrideWithValue(fake),
  ]);
  addTearDown(c.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(
      container: c, child: const SleepSoundsApp()));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 2600));
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 120));
  }
  return c;
}

Future<void> _shot(WidgetTester tester, String name) async {
  final ro = tester.renderObject<RenderRepaintBoundary>(
      find.byType(RepaintBoundary).first);
  await tester.runAsync(() async {
    final img = await ro.toImage(pixelRatio: 3.0);
    final bytes = await img.toByteData(format: ImageByteFormat.png);
    await File('test/captures/$name').writeAsBytes(bytes!.buffer.asUint8List());
  });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(_fonts);

  test('without a key gating fails closed, free sounds stay open', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final c = ProviderContainer(overrides: [
      prefsProvider.overrideWithValue(prefs),
      proBackendProvider.overrideWithValue(FakePro(configuredFlag: false)),
    ]);
    addTearDown(c.dispose);
    final st = c.read(proProvider);
    expect(st.enabled, isFalse);
    expect(st.gated, isTrue);
    expect(st.soundUnlocked('rain'), isTrue);
    expect(st.soundUnlocked('heavy_storm'), isFalse);
  });

  testWidgets('gating, restore, session and welcome flags', (tester) async {
    final fake = FakePro();
    final c = await _pump(tester, fake);
    var st = c.read(proProvider);
    expect(st.gated, isTrue);
    expect(st.soundUnlocked('rain'), isTrue);
    expect(st.soundUnlocked('heavy_storm'), isFalse);
    await c.read(proProvider.notifier).loadOffers();
    expect(c.read(proProvider).offers.length, 4);
    expect(c.read(proProvider.notifier).welcomeAvailable, isTrue);
    c.read(proProvider.notifier).markWelcomeShown();
    expect(c.read(proProvider.notifier).welcomeAvailable, isFalse);
    // First sleep session opens the paywall once (shell listens and consumes).
    c.read(proProvider.notifier).sessionEnded();
    await tester.pump();
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 120));
    }
    expect(find.byIcon(Icons.close), findsOneWidget);
    expect(c.read(proProvider).sessionPaywallPending, isFalse);
    c.read(proProvider.notifier).sessionEnded();
    expect(c.read(proProvider).sessionPaywallPending, isFalse);
    // Buying unlocks everything.
    final y = c.read(proProvider).offers.firstWhere((o) => o.kind == ProKind.yearly);
    expect(await c.read(proProvider.notifier).buy(y), isTrue);
    st = c.read(proProvider);
    expect(st.isPro, isTrue);
    expect(st.gated, isFalse);
    expect(st.soundUnlocked('thunderstorm'), isTrue);
    expect(IAPConfig.freeSoundIds.contains('rain'), isTrue);
    expect(IAPConfig.freeSoundIds.length, 51);
  });

  for (final lang in ['en', 'ar']) {
    testWidgets('paywall renders ($lang)', tags: ['screenshots'], (tester) async {
      final c = await _pump(tester, FakePro(), lang: lang);
      final ctx = tester.element(find.byType(RepaintBoundary).first);
      GoRouter.of(ctx).go('/paywall');
      await tester.pump();
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 120));
      }
      expect(c.read(proProvider).offers.length, 4);
      expect(find.byIcon(Icons.close), findsOneWidget);
      await _shot(tester, lang == 'ar' ? 'paywall_ar.png' : 'paywall.png');
      // Closing the first paywall opens the one-time welcome offer.
      await tester.tap(find.byIcon(Icons.close));
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 120));
      }
      await _shot(tester, lang == 'ar' ? 'paywall_welcome_ar.png' : 'paywall_welcome.png');
      expect(c.read(proProvider.notifier).welcomeAvailable, isFalse);
    });

    testWidgets('onboarding goal page ($lang)', tags: ['screenshots'],
        (tester) async {
      await _pump(tester, FakePro(), lang: lang, onboarded: false);
      final ctx = tester.element(find.byType(RepaintBoundary).first);
      GoRouter.of(ctx).go('/onboarding');
      await tester.pump();
      for (var i = 0; i < 4; i++) {
        await tester.tap(find.byType(FilledButton));
        for (var j = 0; j < 4; j++) {
          await tester.pump(const Duration(milliseconds: 120));
        }
      }
      await tester.tap(find.byIcon(Icons.bedtime_outlined));
      await tester.pump(const Duration(milliseconds: 200));
      await _shot(tester, lang == 'ar' ? 'onb_goal_ar.png' : 'onb_goal.png');
    });
  }

  for (final lang in ['tr', 'de', 'es', 'fr']) {
    testWidgets('localized screens render without overflow ($lang)',
        tags: ['screenshots'], (tester) async {
      await _pump(tester, FakePro(), lang: lang);
      final ctx = tester.element(find.byType(RepaintBoundary).first);
      for (final path in ['/sounds', '/mixes', '/paywall']) {
        GoRouter.of(ctx).go(path);
        await tester.pump();
        for (var i = 0; i < 6; i++) {
          await tester.pump(const Duration(milliseconds: 120));
        }
        expect(tester.takeException(), isNull, reason: '$lang $path');
        await _shot(tester, 'loc_${lang}_${path.substring(1)}.png');
      }
    });
  }

  test('every language overrides the English strings', () {
    final en = stringsFor('en');
    for (final l in ['ar', 'tr', 'de', 'es', 'fr']) {
      final s = stringsFor(l);
      expect(s.proName, isNot(en.proName), reason: l);
      expect(s.welcomeTitle, isNot(en.welcomeTitle), reason: l);
      expect(s.soundRain, isNot(en.soundRain), reason: l);
      expect(s.goalTitle, isNot(en.goalTitle), reason: l);
      expect(s.curatedMixName('curated_focus'),
          isNot(en.curatedMixName('curated_focus')), reason: l);
    }
  });

  test('rewarded unlock opens everything and persists', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final c = ProviderContainer(overrides: [
      prefsProvider.overrideWithValue(prefs),
      proBackendProvider.overrideWithValue(FakePro()),
    ]);
    addTearDown(c.dispose);
    expect(c.read(proProvider).gated, isTrue);
    c.read(proProvider.notifier).grantRewardedUnlock();
    final st = c.read(proProvider);
    expect(st.rewardedActive, isTrue);
    expect(st.gated, isFalse);
    expect(st.soundUnlocked('heavy_storm'), isTrue);
    expect(prefs.getInt(IAPConfig.rewardedUntilKey), isNotNull);
  });

  testWidgets('closing first paywall shows discount, closing that goes home',
      (tester) async {
    final c = await _pump(tester, FakePro());
    await c.read(proProvider.notifier).loadOffers();
    final ctx = tester.element(find.byType(RepaintBoundary).first);
    GoRouter.of(ctx).push('/paywall');
    await tester.pump();
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 120));
    }
    expect(find.textContaining('29.99'), findsWidgets);
    await tester.tap(find.byIcon(Icons.close));
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 120));
    }
    // Discount (welcome) offer with its real lower price.
    expect(find.text('A welcome offer, once'), findsOneWidget);
    expect(find.textContaining('17.99'), findsWidgets);
    await tester.tap(find.byIcon(Icons.close));
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 120));
    }
    expect(find.text('A welcome offer, once'), findsNothing);
  });
}
