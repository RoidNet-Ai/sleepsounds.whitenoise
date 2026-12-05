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
