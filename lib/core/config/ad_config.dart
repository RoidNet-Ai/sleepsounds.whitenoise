import 'dart:io';

import 'package:flutter/foundation.dart';

/// AdMob configuration. Only the formats the app uses are listed: banner
/// (bottom of the main screens) and app open (cold start / return).
/// Release builds use the real ids; debug and profile builds use Google's
/// test ids so development never produces invalid traffic.
class AdConfig {
  // AdMob App IDs (also set in AndroidManifest.xml / Info.plist)
  static const String admobAppIdAndroid =
      'ca-app-pub-1953373847953177~7316928710';
  static const String admobAppIdIos = 'ca-app-pub-1953373847953177~9727469639';

  // Real ad unit IDs
  static const String bannerAndroid = 'ca-app-pub-1953373847953177/8687005650';
  static const String appOpenAndroid = 'ca-app-pub-1953373847953177/7970313649';
  static const String bannerIos = 'ca-app-pub-1953373847953177/4031068639';
  static const String appOpenIos = 'ca-app-pub-1953373847953177/3106220963';
  // Declared from his AdMob file (6 Dec 2026). These formats are not
  // served by this app today; the IDs are recorded so nothing is lost.
  static const String interstitialAndroid =
      'ca-app-pub-1953373847953177/6003847049';
  static const String interstitialIos =
      'ca-app-pub-1953373847953177/2121597307';
  static const String rewardedAndroid =
      'ca-app-pub-1953373847953177/2145648032';
  static const String rewardedIos = 'ca-app-pub-1953373847953177/8494279011';
  static const String nativeAndroid = 'ca-app-pub-1953373847953177/9832566363';
  static const String nativeIos = 'ca-app-pub-1953373847953177/9091823626';

  // Google test ad unit IDs (debug / profile)
  static const String _testBannerAndroid =
      'ca-app-pub-3940256099942544/6300978111';
  static const String _testAppOpenAndroid =
      'ca-app-pub-3940256099942544/9257395921';
  static const String _testBannerIos = 'ca-app-pub-3940256099942544/2934735716';
  static const String _testAppOpenIos =
      'ca-app-pub-3940256099942544/5575463023';

  // Target audience & content rating

  static String get bannerAdUnitId => kReleaseMode
      ? (Platform.isAndroid ? bannerAndroid : bannerIos)
      : (Platform.isAndroid ? _testBannerAndroid : _testBannerIos);
  static String get appOpenAdUnitId => kReleaseMode
      ? (Platform.isAndroid ? appOpenAndroid : appOpenIos)
      : (Platform.isAndroid ? _testAppOpenAndroid : _testAppOpenIos);
}
