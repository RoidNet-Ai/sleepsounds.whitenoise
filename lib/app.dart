import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'core/ads/banner_ad_widget.dart';
import 'core/l10n/strings.dart';
import 'core/store/app_store.dart';
import 'core/theme/app_theme.dart';
import 'features/mixes/mixes_page.dart';
import 'features/sleep/sleep_page.dart';
import 'features/onboarding/onboarding_page.dart';
import 'features/paywall/paywall_page.dart';
import 'core/pro/pro_store.dart';
import 'features/settings/settings_page.dart';
import 'features/sounds/sounds_page.dart';
import 'features/splash/splash_page.dart';
import 'features/player/now_playing_bar.dart';
import 'package:clock/clock.dart';

/// Resolves the effective locale from the user's language preference.
Locale effectiveLocale(AppState app) {
  const supported = ['en', 'ar', 'tr', 'de', 'es', 'fr'];
  if (supported.contains(app.languageCode)) return Locale(app.languageCode);
  final device = ui.PlatformDispatcher.instance.locale.languageCode;
  return Locale(supported.contains(device) ? device : 'en');
}

class SleepSoundsApp extends ConsumerStatefulWidget {
  const SleepSoundsApp({super.key});

  @override
  ConsumerState<SleepSoundsApp> createState() => _SleepSoundsAppState();
}

class _SleepSoundsAppState extends ConsumerState<SleepSoundsApp> {
  // One router for the app's lifetime so state changes never reset navigation.
  late final GoRouter router = _buildRouter();

  @override
  Widget build(BuildContext context) {
    final app = ref.watch(appProvider);
    final locale = effectiveLocale(app);
    final mode = switch (app.themeCode) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
    return ProviderScope(
      overrides: [
        stringsProvider.overrideWithValue(stringsFor(locale.languageCode)),
      ],
      child: MaterialApp.router(
        routerConfig: router,
        title: stringsFor(locale.languageCode).appName,
        debugShowCheckedModeBanner: false,
        locale: locale,
        supportedLocales: const [
          Locale('en'),
          Locale('ar'),
          Locale('tr'),
          Locale('de'),
          Locale('es'),
          Locale('fr'),
        ],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        theme: AppTheme.build(Brightness.light),
        darkTheme: AppTheme.build(Brightness.dark),
        themeMode: mode,
      ),
    );
  }

  GoRouter _buildRouter() {
    return GoRouter(
      initialLocation: '/splash',
      routes: [
        GoRoute(
          path: '/paywall',
          builder: (_, state) => PaywallPage(
            args: state.extra is PaywallArgs
                ? state.extra as PaywallArgs
                : const PaywallArgs(),
          ),
        ),
        GoRoute(path: '/splash', builder: (_, _) => const SplashPage()),
        GoRoute(path: '/onboarding', builder: (_, _) => const OnboardingPage()),
        StatefulShellRoute.indexedStack(
          builder: (context, state, shell) => _Shell(shell: shell),
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(path: '/sounds', builder: (_, _) => const SoundsPage()),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(path: '/mixes', builder: (_, _) => const MixesPage()),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/sleep-times',
                  builder: (_, _) => const SleepPage(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/settings',
                  builder: (_, _) => const SettingsPage(),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

class _Shell extends ConsumerStatefulWidget {
  const _Shell({required this.shell});
  final StatefulNavigationShell shell;

  @override
  ConsumerState<_Shell> createState() => _ShellState();
}

class _ShellState extends ConsumerState<_Shell> {
  DateTime? _lastBack;

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final shell = widget.shell;
    ref.listen<ProState>(proProvider, (prev, next) {
      if (next.sessionPaywallPending &&
          !(prev?.sessionPaywallPending ?? false)) {
        ref.read(proProvider.notifier).sessionPaywallConsumed();
        showPaywall(context, reason: PaywallReason.session);
      }
    });
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        if (shell.currentIndex != 0) {
          shell.goBranch(0);
          return;
        }
        final now = clock.now();
        if (_lastBack == null ||
            now.difference(_lastBack!) > const Duration(seconds: 2)) {
          _lastBack = now;
          ScaffoldMessenger.of(context)
            ..clearSnackBars()
            ..showSnackBar(
              SnackBar(
                content: Text(s.pressBackAgainToExit),
                duration: const Duration(seconds: 2),
              ),
            );
        } else {
          SystemNavigator.pop();
        }
      },
      child: RepaintBoundary(
        child: Scaffold(
          body: Column(
            children: [
              Expanded(child: shell),
              const NowPlayingBar(),
              const Center(child: BannerAdWidget()),
            ],
          ),
          bottomNavigationBar: NavigationBar(
            height: 64,
            selectedIndex: shell.currentIndex,
            onDestinationSelected: (i) =>
                shell.goBranch(i, initialLocation: i == shell.currentIndex),
            destinations: [
              NavigationDestination(
                icon: const Icon(Icons.graphic_eq),
                selectedIcon: const Icon(Icons.graphic_eq),
                label: s.navSounds,
              ),
              NavigationDestination(
                icon: const Icon(Icons.library_music_outlined),
                selectedIcon: const Icon(Icons.library_music),
                label: s.navMixes,
              ),
              NavigationDestination(
                icon: const Icon(Icons.bedtime_outlined),
                label: sleepLabel(context),
              ),
              NavigationDestination(
                icon: const Icon(Icons.settings_outlined),
                selectedIcon: const Icon(Icons.settings),
                label: s.navSettings,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
