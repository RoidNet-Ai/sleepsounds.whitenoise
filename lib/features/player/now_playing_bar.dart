import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/audio/audio_engine.dart';
import '../../core/audio/sound_catalog.dart';
import '../../core/l10n/strings.dart';
import '../../core/theme/app_theme.dart';
import 'mixer_sheet.dart';
import '../../../core/format.dart';

/// Persistent mini-player above the navigation bar whenever a mix is active.
class NowPlayingBar extends ConsumerWidget {
  const NowPlayingBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final mixer = ref.watch(mixerProvider);
    if (!mixer.hasActive) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final names = mixer.volumes.keys
        .map((id) => soundById(id).nameOf(s))
        .join(' + ');

    return Material(
      color: theme.colorScheme.surfaceContainerHigh,
      child: Semantics(
        button: true,
        label: s.mixer,
        child: InkWell(
        onTap: () => showMixerSheet(context),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 8, 8),
          child: Row(
            children: [
              Icon(Icons.graphic_eq, color: AppColors.accent),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      names,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (mixer.timerEndsAt != null)
                      Text(
                        s.timerEndsAt(
                          // Latin digits in every language.
                          formatSkeleton(mixer.timerEndsAt!, 'en', 'jm'),
                        ),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
              IconButton(
                tooltip: mixer.playing ? s.pause : s.play,
                icon: Icon(
                  mixer.playing
                      ? Icons.pause_circle_filled
                      : Icons.play_circle_fill,
                ),
                iconSize: 34,
                color: AppColors.accent,
                onPressed: () => ref.read(mixerProvider.notifier).playPause(),
              ),
            ],
          ),
        ),
        ),
      ),
    );
  }
}
