import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/audio/audio_engine.dart';
import '../../core/audio/sound_catalog.dart';
import '../../core/l10n/strings.dart';
import '../../core/pro/pro_store.dart';
import '../paywall/paywall_page.dart';
import '../../core/store/app_store.dart';

/// Saved and curated mixes.
class MixesPage extends ConsumerWidget {
  const MixesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final app = ref.watch(appProvider);
    final theme = Theme.of(context);
    List<SavedMix> favFirst(List<SavedMix> l) => [
          ...l.where((m) => app.favoriteMixes.contains(m.id)),
          ...l.where((m) => !app.favoriteMixes.contains(m.id)),
        ];
    final saved = favFirst(app.savedMixes);
    final curated = favFirst(curatedMixes());

    return Scaffold(
      appBar: AppBar(title: Text(s.mixesTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 24),
          children: [
            _header(theme, s.yourMixes),
            if (app.savedMixes.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Icon(Icons.library_music_outlined,
                          size: 40,
                          color: theme.colorScheme.onSurfaceVariant),
                      const SizedBox(height: 8),
                      Text(s.noMixesYet,
                          style: theme.textTheme.titleSmall),
                      const SizedBox(height: 4),
                      Text(s.noMixesHint,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall?.copyWith(
                              color:
                                  theme.colorScheme.onSurfaceVariant)),
                    ],
                  ),
                ),
              )
            else
              Card(
                child: Column(
                  children: [
                    for (var i = 0; i < saved.length; i++) ...[
                      if (i > 0)
                        const Divider(height: 1, indent: 16, endIndent: 16),
                      _mixTile(context, ref, saved[i], deletable: true),
                    ],
                  ],
                ),
              ),
            _header(theme, s.curatedMixes),
            Card(
              child: Column(
                children: [
                  for (var i = 0; i < curated.length; i++) ...[
                    if (i > 0)
                      const Divider(height: 1, indent: 16, endIndent: 16),
                    _mixTile(context, ref, curated[i], deletable: false),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _header(ThemeData theme, String label) => Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(4, 20, 4, 8),
        child: Text(label.toUpperCase(),
            style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                letterSpacing: 1.2,
                fontWeight: FontWeight.w700)),
      );

  Widget _mixTile(BuildContext context, WidgetRef ref, SavedMix mix,
      {required bool deletable}) {
    final s = ref.watch(stringsProvider);
    final theme = Theme.of(context);
    final first = soundById(mix.volumes.keys.first);
    final isFav = ref.watch(appProvider).favoriteMixes.contains(mix.id);
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: first.color.withValues(alpha: 0.2),
        child: Icon(first.icon, color: first.color),
      ),
      title: Text(mix.curated ? s.curatedMixName(mix.id) : mix.name,
          style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(
          mix.curated && _goalMix(ref.watch(appProvider).goal) == mix.id
              ? '${s.mixSoundsCount(mix.volumes.length)} · ${s.pickedForYou}'
              : s.mixSoundsCount(mix.volumes.length)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: s.catFavorites,
            icon: Icon(isFav ? Icons.star : Icons.star_border),
            color: isFav ? const Color(0xFFFFD54F) : null,
            onPressed: () =>
                ref.read(appProvider.notifier).toggleFavoriteMix(mix.id),
          ),
          IconButton(
            icon: const Icon(Icons.play_circle_fill),
            color: theme.colorScheme.primary,
            onPressed: () => _play(context, ref, mix),
          ),
          if (deletable)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () =>
                  ref.read(appProvider.notifier).deleteMix(mix.id),
            ),
        ],
      ),
      onTap: () => _play(context, ref, mix),
    );
  }

  static String? _goalMix(String? goal) => switch (goal) {
        'fall_asleep' => 'curated_rainy_night',
        'stay_asleep' => 'curated_deep_sleep',
        'block_noise' => 'curated_night_train',
        'baby' => 'curated_baby_calm',
        'focus' => 'curated_focus',
        _ => null,
      };

  void _play(BuildContext context, WidgetRef ref, SavedMix mix) {
    final pro = ref.read(proProvider);
    final locked = mix.volumes.keys.any((id) => !pro.soundUnlocked(id)) ||
        (pro.gated && mix.volumes.length > 1);
    if (locked) {
      showPaywall(context, reason: PaywallReason.mixer);
      return;
    }
    ref.read(mixerProvider.notifier).playMix(mix.volumes);
  }
}
