import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show PlatformException;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import '../ads/ad_service.dart';
import '../config/iap_config.dart';
import '../store/app_store.dart';
import 'package:clock/clock.dart';

enum ProKind { weekly, monthly, yearly, lifetime }

/// One purchasable option, already reduced to what the paywall shows.
class ProOffer {
  const ProOffer({
    required this.id,
    required this.kind,
    required this.priceString,
    this.price = 0,
    this.currencyCode = '',
    this.trialDays,
    this.native,
  });

  final String id;
  final ProKind kind;
  final String priceString;
  final double price;
  final String currencyCode;

  /// Free-trial length when the store product has one, else null.
  final int? trialDays;
  final Object? native;
}

/// Thin wrapper so the purchase SDK can be faked in tests.
abstract class ProBackend {
  bool get configured;
  Future<void> init(void Function(bool isPro) onChanged);
  Future<ProCatalog> offers();

  /// Returns the new pro state; null when the user cancelled.
  Future<bool?> purchase(ProOffer offer);
  Future<bool> restore();
}

/// Regular plans plus the optional one-time welcome offering.
class ProCatalog {
  const ProCatalog(this.main, this.welcome);
  final List<ProOffer> main;
  final List<ProOffer> welcome;
}

class RevenueCatBackend extends ProBackend {
  String get _key {
    if (kIsWeb) return '';
    if (Platform.isAndroid) return IAPConfig.rcKeyAndroid;
    if (Platform.isIOS) return IAPConfig.rcKeyIos;
    return '';
  }

  @override
  bool get configured => _key.isNotEmpty;

  static bool _isPro(CustomerInfo i) =>
      i.entitlements.active.containsKey(IAPConfig.entitlementId);

  @override
  Future<void> init(void Function(bool isPro) onChanged) async {
    await Purchases.configure(PurchasesConfiguration(_key));
    Purchases.addCustomerInfoUpdateListener((i) => onChanged(_isPro(i)));
    onChanged(_isPro(await Purchases.getCustomerInfo()));
  }

  List<ProOffer> _convert(Offering? o) {
    if (o == null) return const [];
    final out = <ProOffer>[];
    for (final p in o.availablePackages) {
      final kind = switch (p.packageType) {
        PackageType.weekly => ProKind.weekly,
        PackageType.monthly => ProKind.monthly,
        PackageType.annual => ProKind.yearly,
        PackageType.lifetime => ProKind.lifetime,
        _ => null,
      };
      if (kind == null) continue;
      final intro = p.storeProduct.introductoryPrice;
      int? trial;
      if (kind == ProKind.yearly && intro != null && intro.price == 0) {
        final n = intro.periodNumberOfUnits * intro.cycles;
        trial = switch (intro.periodUnit) {
          PeriodUnit.day => n,
          PeriodUnit.week => n * 7,
          PeriodUnit.month => n * 30,
          _ => null,
        };
      }
      out.add(
        ProOffer(
          id: p.identifier,
          kind: kind,
          priceString: p.storeProduct.priceString,
          price: p.storeProduct.price,
          currencyCode: p.storeProduct.currencyCode,
          trialDays: trial,
          native: p,
        ),
      );
    }
    return out;
  }

  @override
  Future<ProCatalog> offers() async {
    final all = await Purchases.getOfferings();
    return ProCatalog(
      _convert(all.current),
      _convert(all.all[IAPConfig.welcomeOfferingId]),
    );
  }

  @override
  Future<bool?> purchase(ProOffer offer) async {
    try {
      final r = await Purchases.purchase(
        PurchaseParams.package(offer.native as Package),
      );
      return _isPro(r.customerInfo);
    } on PlatformException catch (e) {
      if (PurchasesErrorHelper.getErrorCode(e) ==
          PurchasesErrorCode.purchaseCancelledError) {
        return null;
      }
      rethrow;
    }
  }

  @override
  Future<bool> restore() async => _isPro(await Purchases.restorePurchases());
}

class ProState {
  const ProState({
    this.enabled = false,
    this.isPro = false,
    this.offers = const [],
    this.welcomeOffers = const [],
    this.loading = false,
    this.busy = false,
    this.offersFailed = false,
    this.sessionPaywallPending = false,
    this.rewardedUntil,
  });

  /// IAP is configured (a RevenueCat key exists). Gating does not depend on
  /// it: without a key the paid sounds stay locked and the free ones open.
  final bool enabled;
  final bool isPro;
  final List<ProOffer> offers;
  final List<ProOffer> welcomeOffers;
  final bool loading;
  final bool busy;
  final bool offersFailed;

  /// First sleep session ended: the shell shows the paywall once.
  final bool sessionPaywallPending;

  /// Rewarded unlock expiry (one video opens everything for 8 hours).
  final DateTime? rewardedUntil;

  bool get rewardedActive =>
      rewardedUntil != null && rewardedUntil!.isAfter(clock.now());

