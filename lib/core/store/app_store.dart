import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:clock/clock.dart';

final prefsProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('override in main');
});

/// A named, saved combination of sounds and volumes.
class SavedMix {
  const SavedMix({
    required this.id,
    required this.name,
    required this.volumes,
    required this.createdAt,
    this.curated = false,
  });

  final String id;
  final String name;

  /// soundId -> volume 0..1
  final Map<String, double> volumes;
  final DateTime createdAt;
  final bool curated;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'volumes': volumes,
    'createdAt': createdAt.toIso8601String(),
  };

  factory SavedMix.fromJson(Map<String, dynamic> j) => SavedMix(
    id: j['id'] as String,
    name: j['name'] as String,
    volumes: (j['volumes'] as Map<String, dynamic>).map(
      (k, v) => MapEntry(k, (v as num).toDouble()),
    ),
    createdAt:
        DateTime.tryParse(j['createdAt'] as String? ?? '') ??
        DateTime.fromMillisecondsSinceEpoch(0),
  );
}

/// Curated starter mixes (ids resolved against the catalog at play time).
List<SavedMix> curatedMixes() => [
  SavedMix(
    id: 'curated_rainy_night',
    name: 'Rainy Night',
    volumes: const {'rain': 0.8, 'thunderstorm': 0.35, 'brown_noise': 0.25},
    createdAt: DateTime.fromMillisecondsSinceEpoch(0),
    curated: true,
  ),
  SavedMix(
    id: 'curated_deep_sleep',
    name: 'Deep Sleep',
    volumes: const {'brown_noise': 0.7, 'ocean': 0.4},
    createdAt: DateTime.fromMillisecondsSinceEpoch(0),
    curated: true,
  ),
  SavedMix(
    id: 'curated_cozy_cabin',
    name: 'Cozy Cabin',
    volumes: const {'fireplace': 0.75, 'wind': 0.3, 'crickets': 0.2},
    createdAt: DateTime.fromMillisecondsSinceEpoch(0),
    curated: true,
  ),
  SavedMix(
    id: 'curated_baby_calm',
    name: 'Baby Calm',
    volumes: const {'heartbeat': 0.55, 'white_noise': 0.35},
    createdAt: DateTime.fromMillisecondsSinceEpoch(0),
    curated: true,
  ),
  SavedMix(
    id: 'curated_night_train',
    name: 'Night Train',
    volumes: const {'train': 0.7, 'rain': 0.25},
    createdAt: DateTime.fromMillisecondsSinceEpoch(0),
    curated: true,
  ),
  SavedMix(
    id: 'curated_forest_rain',
    name: 'Forest Rain',
    volumes: const {
      'rain_leaves': 0.7,
      'crickets': 0.25,
      'wind_chimes': 0.2,
      'brook': 0.3,
    },
    createdAt: DateTime.fromMillisecondsSinceEpoch(0),
    curated: true,
  ),
  SavedMix(
    id: 'curated_distant_storm',
    name: 'Distant Storm',
    volumes: const {'distant_thunder': 0.7, 'rain': 0.3},
    createdAt: DateTime.fromMillisecondsSinceEpoch(0),
    curated: true,
  ),
  SavedMix(
    id: 'curated_focus',
    name: 'Focus',
    volumes: const {'pink_noise': 0.6, 'stream': 0.3},
    createdAt: DateTime.fromMillisecondsSinceEpoch(0),
    curated: true,
  ),
];

class AppState {
  const AppState({
    required this.onboarded,
    required this.languageCode, // 'system' | 'en' | 'ar'
    required this.themeCode, // 'system' | 'light' | 'dark'
    required this.fadeSeconds, // 30 | 120 | 300
    required this.savedMixes,
    this.favoriteSounds = const [],
    this.favoriteMixes = const [],
    this.reminderMinutes,
    this.goal,
  });

  final bool onboarded;
  final String languageCode;
  final String themeCode;
  final int fadeSeconds;
  final List<SavedMix> savedMixes;
  final List<String> favoriteSounds;
  final List<String> favoriteMixes;

  /// Bedtime reminder as minutes after midnight, null = off.
  final int? reminderMinutes;

  /// Onboarding sleep goal: fall_asleep | stay_asleep | block_noise | baby | focus.
  final String? goal;

  static const initial = AppState(
    onboarded: false,
    languageCode: 'system',
    themeCode: 'system',
    fadeSeconds: 120,
    savedMixes: [],
  );

  AppState copyWith({
    bool? onboarded,
    String? languageCode,
    String? themeCode,
    int? fadeSeconds,
    List<SavedMix>? savedMixes,
    List<String>? favoriteSounds,
    List<String>? favoriteMixes,
    int? Function()? reminderMinutes,
    String? goal,
  }) => AppState(
    onboarded: onboarded ?? this.onboarded,
    languageCode: languageCode ?? this.languageCode,
    themeCode: themeCode ?? this.themeCode,
    fadeSeconds: fadeSeconds ?? this.fadeSeconds,
    savedMixes: savedMixes ?? this.savedMixes,
    favoriteSounds: favoriteSounds ?? this.favoriteSounds,
    favoriteMixes: favoriteMixes ?? this.favoriteMixes,
    reminderMinutes: reminderMinutes != null
        ? reminderMinutes()
        : this.reminderMinutes,
    goal: goal ?? this.goal,
  );
}

