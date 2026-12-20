import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/ads/ad_service.dart';
import '../../core/audio/audio_engine.dart';
import '../../core/audio/sound_catalog.dart';
import '../../core/l10n/strings.dart';
import '../../core/pro/pro_store.dart';
import '../paywall/paywall_page.dart';
import '../../core/store/app_store.dart';
import 'package:clock/clock.dart';

/// Bottom sheet with per-sound volume sliders, sleep timer and mix saving.
Future<void> showMixerSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => const MixerSheet(),
  );
}

class MixerSheet extends ConsumerWidget {
  const MixerSheet({super.key});

  static const _timerOptions = <Duration?>[
    null,
    Duration(minutes: 5),
    Duration(minutes: 10),
    Duration(minutes: 15),
    Duration(minutes: 30),
    Duration(minutes: 45),
    Duration(hours: 1),
    Duration(hours: 2),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final mixer = ref.watch(mixerProvider);
    final theme = Theme.of(context);
    final notifier = ref.read(mixerProvider.notifier);
    final gated = ref.watch(proProvider).gated;
    void lockedTap(PaywallReason r) {
      Navigator.pop(context);
      showPaywall(context, reason: r);
    }

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsetsDirectional.fromSTEB(20, 0, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              s.mixer,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            for (final entry in mixer.volumes.entries)
              _volumeRow(context, ref, entry.key, entry.value),
            if (gated)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: ActionChip(
                  avatar: const Icon(Icons.lock_outline, size: 18),
                  label: Text(s.layerSounds),
                  onPressed: () => lockedTap(PaywallReason.mixer),
                ),
              ),
            const SizedBox(height: 12),
            Text(
              s.sleepTimer,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final d in _timerOptions)
                  ChoiceChip(
                    label: Text(
                      d == null
                          ? s.timerOff
                          : d.inHours >= 1
                          ? s.timerHours(d.inHours)
                          : s.timerMinutes(d.inMinutes),
                    ),
                    selected: d == null
                        ? mixer.timerEndsAt == null
                        : mixer.timerEndsAt != null &&
                              (mixer.timerEndsAt!
                                              .difference(clock.now())
                                              .inSeconds -
                                          d.inSeconds)
                                      .abs() <
                                  90,
                    // The sleep timer is free for everyone: it is a core
                    // sleep feature, not a paid extra.
                    onSelected: (_) {
                      if (d == null) {
                        notifier.cancelTimer();
                      } else {
                        notifier.startTimer(d);
                      }
                    },
                  ),
                ActionChip(
                  avatar: const Icon(Icons.tune, size: 18),
                  label: Text(s.customTimer),
                  onPressed: () async {
                    final m = await _pickMinutes(context, s);
                    if (m != null) notifier.startTimer(Duration(minutes: m));
                  },
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(s.fadeOutNote, style: theme.textTheme.labelSmall),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.stop_outlined),
                    label: Text(s.stopAll),
                    onPressed: () {
                      notifier.stopAll();
                      Navigator.pop(context);
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    icon: const Icon(Icons.save_outlined),
                    label: Text(s.saveMix),
                    onPressed: () => gated
                        ? lockedTap(PaywallReason.mixer)
                        : _saveMix(context, ref),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _volumeRow(
    BuildContext context,
    WidgetRef ref,
    String soundId,
    double volume,
  ) {
    final s = ref.watch(stringsProvider);
    final def = soundById(soundId);
    return Row(
      children: [
        Icon(def.icon, color: def.color),
        const SizedBox(width: 8),
        SizedBox(
          width: 96,
          child: Text(
            def.nameOf(s),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        Expanded(
          child: Slider(
            value: volume,
            onChanged: (v) =>
                ref.read(mixerProvider.notifier).setVolume(soundId, v),
          ),
        ),
        TextButton(
          onPressed: () =>
              ref.read(mixerProvider.notifier).removeSound(soundId),
          child: Text(s.removeLabel),
        ),
      ],
    );
  }

  Future<void> _saveMix(BuildContext context, WidgetRef ref) async {
    final s = ref.read(stringsProvider);
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.saveMix),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(hintText: s.nameYourMix),
          onSubmitted: (v) => Navigator.pop(ctx, v),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(s.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, controller.text),
            child: Text(s.save),
          ),
        ],
      ),
    );
    if (name == null || name.trim().isEmpty) return;
    final volumes = ref.read(mixerProvider).volumes;
    await ref.read(appProvider.notifier).saveMix(name.trim(), volumes);
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(s.mixSaved)));
      // Natural break: the mix is saved and the user chose this moment.
      // The ad service still refuses while sounds are playing, for Pro,
      // and inside its frequency cap.
      AdService.showInterstitialAtBreak();
    }
  }
}

Future<int?> _pickMinutes(BuildContext context, Strings s) {
  var value = 45.0;
  return showDialog<int>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) => AlertDialog(
        title: Text(s.sleepTimer),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              value >= 60 && value % 60 == 0
                  ? s.timerHours((value / 60).round())
                  : s.timerMinutes(value.round()),
              style: Theme.of(ctx).textTheme.headlineSmall,
            ),
            Slider(
              value: value,
              min: 5,
              max: 180,
              divisions: 35,
              onChanged: (v) => setState(() => value = v),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(MaterialLocalizations.of(ctx).cancelButtonLabel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, value.round()),
            child: Text(s.customTimer),
          ),
        ],
      ),
    ),
  );
}