  /// Everything is open: Pro, or a rewarded unlock that has not expired.
  bool get fullyUnlocked => isPro || rewardedActive;

  /// Locked state: no Pro and no rewarded unlock. Fail-closed even when
  /// RevenueCat has no key or failed to load.
  bool get gated => !fullyUnlocked;

  bool soundUnlocked(String id) =>
      fullyUnlocked || IAPConfig.freeSoundIds.contains(id);

  ProState copyWith({
    bool? enabled,
    bool? isPro,
    List<ProOffer>? offers,
    List<ProOffer>? welcomeOffers,
    bool? loading,
    bool? busy,
    bool? offersFailed,
    bool? sessionPaywallPending,
    DateTime? Function()? rewardedUntil,
  }) => ProState(
    enabled: enabled ?? this.enabled,
    isPro: isPro ?? this.isPro,
    offers: offers ?? this.offers,
    welcomeOffers: welcomeOffers ?? this.welcomeOffers,
    loading: loading ?? this.loading,
    busy: busy ?? this.busy,
    offersFailed: offersFailed ?? this.offersFailed,
    sessionPaywallPending: sessionPaywallPending ?? this.sessionPaywallPending,
    rewardedUntil: rewardedUntil != null ? rewardedUntil() : this.rewardedUntil,
  );
}

class ProController extends Notifier<ProState> {
  ProBackend get _backend => ref.read(proBackendProvider);

  @override
  ProState build() {
    final prefs = ref.read(prefsProvider);
    final cached = prefs.getBool(IAPConfig.premiumStatusKey);
    AdService.proActive = cached ?? false;
    final untilMs = prefs.getInt(IAPConfig.rewardedUntilKey);
    return ProState(
      enabled: _backend.configured,
      isPro: cached ?? false,
      rewardedUntil: untilMs == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(untilMs),
    );
  }

  /// Called once at launch. Safe without a key or plugin.
  Future<void> init() async {
    if (!_backend.configured) return;
    try {
      await _backend.init(_setPro);
    } catch (e) {
      debugPrint('Purchases init failed: $e');
    }
  }

  void _setPro(bool pro) {
    AdService.proActive = pro;
    ref.read(prefsProvider).setBool(IAPConfig.premiumStatusKey, pro);
    state = state.copyWith(isPro: pro);
  }

  Future<void> loadOffers() async {
    if (!_backend.configured) return;
    state = state.copyWith(loading: true, offersFailed: false);
    try {
      final c = await _backend.offers();
      state = state.copyWith(
        offers: c.main,
        welcomeOffers: c.welcome,
        loading: false,
        offersFailed: c.main.isEmpty,
      );
    } catch (_) {
      state = state.copyWith(loading: false, offersFailed: true);
    }
  }

  /// true = now pro, false = not pro, null = cancelled. Throws on store error.
  Future<bool?> buy(ProOffer offer) async {
    state = state.copyWith(busy: true);
    try {
      final r = await _backend.purchase(offer);
      if (r != null) _setPro(r);
      return r;
    } finally {
      state = state.copyWith(busy: false);
    }
  }

  Future<bool> restore() async {
    state = state.copyWith(busy: true);
    try {
      final r = await _backend.restore();
      _setPro(r);
      return r;
    } finally {
      state = state.copyWith(busy: false);
    }
  }

  /// A sleep session of at least [IAPConfig.sessionSeconds] just ended.
  void sessionEnded() {
    if (!state.gated) return;
    final prefs = ref.read(prefsProvider);
    if (prefs.getBool(IAPConfig.sessionPaywallShownKey) ?? false) return;
    prefs.setBool(IAPConfig.sessionPaywallShownKey, true);
    state = state.copyWith(sessionPaywallPending: true);
  }

  /// The one-time welcome offer is available and has not been shown yet.
  bool get welcomeAvailable =>
      state.gated &&
      state.welcomeOffers.isNotEmpty &&
      !(ref.read(prefsProvider).getBool(IAPConfig.welcomeShownKey) ?? false);

  void markWelcomeShown() =>
      ref.read(prefsProvider).setBool(IAPConfig.welcomeShownKey, true);

  void sessionPaywallConsumed() =>
      state = state.copyWith(sessionPaywallPending: false);

  /// Grants the rewarded unlock. Called only from onUserEarnedReward.
  void grantRewardedUnlock() {
    final until = clock.now().add(
      const Duration(hours: IAPConfig.rewardedHours),
    );
    ref
        .read(prefsProvider)
        .setInt(IAPConfig.rewardedUntilKey, until.millisecondsSinceEpoch);
    state = state.copyWith(rewardedUntil: () => until);
  }
}

final proBackendProvider = Provider<ProBackend>((ref) => RevenueCatBackend());

final proProvider = NotifierProvider<ProController, ProState>(
  ProController.new,
);
