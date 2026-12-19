import 'dart:io';

import 'package:flutter/foundation.dart';

/// AdMob configuration: all five formats are served (banner, interstitial,
/// app open, native, rewarded). Release builds use the real ids; debug,
/// profile and the emulator proof build (--dart-define=AD_TEST_MODE=true)
/// use Google's test ids so proof runs never create invalid traffic. The
/// shipped APK is built without that define and serves the real units.
class AdConfig {
  // AdMob App IDs (also set in AndroidManifest.xml / Info.plist)
  static const String admobAppIdAndroid =
      'ca-app-pub-1953373847953177~7316928710';
  static const String admobAppIdIos = 'ca-app-pub-1953373847953177~9727469639';

  // Real ad unit IDs (owner's AdMob file, 6 Dec 2026)
  static const String bannerAndroid = 'ca-app-pub-1953373847953177/8687005650';
  static const String appOpenAndroid = 'ca-app-pub-1953373847953177/7970313649';
  static const String bannerIos = 'ca-app-pub-1953373847953177/4031068639';
  static const String appOpenIos = 'ca-app-pub-1953373847953177/3106220963';
  static const String interstitialAndroid =
      'ca-app-pub-1953373847953177/6003847049';
  static const String interstitialIos =
      'ca-app-pub-1953373847953177/2121597307';
  static const String rewardedAndroid =
      'ca-app-pub-1953373847953177/2145648032';
  static const String rewardedIos = 'ca-app-pub-1953373847953177/8494279011';
  static const String nativeAndroid = 'ca-app-pub-1953373847953177/9832566363';
  static const String nativeIos = 'ca-app-pub-1953373847953177/9091823626';

  /// Emulator proof builds pass AD_TEST_MODE=true (and AD_PROOF=true to
  /// shorten full-screen caps). Never set for a shipped build.
  static const bool testMode = bool.fromEnvironment('AD_TEST_MODE');
  static const bool proofMode = bool.fromEnvironment('AD_PROOF');

  static bool get _useTest => !kReleaseMode || testMode;

  // Google test ad unit IDs (debug / profile / proof)
  static const String _t = 'ca-app-pub-3940256099942544';
  static const String _testAppOpenAndroid = '$_t/9257395921';
  static const String _testInterstitialAndroid = '$_t/1033173712';
  static const String _testRewardedAndroid = '$_t/5224354917';
  static const String _testNativeAndroid = '$_t/2247696110';
  static const String _testAppOpenIos = '$_t/5575463023';
  static const String _testInterstitialIos = '$_t/4411468910';
  static const String _testRewardedIos = '$_t/1712485313';
  static const String _testNativeIos = '$_t/3986624511';

  static String _pick(
    String android,
    String ios,
    String tAndroid,
    String tIos,
  ) {
    if (_useTest) return Platform.isAndroid ? tAndroid : tIos;
    return Platform.isAndroid ? android : ios;
  }

  /// App-open ads are OFF in this app.
  ///
  /// A sleep-sounds app is used in a bedroom, often by a child, and an app-open
  /// ad is a full-screen ad the moment the app comes back to the foreground: it
  /// interrupts the thing the app exists to do. Play's Families ad format rules
  /// prohibit disruptive advertising that interferes with normal use, and this is
  /// the placement that does. The unit id stays so the placement can be turned
  /// back on deliberately, but nothing shows it.
  static const bool appOpenEnabled = false;

  static String get bannerAdUnitId => _pick(bannerAndroid, bannerIos, '', '');
  static String get appOpenAdUnitId =>
      _pick(appOpenAndroid, appOpenIos, _testAppOpenAndroid, _testAppOpenIos);
  static String get interstitialAdUnitId => _pick(
    interstitialAndroid,
    interstitialIos,
    _testInterstitialAndroid,
    _testInterstitialIos,
  );
  static String get rewardedAdUnitId => _pick(
    rewardedAndroid,
    rewardedIos,
    _testRewardedAndroid,
    _testRewardedIos,
  );
  static String get nativeAdUnitId =>
      _pick(nativeAndroid, nativeIos, _testNativeAndroid, _testNativeIos);

  /// True only when a real unit id is configured for this build.
  /// No test id is ever used as a fallback: without a real unit the app
  /// shows no ads at all.
  static bool get isConfigured =>
      bannerAndroid.isNotEmpty || bannerIos.isNotEmpty;
}
