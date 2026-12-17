import 'package:material_ui/material_ui.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/ad_config.dart';
import '../pro/pro_store.dart';
import 'ad_service.dart';

/// Anchored adaptive banner. Collapses to zero height until an ad has loaded.
class BannerAdWidget extends ConsumerStatefulWidget {
  const BannerAdWidget({super.key});

  @override
  ConsumerState<BannerAdWidget> createState() => _BannerAdWidgetState();
}

class _BannerAdWidgetState extends ConsumerState<BannerAdWidget> {
  BannerAd? _ad;
  bool _loaded = false;
  int _retry = 2;

  @override
  void initState() {
    super.initState();
    if (AdService.supported) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _start());
    }
  }

  Future<void> _start() async {
    try {
      await AdService.init();
      if (!mounted || !AdService.canRequestAds) return;
      final width = MediaQuery.of(context).size.width.truncate();
      final size = await AdSize.getLargeAnchoredAdaptiveBannerAdSize(width);
      if (size == null || !mounted) return;
      _ad = BannerAd(
        adUnitId: AdConfig.bannerAdUnitId,
        size: size,
        request: AdService.request(),
        listener: BannerAdListener(
          onAdLoaded: (_) {
            AdService.log('banner loaded');
            _retry = 2;
            if (mounted) setState(() => _loaded = true);
          },
          onAdFailedToLoad: (ad, e) {
            ad.dispose();
            _ad = null;
            if (mounted) setState(() => _loaded = false);
            Future.delayed(Duration(seconds: _retry), () {
              if (mounted && !_loaded) _start();
            });
            _retry = (_retry * 2).clamp(2, 64);
          },
        ),
      )..load();
    } catch (_) {}
  }

  @override
  void dispose() {
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ad = _ad;
    if (ref.watch(proProvider).isPro) return const SizedBox.shrink();
    if (!_loaded || ad == null) return const SizedBox.shrink();
    return SizedBox(
      width: ad.size.width.toDouble(),
      height: ad.size.height.toDouble(),
      child: AdWidget(ad: ad),
    );
  }
}
