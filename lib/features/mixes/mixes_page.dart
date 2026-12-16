import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/audio/audio_engine.dart';
import '../../core/audio/sound_catalog.dart';
import '../../core/l10n/strings.dart';
import '../../core/pro/pro_store.dart';
import '../paywall/paywall_page.dart';
import '../../core/reminder/bedtime_reminder.dart';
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
                      Icon(
                        Icons.library_music_outlined,
                        size: 40,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(height: 8),
                      Text(s.noMixesYet, style: theme.textTheme.titleSmall),
                      const SizedBox(height: 4),
                      Text(
                        s.noMixesHint,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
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
            _header(theme, s.routinesHeader),
            Card(
              child: Column(
                children: [
                  for (var i = 0; i < kRoutines.length; i++) ...[
                    if (i > 0)
                      const Divider(height: 1, indent: 16, endIndent: 16),
                    _routineTile(context, ref, kRoutines[i]),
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
    child: Text(
      label.toUpperCase(),
      style: theme.textTheme.labelMedium?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
        letterSpacing: 1.2,
        fontWeight: FontWeight.w700,
      ),
    ),
  );

  Widget _mixTile(
    BuildContext context,
    WidgetRef ref,
    SavedMix mix, {
    required bool deletable,
  }) {
    final s = ref.watch(stringsProvider);
    final theme = Theme.of(context);
    final first = soundById(mix.volumes.keys.first);
    final isFav = ref.watch(appProvider).favoriteMixes.contains(mix.id);
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: first.color.withValues(alpha: 0.2),
        child: Icon(first.icon, color: first.color),
      ),
      title: Text(
        mix.curated ? s.curatedMixName(mix.id) : mix.name,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        mix.curated && _goalMix(ref.watch(appProvider).goal) == mix.id
            ? '${s.mixSoundsCount(mix.volumes.length)} · ${s.pickedForYou}'
            : s.mixSoundsCount(mix.volumes.length),
      ),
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
          if (deletable) ...[
            TextButton(
              onPressed: () => _rename(context, ref, mix),
              child: Text(s.editLabel),
            ),
            TextButton(
              onPressed: () => _confirmDelete(context, ref, mix),
              child: Text(s.deleteMix),
            ),
          ],
        ],
      ),
      onTap: () => _play(context, ref, mix),
    );
  }

  Future<void> _rename(BuildContext context, WidgetRef ref, SavedMix mix) async {
    final s = ref.read(stringsProvider);
    final controller = TextEditingController(text: mix.name);
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.editLabel),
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
    if (name != null && name.trim().isNotEmpty) {
      await ref.read(appProvider.notifier).renameMix(mix.id, name.trim());
    }
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    SavedMix mix,
  ) async {
    final s = ref.read(stringsProvider);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.deleteMix),
        content: Text(s.deleteMixConfirm(mix.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(s.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(s.deleteMix),
          ),
        ],
      ),
    );
    if (ok == true) {
      await ref.read(appProvider.notifier).deleteMix(mix.id);
    }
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
    final locked =
        mix.volumes.keys.any((id) => !pro.soundUnlocked(id)) ||
        (pro.gated && mix.volumes.length > 1);
    if (locked) {
      showPaywall(context, reason: PaywallReason.mixer);
      return;
    }
    ref.read(mixerProvider.notifier).playMix(mix.volumes);
  }

  Widget _routineTile(BuildContext context, WidgetRef ref, Routine r) {
    final s = ref.watch(stringsProvider);
    return ListTile(
      leading: Icon(r.icon),
      title: Text(
        s.routineName(r.id),
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
      subtitle: Text(s.routineSub(r.timerMinutes)),
      trailing: IconButton(
        tooltip: s.routineReminderTip,
        icon: const Icon(Icons.notifications_active_outlined),
        onPressed: () async {
          final messenger = ScaffoldMessenger.of(context);
          final ok = await BedtimeReminder.requestPermission();
          if (!ok) {
            messenger.showSnackBar(SnackBar(content: Text(s.reminderDenied)));
            return;
          }
          await BedtimeReminder.schedule(
            r.bedtimeMinutes,
            title: s.reminderTitle,
            body: s.reminderBody,
            s: s,
          );
          await ref
              .read(appProvider.notifier)
              .setReminderMinutes(r.bedtimeMinutes);
          if (!context.mounted) return;
          messenger.showSnackBar(
            SnackBar(
              content: Text(
                TimeOfDay(
                  hour: r.bedtimeMinutes ~/ 60,
                  minute: r.bedtimeMinutes % 60,
                ).format(context),
              ),
            ),
          );
        },
      ),
      onTap: () async {
        final pro = ref.read(proProvider);
        if (pro.gated) {
          showPaywall(context);
          return;
        }
        final mixer = ref.read(mixerProvider.notifier);
        await mixer.playMix(r.mix);
        await mixer.startTimer(Duration(minutes: r.timerMinutes));
      },
    );
  }
}

/// A bedtime routine: sounds, sleep timer and a suggested bedtime in one tap.
class Routine {
  const Routine(
    this.id,
    this.icon,
    this.mix,
    this.timerMinutes,
    this.bedtimeMinutes,
  );
  final String id;
  final IconData icon;
  final Map<String, double> mix;
  final int timerMinutes;
  final int bedtimeMinutes;
}

const kRoutines = [
  Routine(
    'wind_down',
    Icons.self_improvement,
    {'rain': 0.5, 'fireplace': 0.3},
    45,
    22 * 60,
  ),
  Routine(
    'nap',
    Icons.airline_seat_recline_normal,
    {'ocean': 0.55, 'wind': 0.2},
    30,
    14 * 60,
  ),
  Routine(
    'deep',
    Icons.nights_stay,
    {'brown_noise': 0.4, 'rain': 0.35, 'distant_thunder': 0.2},
    120,
    22 * 60 + 30,
  ),
  Routine(
    'baby',
    Icons.child_care,
    {'white_noise': 0.45, 'heartbeat': 0.3},
    60,
    19 * 60 + 30,
  ),
];
