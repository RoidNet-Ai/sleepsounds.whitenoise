/// Unified in-app-purchase configuration (hook points only; IAP is disabled
/// until the owner creates products in Play Console - see AppConfig.iapEnabled).
class IAPConfig {
  static const String monthlyId = 'sleepsounds.monthly';
  static const String yearlyId = 'sleepsounds.yearly';

  static const Set<String> allProductIds = {monthlyId, yearlyId};

  static const String premiumStatusKey = 'is_premium';
}
