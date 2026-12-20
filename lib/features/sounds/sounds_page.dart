import '../../core/update/app_update_service.dart';

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/ads/native_ad_tile.dart';
import '../../core/ads/rewarded_unlock_card.dart';
import '../../core/audio/audio_engine.dart';
import '../../core/audio/sound_catalog.dart';
import '../../core/l10n/strings.dart';
import '../../core/pro/pro_store.dart';
import '../paywall/paywall_page.dart';
import '../../core/store/app_store.dart';
import '../../core/theme/night_scene.dart';
import '../night/night_clock_page.dart';
import 'package:clock/clock.dart';

/// Home: the sound catalog grid with category filter and search.
class SoundsPage extends ConsumerStatefulWidget {
  const SoundsPage({super.key});

  @override
  ConsumerState<SoundsPage> createState() => _SoundsPageState();
}

class _SoundsPageState extends ConsumerState<SoundsPage> {
  SoundCategory? _category; // null = all
  bool _favorites = false;
  String _query = '';

  // Ticks the timer ring and the gradual scene dimming while a sleep
  // timer is running.
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    // Remote update check once the home screen is mounted.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) AppUpdateService.instance.checkForUpdates(context);
    });
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      final ends = ref.read(mixerProvider).timerEndsAt;
      if (mounted && ends != null) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final mixer = ref.watch(mixerProvider);
    final favs = ref.watch(appProvider).favoriteSounds;

    // Surface a sound that failed to prepare (e.g. storage full).
    ref.listen<MixerState>(mixerProvider, (prev, next) {
      if (next.errorSeq != (prev?.errorSeq ?? 0) && next.failedId != null) {
        // Diagnostic detail stays visible while the field failure from the
        // release build is being pinned down (pre-launch; single tester).
        final detail = next.lastError;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(
                detail == null ? s.soundLoadError : '${s.soundLoadError}\n$detail',
              ),
            ),
          );
      }
    });

    final items = kSoundCatalog.where((d) {
      if (_favorites && !favs.contains(d.id)) return false;
      if (_category != null && d.category != _category) return false;
      if (_query.isNotEmpty &&
          !d.nameOf(s).toLowerCase().contains(_query.toLowerCase())) {
        return false;
      }
      return true;
    }).toList();

    final mixer2 = ref.watch(mixerProvider);
    final timerEnds = mixer2.timerEndsAt;
    final fade = mixer2.fadeSeconds;
    double? progress;
    var dim = 0.0;
    if (timerEnds != null) {
      final left = timerEnds.difference(clock.now()).inMilliseconds / 1000.0;
      progress = (left / fade).clamp(0.0, 1.0);
      // Dim gradually as the timer runs out (never fully black).
      dim = (1 - progress) * 0.8;
    }
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text(
          s.soundsTitle,
          style: const TextStyle(
            shadows: [Shadow(blurRadius: 8, color: Colors.black54)],
          ),
        ),
        actions: [
          IconButton(
            tooltip: s.nightClock,
            icon: const Icon(Icons.nightlight_outlined),
            onPressed: () => openNightClock(context),
          ),
        ],
      ),
      body: NightScene(
        dim: dim,
        child: SafeArea(
        child: Column(
          children: [
            Center(
              child: Padding(
                padding: const EdgeInsets.only(top: 4, bottom: 4),
                child: PlayOrb(
                  playing: mixer2.playing,
                  // Always tappable: with nothing selected the orb starts
                  // the default sound instead of sitting dead.
                  enabled: true,
                  timerProgress: progress,
                  onTap: () =>
                      ref.read(mixerProvider.notifier).playPause(),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 4, 16, 8),
              child: SearchBar(
                hintText: s.searchHint,
                leading: const Icon(Icons.search),
                elevation: const WidgetStatePropertyAll(0),
                onChanged: (v) => setState(() => _query = v),
              ),
            ),
            SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsetsDirectional.only(start: 16),
                children: [
                  _chip(
                    s.catAll,
                    _category == null && !_favorites,
                    () => setState(() {
                      _category = null;
                      _favorites = false;
                    }),
                  ),
                  _chip(
                    '★ ${s.catFavorites}',
                    _favorites,
                    () => setState(() {
                      _category = null;
                      _favorites = true;
                    }),
                  ),
                  for (final c in SoundCategory.values)
                    _chip(
                      categoryName(s, c),
                      _category == c,
                      () => setState(() {
                        _category = c;
                        _favorites = false;
                      }),
                    ),
                ],
              ),
            ),
            if (_category == SoundCategory.baby)
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 0),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.volume_down_outlined),
                        const SizedBox(width: 8),
                        Expanded(child: Text(s.babyVolumeNote)),
                      ],
                    ),
                  ),
                ),
              ),
            Expanded(
              child: items.isEmpty
                  ? _EmptyState(
                      searching: _query.isNotEmpty,
                      favorites: _favorites,
                    )
                  : CustomScrollView(
                      slivers: [
                        // Rewarded entry first: visible before any free
                        // limit, never forced, hidden for Pro.
                        const SliverToBoxAdapter(
                          child: RewardedUnlockCard(),
                        ),
                        for (var start = 0;
                            start < items.length;
                            start += 12) ...[
                          SliverPadding(
                            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                            sliver: SliverGrid.builder(
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 3,
                                    mainAxisSpacing: 12,
                                    crossAxisSpacing: 12,
                                    childAspectRatio: 0.86,
                                  ),
                              itemCount: (items.length - start).clamp(0, 12),
                              itemBuilder: (_, i) => _SoundTile(
                                def: items[start + i],
                                mixer: mixer,
                              ),
                            ),
                          ),
                          // One labelled native ad between sound groups;
                          // collapses to nothing until it loads.
                          if (start == 0 || start == 36)
                            const SliverToBoxAdapter(child: NativeAdTile()),
                        ],
                        const SliverToBoxAdapter(
                          child: SizedBox(height: 16),
                        ),
                      ],
                    ),
            ),
          ],
        ),
        ),
      ),
    );
  }

  Widget _chip(String label, bool selected, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 8),
      child: FilterChip(
        label: Text(label),
        selected: selected,
        showCheckmark: false,
        onSelected: (_) => onTap(),
      ),
    );
  }
}

