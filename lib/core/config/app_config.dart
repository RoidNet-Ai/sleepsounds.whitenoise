/// Unified app configuration. All app-specific metadata and external links
/// live here; nothing is hardcoded elsewhere (RoidNet standards).
class AppConfig {
  static const String appNameEn = 'Sleep Sounds: White Noise';
  static const String appNameAr = 'أصوات النوم: ضوضاء بيضاء';
  static const String packageName = 'com.roidnet.sleepsounds.whitenoise';

  static String get packageSuffix =>
      packageName.replaceFirst('com.roidnet.', '');

  // Feature flags (hooks ready; no live third-party keys in this build).
  static const bool supportsHuawei = false;
  static const bool isReligiousApp = false;
  static const bool firebaseEnabled =
      true; // runtime-guarded: needs google-services.json
  static const bool adsEnabled = true; // AdConfig: banner + app open
  static const bool iapEnabled = false; // IAPConfig holds the hook points

  static String get privacyPolicyUrl =>
      'https://roidnet.com/links/app-privacy.html?utm_source=$packageSuffix';
  static String get termsOfUseUrl =>
      'https://roidnet.com/links/app-terms.html?utm_source=$packageSuffix';
  static String get ourAppsUrl =>
      'https://roidnet.com/links/apps.html?utm_source=$packageSuffix';

  // Branding & contacts
  static String get roidnetUrl =>
      'https://roidnet.com/?utm_source=$packageSuffix';
  static const String supportEmail = 'info@roidnet.com';
  static const String developerName = 'RoidNet';

  static const String appStoreId = '6839988951';
  static String get appStoreUrl => appStoreId.isEmpty
      ? playStoreUrl
      : 'https://apps.apple.com/app/id$appStoreId?utm_source=$packageSuffix';
  static String get playStoreUrl =>
      'https://play.google.com/store/apps/details?id=$packageName&utm_source=$packageSuffix';

  // Standard RoidNet settings/contact config (skills: roidnet-standards)
  static const String feedbackCollection = 'feedback';
  static String get iqraUrl =>
      'https://roidnet.com/links/iqra.html?utm_source=$packageSuffix';
  static String get whatsappChannelUrl =>
      'https://roidnet.com/l/wa-channel/?utm_source=$packageSuffix';
  static const String whatsappNumber = '+963933025098';
  static const String contactPhone = '+963 933 025 098';
  static String getWhatsappUrl(String languageCode) {
    final isArabic = languageCode == 'ar';
    final appName = isArabic ? appNameAr : appNameEn;
    final message = isArabic
        ? 'السلام عليكم، أنا قادم من تطبيق ($appName) وأرغب في الاستفسار عن خدمات تطوير التطبيقات مخصصة.'
        : 'Hello, I am coming from ($appName) app and I want to inquire about custom app development services.';
    return 'https://wa.me/${whatsappNumber.replaceAll('+', '').replaceAll(' ', '')}?text=${Uri.encodeComponent(message)}';
  }
}
