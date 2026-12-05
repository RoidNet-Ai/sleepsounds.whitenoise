import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:app_tracking_transparency/app_tracking_transparency.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../config/ad_config.dart';
import '../config/app_config.dart';

/// UMP consent, Mobile Ads init and the app open ad. Every call is wrapped so
/// a missing plugin (tests, unsupported platform) never breaks the app.
class AdService {
  static Future<void>? _initFuture;
  static bool _canRequest = false;

  /// True when iOS tracking was denied/restricted: request non-personalized ads.
  static bool nonPersonalized = false;

  static AdRequest request() => AdRequest(nonPersonalizedAds: nonPersonalized);

  /// True while the user has Pro: no ad is requested, shown or kept.
  static bool proActive = false;
  static bool _showing = false;
  static AppOpenAd? _appOpen;
  static DateTime? _appOpenLoaded;
  static bool _loadingAppOpen = false;
  static int _retry = 0;
  static final DateTime _launch = DateTime.now();
  static const _backoff = [
    Duration(seconds: 30),
    Duration(seconds: 60),
    Duration(minutes: 5),
    Duration(minutes: 5),
    Duration(minutes: 5),
  ];
  static DateTime? _pausedAt;
  static bool _observing = false;

  static bool get supported =>
      AppConfig.adsEnabled && !kIsWeb && (Platform.isAndroid || Platform.isIOS);
  static bool get canRequestAds => _canRequest && !proActive;

  static Future<void> init() {
    if (!supported) return Future.value();
    return _initFuture ??= _doInit();
  }

  static Future<void> _doInit() async {
    try {
      if (Platform.isIOS) {
        // ATT prompt once the app is active, before any ad request.
        await Future.delayed(const Duration(milliseconds: 1200));
        try {
          final st =
              await AppTrackingTransparency.requestTrackingAuthorization();
          nonPersonalized = st != TrackingStatus.authorized;
        } catch (_) {
          nonPersonalized = true;
        }
      }
      final done = Completer<void>();
      ConsentInformation.instance.requestConsentInfoUpdate(
        ConsentRequestParameters(),
        () async {
          try {
            await ConsentForm.loadAndShowConsentFormIfRequired((_) {
              if (!done.isCompleted) done.complete();
            });
          } catch (_) {
            if (!done.isCompleted) done.complete();
          }
        },
        (FormError e) {
          debugPrint('UMP update failed: ${e.message}');
          if (!done.isCompleted) done.complete();
        },
      );
      await done.future.timeout(const Duration(seconds: 20), onTimeout: () {});
      _canRequest = await ConsentInformation.instance.canRequestAds();
      if (_canRequest) await _initAds();
    } catch (e) {
      debugPrint('Ad init error: $e');
    }
  }

  static Future<void> _initAds() async {
    await MobileAds.instance.updateRequestConfiguration(
      RequestConfiguration(
        maxAdContentRating: MaxAdContentRating.g,
        // General audience app: no child or teen treatment signal.
        ageRestrictedTreatment: AgeRestrictedTreatment.unspecified,
      ),
    );
    await MobileAds.instance.initialize();
    _loadAppOpen();
    if (!_observing) {
      _observing = true;
      WidgetsBinding.instance.addObserver(_Lifecycle());
    }
  }

  static void _loadAppOpen() {
    if (!_canRequest || _loadingAppOpen || _appOpen != null) return;
    _loadingAppOpen = true;
    AppOpenAd.load(
      adUnitId: AdConfig.appOpenAdUnitId,
      request: request(),
      adLoadCallback: AppOpenAdLoadCallback(
        onAdLoaded: (ad) {
          _appOpen = ad;
          _appOpenLoaded = DateTime.now();
          _loadingAppOpen = false;
          _retry = 0;
          // No ad on cold start: the first screen is never blocked. App open
          // ads only show when the user returns after a long break.
        },
        onAdFailedToLoad: (e) {
          _loadingAppOpen = false;
          debugPrint('App open failed (${e.code}): ${e.message}');
          if (_retry < _backoff.length) {
            Future.delayed(_backoff[_retry++], _loadAppOpen);
          }
        },
      ),
    );
  }

  static void showAppOpen() {
    final ad = _appOpen;
    if (ad == null || _showing || proActive) return;
    if (DateTime.now().difference(_launch) < const Duration(minutes: 1)) return;
    if (_appOpenLoaded != null &&
        DateTime.now().difference(_appOpenLoaded!) > const Duration(hours: 4)) {
      ad.dispose();
      _appOpen = null;
      _loadAppOpen();
      return;
    }
    _showing = true;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (a) {
        a.dispose();
        _appOpen = null;
        _showing = false;
        _loadAppOpen();
      },
      onAdFailedToShowFullScreenContent: (a, e) {
        debugPrint('App open show failed (${e.code}): ${e.message}');
        a.dispose();
        _appOpen = null;
        _showing = false;
        _loadAppOpen();
      },
    );
    ad.show();
  }

  static Future<bool> get privacyOptionsRequired async {
    if (!supported) return false;
    try {
      return await ConsentInformation.instance
              .getPrivacyOptionsRequirementStatus() ==
          PrivacyOptionsRequirementStatus.required;
    } catch (_) {
      return false;
    }
  }

  /// AdMob Ad Inspector for mediation and network testing.
  static void openAdInspector() {
    if (!supported || !_canRequest) return;
    try {
      MobileAds.instance.openAdInspector((_) {});
    } catch (_) {}
  }

  static void showPrivacyOptions() {
    try {
      ConsentForm.showPrivacyOptionsForm((_) {});
    } catch (_) {}
  }

  static void _paused() => _pausedAt = DateTime.now();
  static void _resumed() {
    final p = _pausedAt;
    if (p != null && DateTime.now().difference(p).inMinutes >= 5) {
      showAppOpen();
    }
  }
}

class _Lifecycle extends WidgetsBindingObserver {
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) AdService._paused();
    if (state == AppLifecycleState.resumed) AdService._resumed();
  }
}
