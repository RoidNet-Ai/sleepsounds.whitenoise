import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:material_ui/material_ui.dart';

import '../config/ad_config.dart';
import '../pro/pro_store.dart';
import 'ad_service.dart';

/// A native ad inside the sounds list, rendered by the app's own platform
/// factory ('listTile': Android/iOS factories with a real MediaView) and
/// labelled "Ad" by the factory layout itself. Collapses to nothing until
/// an ad has actually loaded, and never shows to Pro or during a rewarded
/// unlock.
class NativeAdTile extends ConsumerStatefulWidget {
  const NativeAdTile({super.key});

  @override
  ConsumerState<NativeAdTile> createState() => _NativeAdTileState();
}

class _NativeAdTileState extends ConsumerState<NativeAdTile> {
  NativeAd? _ad;
  bool _loaded = false;
  bool _requested = false;
  int _retries = 0;

  void _load() {
    if (_requested || !mounted || kIsWeb) return;
    _requested = true;
    final ad = NativeAd(
      adUnitId: AdConfig.nativeAdUnitId,
      factoryId: 'listTile',
      request: AdService.request(),
      listener: NativeAdListener(
        onAdLoaded: (_) {
          AdService.log('native loaded');
          if (mounted) setState(() => _loaded = true);
        },
        onAdFailedToLoad: (ad, error) {
          AdService.log('native failed ${error.code} ${error.message}');
          ad.dispose();
          if (mounted && _retries < 5) {
            _retries++;
            _requested = false;
            Future.delayed(Duration(seconds: 10 * _retries), () {
              if (mounted) _load();
            });
          }
        },
      ),
    );
    _ad = ad;
    ad.load();
  }

  @override
  void initState() {
    super.initState();
    if (AdService.supported) {
      AdService.init().then((_) {
        if (mounted && AdService.canRequestAds) _load();
      });
    }
  }

  @override
  void dispose() {
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (ref.watch(proProvider).fullyUnlocked) return const SizedBox.shrink();
    final ad = _ad;
    if (!_loaded || ad == null) return const SizedBox.shrink();
    return Card(
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: SizedBox(height: 280, child: AdWidget(ad: ad)),
    );
  }
}
