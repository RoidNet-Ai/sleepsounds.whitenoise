/// In-app purchase configuration (RevenueCat). Nothing is created in the
/// stores or RevenueCat from this file; it only names what the app expects.
///
/// Gating is OFF until a RevenueCat public SDK key is supplied at build time
/// (--dart-define=RC_ANDROID_KEY=... / RC_IOS_KEY=...). Without a key the app
/// behaves as fully unlocked, so a build can never ship locked with no way to
/// buy.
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
  static const String sessionPaywallShownKey = 'session_paywall_shown';

  /// Sounds available without Pro.
  /// Started when the big play button is pressed with nothing selected.
  static const String defaultSoundId = 'white_noise';

  static const Set<String> freeSoundIds = {
    'white_noise',
    'pink_noise',
    'brown_noise',
    'rain',
    'ocean',
    'stream',
    'wind',
    'fan',
  };

  /// Minimum play time (seconds) that counts as a first sleep session.
  static const int sessionSeconds = 60;
}
