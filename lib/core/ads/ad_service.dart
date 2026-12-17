import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:app_tracking_transparency/app_tracking_transparency.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../config/ad_config.dart';
import '../config/app_config.dart';

/// UMP consent, Mobile Ads init and the full-screen ads (app open,
/// interstitial, rewarded). Every call is wrapped so a missing plugin
/// (tests, unsupported platform) never breaks the app.
///
/// Sleep-safety rule (the top competitor complaint is ads waking people):
/// a full-screen ad is NEVER shown while sounds are playing, never on a
/// sound tap, and never right after another full-screen ad. Interstitials
/// only appear at a natural break the user chose (saving a mix) with a
/// frequency cap; app-open only on return after a long break while paused.
class AdService {
  static Future<void>? _initFuture;
  static bool _canRequest = false;

  /// True when iOS tracking was denied/restricted: request non-personalized ads.
  static bool nonPersonalized = false;

  static AdRequest request() => AdRequest(nonPersonalizedAds: nonPersonalized);

  /// True while the user has Pro: no ad is requested, shown or kept.
  static bool proActive = false;

  /// True while sleep sounds are playing: full-screen ads stay away.
  static bool playbackActive = false;
  static bool _showing = false;
  static DateTime? _lastFullScreenDismissed;
  static DateTime? _lastInterstitialShown;

  static void log(String msg) => debugPrint('ADPROOF $msg');
  static void _log(String msg) => log(msg);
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
    _log('init canRequest=$_canRequest testMode=${AdConfig.testMode}');
    _loadAppOpen();
    _loadInterstitial();
    _loadRewarded();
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
          _log('appopen loaded');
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

  static bool get _fullScreenBlocked =>
      proActive ||
      _showing ||
      playbackActive ||
      (_lastFullScreenDismissed != null &&
          DateTime.now().difference(_lastFullScreenDismissed!) <
              const Duration(seconds: 30));

  static void showAppOpen() {
    final ad = _appOpen;
    if (ad == null || _fullScreenBlocked) return;
    if (!AdConfig.proofMode &&
        DateTime.now().difference(_launch) < const Duration(minutes: 1)) {
      return;
    }
    if (_appOpenLoaded != null &&
        DateTime.now().difference(_appOpenLoaded!) > const Duration(hours: 4)) {
      ad.dispose();
      _appOpen = null;
      _loadAppOpen();
      return;
    }
    _showing = true;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdShowedFullScreenContent: (_) => _log('appopen shown'),
      onAdDismissedFullScreenContent: (a) {
        a.dispose();
        _appOpen = null;
        _showing = false;
        _lastFullScreenDismissed = DateTime.now();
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

  // --- Interstitial: natural breaks only, capped, never while playing ---

  static InterstitialAd? _interstitial;
  static bool _loadingInterstitial = false;

  static void _loadInterstitial() {
    if (!_canRequest || proActive || _loadingInterstitial || _interstitial != null) {
      return;
    }
    _loadingInterstitial = true;
    InterstitialAd.load(
      adUnitId: AdConfig.interstitialAdUnitId,
      request: request(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _log('interstitial loaded');
          _interstitial = ad;
          _loadingInterstitial = false;
        },
        onAdFailedToLoad: (e) {
          _loadingInterstitial = false;
          debugPrint('Interstitial failed (${e.code}): ${e.message}');
          Future.delayed(const Duration(seconds: 30), _loadInterstitial);
        },
      ),
    );
  }

  /// Shows the interstitial at a natural break (e.g. after saving a mix).
  /// Returns false without showing when capped, playing, Pro, or not loaded.
  static bool showInterstitialAtBreak() {
    final ad = _interstitial;
    if (ad == null || _fullScreenBlocked) return false;
    final now = DateTime.now();
    if (!AdConfig.proofMode) {
      if (now.difference(_launch) < const Duration(minutes: 2)) return false;
      if (_lastInterstitialShown != null &&
          now.difference(_lastInterstitialShown!) <
              const Duration(minutes: 3)) {
        return false;
      }
    }
    _interstitial = null;
    _showing = true;
    _lastInterstitialShown = now;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdShowedFullScreenContent: (_) => _log('interstitial shown'),
      onAdDismissedFullScreenContent: (a) {
        a.dispose();
        _showing = false;
        _lastFullScreenDismissed = DateTime.now();
        _loadInterstitial();
      },
      onAdFailedToShowFullScreenContent: (a, e) {
        debugPrint('Interstitial show failed (${e.code}): ${e.message}');
        a.dispose();
        _showing = false;
        _loadInterstitial();
      },
    );
    ad.show();
    return true;
  }

  // --- Rewarded: user-chosen, reward only from onUserEarnedReward ---

  static RewardedAd? _rewarded;
  static bool _loadingRewarded = false;

  static bool get rewardedReady => _rewarded != null && !proActive;

  static void _loadRewarded() {
    if (!_canRequest || proActive || _loadingRewarded || _rewarded != null) {
      return;
    }
    _loadingRewarded = true;
    RewardedAd.load(
      adUnitId: AdConfig.rewardedAdUnitId,
      request: request(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _log('rewarded loaded');
          _rewarded = ad;
          _loadingRewarded = false;
        },
        onAdFailedToLoad: (e) {
          _loadingRewarded = false;
          debugPrint('Rewarded failed (${e.code}): ${e.message}');
          Future.delayed(const Duration(seconds: 30), _loadRewarded);
        },
      ),
    );
  }

  /// Shows the rewarded ad the user asked for. [onReward] runs only when
  /// the SDK reports the reward was earned. Returns false if not ready.
  /// Playback is paused by the caller first if needed; the ad itself is
  /// never forced and never interrupts a playing mix on its own.
  static bool showRewarded(void Function() onReward) {
    final ad = _rewarded;
    if (ad == null || proActive || _showing) {
      _loadRewarded();
      return false;
    }
    _rewarded = null;
    _showing = true;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdShowedFullScreenContent: (_) => _log('rewarded shown'),
      onAdDismissedFullScreenContent: (a) {
        a.dispose();
        _showing = false;
        _lastFullScreenDismissed = DateTime.now();
        _loadRewarded();
      },
      onAdFailedToShowFullScreenContent: (a, e) {
        debugPrint('Rewarded show failed (${e.code}): ${e.message}');
        a.dispose();
        _showing = false;
        _loadRewarded();
      },
    );
    ad.show(
      onUserEarnedReward: (_, reward) {
        _log('rewarded earned ${reward.amount} ${reward.type}');
        onReward();
      },
    );
    return true;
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
    final away = p == null ? Duration.zero : DateTime.now().difference(p);
    final needed = AdConfig.proofMode
        ? const Duration(seconds: 5)
        : const Duration(minutes: 5);
    if (away >= needed) showAppOpen();
  }
}

class _Lifecycle extends WidgetsBindingObserver {
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) AdService._paused();
    if (state == AppLifecycleState.resumed) AdService._resumed();
  }
}