class AppStore extends Notifier<AppState> {
  static const _kOnboarded = 'onboarded';
  static const _kLanguage = 'languageCode';
  static const _kTheme = 'themeCode';
  static const _kFade = 'fadeSeconds';
  static const _kMixes = 'savedMixes';
  static const _kFavSounds = 'favoriteSounds';
  static const _kFavMixes = 'favoriteMixes';
  static const _kReminder = 'reminderMinutes';
  static const _kGoal = 'sleep_goal';

  SharedPreferences get _prefs => ref.read(prefsProvider);

  @override
  AppState build() {
    final p = _prefs;
    final mixesRaw = p.getStringList(_kMixes) ?? const [];
    return AppState(
      onboarded: p.getBool(_kOnboarded) ?? false,
      languageCode: p.getString(_kLanguage) ?? 'system',
      themeCode: p.getString(_kTheme) ?? 'system',
      fadeSeconds: p.getInt(_kFade) ?? 120,
      favoriteSounds: p.getStringList(_kFavSounds) ?? const [],
      favoriteMixes: p.getStringList(_kFavMixes) ?? const [],
      reminderMinutes: p.getInt(_kReminder),
      goal: p.getString(_kGoal),
      savedMixes: [
        for (final s in mixesRaw)
          if (jsonDecode(s) is Map<String, dynamic>)
            SavedMix.fromJson(jsonDecode(s) as Map<String, dynamic>),
      ],
    );
  }

  Future<void> setOnboarded() async {
    state = state.copyWith(onboarded: true);
    await _prefs.setBool(_kOnboarded, true);
  }

  Future<void> setGoal(String goal) async {
    state = state.copyWith(goal: goal);
    await _prefs.setString(_kGoal, goal);
  }

  Future<void> setLanguageCode(String code) async {
    state = state.copyWith(languageCode: code);
    await _prefs.setString(_kLanguage, code);
  }

  Future<void> setThemeCode(String code) async {
    state = state.copyWith(themeCode: code);
    await _prefs.setString(_kTheme, code);
  }

  Future<void> setFadeSeconds(int seconds) async {
    state = state.copyWith(fadeSeconds: seconds);
    await _prefs.setInt(_kFade, seconds);
  }

  Future<void> toggleFavoriteSound(String id) async {
    final list = [...state.favoriteSounds];
    list.contains(id) ? list.remove(id) : list.add(id);
    state = state.copyWith(favoriteSounds: list);
    await _prefs.setStringList(_kFavSounds, list);
  }

  Future<void> toggleFavoriteMix(String id) async {
    final list = [...state.favoriteMixes];
    list.contains(id) ? list.remove(id) : list.add(id);
    state = state.copyWith(favoriteMixes: list);
    await _prefs.setStringList(_kFavMixes, list);
  }

  Future<void> setReminderMinutes(int? minutes) async {
    state = state.copyWith(reminderMinutes: () => minutes);
    if (minutes == null) {
      await _prefs.remove(_kReminder);
    } else {
      await _prefs.setInt(_kReminder, minutes);
    }
  }

  Future<void> saveMix(String name, Map<String, double> volumes) async {
    final mix = SavedMix(
      id: 'mix_${clock.now().millisecondsSinceEpoch}',
      name: name,
      volumes: Map.of(volumes),
      createdAt: clock.now(),
    );
    state = state.copyWith(savedMixes: [...state.savedMixes, mix]);
    await _persistMixes();
  }

  /// Renames a saved mix, keeping its sounds and volumes.
  Future<void> renameMix(String id, String name) async {
    state = state.copyWith(
      savedMixes: [
        for (final m in state.savedMixes)
          if (m.id == id)
            SavedMix(
              id: m.id,
              name: name,
              volumes: m.volumes,
              createdAt: m.createdAt,
              curated: m.curated,
            )
          else
            m,
      ],
    );
    await _persistMixes();
  }

  Future<void> deleteMix(String id) async {
    state = state.copyWith(
      savedMixes: state.savedMixes.where((m) => m.id != id).toList(),
    );
    await _persistMixes();
  }

  Future<void> _persistMixes() async {
    await _prefs.setStringList(_kMixes, [
      for (final m in state.savedMixes) jsonEncode(m.toJson()),
    ]);
  }

  Future<void> resetAll() async {
    await _prefs.clear();
    state = AppState.initial.copyWith(onboarded: true);
  }
}

final appProvider = NotifierProvider<AppStore, AppState>(AppStore.new);