/// Empty state for the grid: search with no hits, or an empty
/// Favorites filter. Both get an icon, a title and a hint.
class _EmptyState extends ConsumerWidget {
  const _EmptyState({required this.searching, required this.favorites});

  final bool searching;
  final bool favorites;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final theme = Theme.of(context);
    final icon = searching
        ? Icons.search_off_outlined
        : (favorites ? Icons.star_outline : Icons.music_off_outlined);
    final title = searching
        ? s.noSearchResults
        : (favorites ? s.noFavoritesTitle : s.noSearchResults);
    final hint = favorites && !searching ? s.noFavorites : null;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 44, color: theme.colorScheme.onSurfaceVariant),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleSmall,
            ),
            if (hint != null) ...[
              const SizedBox(height: 6),
              Text(
                hint,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SoundTile extends ConsumerWidget {
  const _SoundTile({required this.def, required this.mixer});

  final SoundDef def;
  final MixerState mixer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final theme = Theme.of(context);
    final active = mixer.volumes.containsKey(def.id);
    final preparing = mixer.preparing.contains(def.id);
    final fav = ref.watch(appProvider).favoriteSounds.contains(def.id);
    final locked = !ref.watch(proProvider).soundUnlocked(def.id);

    return Card(
      color: active ? def.color.withValues(alpha: 0.22) : theme.cardTheme.color,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: active
            ? BorderSide(color: def.color, width: 1.6)
            : BorderSide.none,
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          final pro = ref.read(proProvider);
          if (!pro.soundUnlocked(def.id)) {
            // Locked sound: a clear subscription prompt, not a passing toast.
            showPaywall(context, reason: PaywallReason.sound);
            return;
          }
          final m = ref.read(mixerProvider.notifier);
          // Free plan plays one sound at a time: a new tap replaces it.
          if (pro.gated && !active && mixer.volumes.isNotEmpty) {
            m.stopAll().then((_) => m.toggleSound(def.id));
            return;
          }
          m.toggleSound(def.id);
        },
        onLongPress: () =>
            ref.read(appProvider.notifier).toggleFavoriteSound(def.id),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (preparing)
                SizedBox(
                  width: 28,
                  height: 28,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.4,
                    color: def.color,
                  ),
                )
              else if (active)
                _PlayingBars(color: def.color)
              else if (locked)
                Icon(
                  Icons.lock_outline,
                  size: 30,
                  color: theme.colorScheme.onSurfaceVariant,
                )
              else
                Icon(def.icon, size: 30, color: def.color),
              const SizedBox(height: 10),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '${fav ? '★ ' : ''}${def.nameOf(s)}',
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: active ? FontWeight.w800 : FontWeight.w500,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                preparing
                    ? s.preparing
                    : (active
                          ? '${(mixer.volumes[def.id]! * 100).round()}%'
                          : (locked ? s.proBadge : s.tapToPlay)),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Simple animated equalizer bars for the active state.
class _PlayingBars extends StatefulWidget {
  const _PlayingBars({required this.color});
  final Color color;

  @override
  State<_PlayingBars> createState() => _PlayingBarsState();
}

class _PlayingBarsState extends State<_PlayingBars>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (_, _) => SizedBox(
        height: 30,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (var i = 0; i < 3; i++)
              Container(
                width: 5,
                height:
                    10 +
                    18 * (0.5 + 0.5 * (i.isEven ? _c.value : 1 - _c.value)),
                margin: const EdgeInsets.symmetric(horizontal: 2),
                decoration: BoxDecoration(
                  color: widget.color,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
