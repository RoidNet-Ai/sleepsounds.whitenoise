/// In-app purchase configuration (RevenueCat). Nothing is created in the
/// stores or RevenueCat from this file; it only names what the app expects.
///
/// Gating fails closed: the free sounds stay open and the paid sounds stay
/// locked when RevenueCat is missing, slow or failing (cached entitlement
/// and a rewarded unlock still open everything). The RevenueCat public SDK
/// key arrives at build time (--dart-define=RC_ANDROID_KEY=...).
class IAPConfig {
  static const String rcKeyAndroid = String.fromEnvironment(
    'RC_ANDROID_KEY',
    defaultValue: '',
  );
  static const String rcKeyIos = String.fromEnvironment(
    'RC_IOS_KEY',
    defaultValue: '',
  );

  /// RevenueCat entitlement that unlocks Pro.
  static const String entitlementId = 'pro';

  /// Store product ids as in the RevenueCat catalog (iap-catalog/sleep).
  /// RevenueCat offerings: default ($rc_weekly, $rc_monthly, $rc_annual,
  /// $rc_lifetime) and welcome ($rc_annual = pro_yearly_welcome).
  /// Offerings are fetched dynamically, so ids and prices can change in the
  /// stores/RevenueCat without an app update.
  static const String weeklyId = 'com.roidnet.sleepsounds.pro_weekly';
  static const String monthlyId = 'com.roidnet.sleepsounds.pro_monthly';
  static const String yearlyId = 'com.roidnet.sleepsounds.pro_yearly';
  static const String lifetimeId = 'com.roidnet.sleepsounds.pro_lifetime';
  static const String yearlyWelcomeId =
      'com.roidnet.sleepsounds.pro_yearly_welcome';

  /// RevenueCat offering id holding the discounted one-time welcome plan.
  static const String welcomeOfferingId = 'welcome';
  static const String welcomeShownKey = 'welcome_offer_shown';
  static const String goalKey = 'sleep_goal';

  static const String premiumStatusKey = 'is_pro';

  /// Rewarded unlock: watching one video opens everything for this long.
  static const String rewardedUntilKey = 'rewarded_until_ms';
  static const int rewardedHours = 8;
  static const String sessionPaywallShownKey = 'session_paywall_shown';

  /// Sounds available without Pro.
  /// Started when the big play button is pressed with nothing selected.
  static const String defaultSoundId = 'white_noise';

  static const Set<String> freeSoundIds = {
    // Noise colors
    'white_noise',
    'pink_noise',
    'brown_noise',
    'green_noise',
    'space_hum',
    // Water
    'rain',
    'heavy_rain',
    'thunderstorm',
    'ocean',
    'stream',
    'waterfall',
    'rain_leaves',
    'distant_thunder',
    'brook',
    'drizzle',
    'fountain',
    'rolling_thunder',
    // Nature
    'wind',
    'crickets',
    'fireplace',
    'wind_chimes',
    'snow_wind',
    'campfire',
    'dawn_birds',
    'forest_morning',
    'breeze',
    'night_forest',
    'frogs_pond',
    'owl_night',
    'wind_trees',
    // Home
    'fan',
    'air_conditioner',
    'hair_dryer',
    'washing_machine',
    'heartbeat',
    'cat_purr',
    'shower',
    'tibetan_bowl',
    'desk_fan',
    'library',
    // Travel
    'airplane',
    'car_ride',
    'train',
    // Baby
    'baby_shush',
    'baby_womb',
    'baby_pink',
    'baby_fan',
    // Extras
    'underwater',
    'cave_drips',
    'rain_tent',
    'whale',
  };

  /// Minimum play time (seconds) that counts as a first sleep session.
  static const int sessionSeconds = 60;
}
