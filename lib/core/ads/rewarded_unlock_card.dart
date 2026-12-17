import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../audio/audio_engine.dart';
import '../l10n/strings.dart';
import '../pro/pro_store.dart';
import 'ad_service.dart';

/// Rewarded entry, visible on the home screen before any free limit is hit:
/// one short video opens all sounds and mixing for 8 hours. The user asks
/// for the ad (confirm dialog first); the unlock is granted only from
/// onUserEarnedReward. Hidden for Pro; shows a calm active note during a
/// rewarded unlock.
class RewardedUnlockCard extends ConsumerStatefulWidget {
  const RewardedUnlockCard({super.key});

  @override
  ConsumerState<RewardedUnlockCard> createState() =>
      _RewardedUnlockCardState();
}

class _RewardedUnlockCardState extends ConsumerState<RewardedUnlockCard> {
  bool _busy = false;

  Future<void> _watch(Strings s) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.rewardedTitle),
        content: Text(s.rewardedBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(s.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(s.rewardedButton),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => _busy = true);
    await AdService.init();
    // Pause a playing mix first so the video never fights the sleep sound;
    // the user can press play again right after.
    if (ref.read(mixerProvider).playing) {
      await ref.read(mixerProvider.notifier).playPause();
    }
    final shown = AdService.showRewarded(() {
      ref.read(proProvider.notifier).grantRewardedUnlock();
      if (mounted) {
        ScaffoldMessenger.of(context)
          ..clearSnackBars()
          ..showSnackBar(SnackBar(content: Text(s.rewardedDone)));
      }
    });
    if (mounted) {
      setState(() => _busy = false);
      if (!shown) {
        ScaffoldMessenger.of(context)
          ..clearSnackBars()
          ..showSnackBar(SnackBar(content: Text(s.rewardedFailed)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final pro = ref.watch(proProvider);
    if (pro.isPro) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
        child: Row(
          children: [
            Icon(Icons.nightlight_round, color: theme.colorScheme.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    pro.rewardedActive ? s.rewardedActive : s.rewardedTitle,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (!pro.rewardedActive) ...[
                    const SizedBox(height: 2),
                    Text(s.rewardedBody, style: theme.textTheme.bodySmall),
                  ],
                ],
              ),
            ),
            if (!pro.rewardedActive)
              FilledButton(
                onPressed: _busy ? null : () => _watch(s),
                child: Text(s.rewardedButton),
              ),
          ],
        ),
      ),
    );
  }
}
