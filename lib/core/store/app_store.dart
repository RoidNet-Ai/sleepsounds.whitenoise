import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
        volumes: (j['volumes'] as Map<String, dynamic>)
            .map((k, v) => MapEntry(k, (v as num).toDouble())),
        createdAt: DateTime.tryParse(j['createdAt'] as String? ?? '') ??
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
  });

  final bool onboarded;
  final String languageCode;
  final String themeCode;
  final int fadeSeconds;
  final List<SavedMix> savedMixes;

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
  }) =>
      AppState(
        onboarded: onboarded ?? this.onboarded,
        languageCode: languageCode ?? this.languageCode,
        themeCode: themeCode ?? this.themeCode,
        fadeSeconds: fadeSeconds ?? this.fadeSeconds,
        savedMixes: savedMixes ?? this.savedMixes,
      );
}

class AppStore extends Notifier<AppState> {
  static const _kOnboarded = 'onboarded';
  static const _kLanguage = 'languageCode';
  static const _kTheme = 'themeCode';
  static const _kFade = 'fadeSeconds';
  static const _kMixes = 'savedMixes';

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

  Future<void> saveMix(String name, Map<String, double> volumes) async {
    final mix = SavedMix(
      id: 'mix_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      volumes: Map.of(volumes),
      createdAt: DateTime.now(),
    );
    state = state.copyWith(savedMixes: [...state.savedMixes, mix]);
    await _persistMixes();
  }

  Future<void> deleteMix(String id) async {
    state = state.copyWith(
        savedMixes: state.savedMixes.where((m) => m.id != id).toList());
    await _persistMixes();
  }

  Future<void> _persistMixes() async {
    await _prefs.setStringList(_kMixes,
        [for (final m in state.savedMixes) jsonEncode(m.toJson())]);
  }

  Future<void> resetAll() async {
    await _prefs.clear();
    state = AppState.initial.copyWith(onboarded: true);
  }
}

final appProvider = NotifierProvider<AppStore, AppState>(AppStore.new);
