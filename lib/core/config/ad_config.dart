import 'dart:io';

/// Unified ad configuration (hook points only; ads are disabled until the
/// owner wires his own AdMob/HMS ids - see AppConfig.adsEnabled).
class AdConfig {
  // AdMob App IDs
  static const String admobAppIdAndroid = '';
  static const String admobAppIdIos = '';

  // AdMob Android ad unit IDs
  static const String bannerAndroid = '';
  static const String interstitialAndroid = '';
  static const String rewardedAndroid = '';
  static const String appOpenAndroid = '';

  // AdMob iOS ad unit IDs
  static const String bannerIos = '';
  static const String interstitialIos = '';
  static const String rewardedIos = '';
  static const String appOpenIos = '';

  // Huawei HMS (Petal Ads) slots (only used for non-GMS devices)
  static const String bannerHuawei = '';
  static const String interstitialHuawei = '';
  static const String rewardedHuawei = '';
  static const String appOpenHuawei = '';

  // Target audience & content rating (COPPA/GDPR-K)
  static const bool tagForChildDirectedTreatment = false;
  static const String maxAdContentRating = 'G';

  static String get bannerAdUnitId =>
      Platform.isAndroid ? bannerAndroid : bannerIos;
  static String get interstitialAdUnitId =>
      Platform.isAndroid ? interstitialAndroid : interstitialIos;
  static String get rewardedAdUnitId =>
      Platform.isAndroid ? rewardedAndroid : rewardedIos;
  static String get appOpenAdUnitId =>
      Platform.isAndroid ? appOpenAndroid : appOpenIos;
}
