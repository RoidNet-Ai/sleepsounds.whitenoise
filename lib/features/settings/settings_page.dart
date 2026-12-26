import 'dart:io';

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/audio/audio_engine.dart';
import '../../core/config/app_config.dart';
import '../../core/ads/ad_service.dart';
import '../../core/l10n/strings.dart';
import '../../core/pro/pro_store.dart';
import '../paywall/paywall_page.dart';
import '../../core/reminder/bedtime_reminder.dart';
import '../../core/reminder/wake_alarm.dart';
import '../../core/stats/sleep_stats.dart';
import '../../core/store/app_store.dart';
import '../../core/theme/app_theme.dart';

import '../../core/widgets/roidnet_settings_section.dart';
import 'package:clock/clock.dart';
import '../../../core/format.dart';
class SettingsPage extends ConsumerWidget {
  static int _versionTaps = 0;

  /// Seven taps on the version line open the AdMob Ad Inspector (testing).
  static void _versionTap() {
    if (++_versionTaps >= 7) {
      _versionTaps = 0;
      AdService.openAdInspector();
    }
  }

  const SettingsPage({super.key});

  Future<void> _open(String url) async {
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }

  Future<void> _setReminder(
    BuildContext context,
    WidgetRef ref,
    Strings s,
    AppState app,
    bool on,
  ) async {
    final store = ref.read(appProvider.notifier);
    if (!on) {
      await BedtimeReminder.cancel();
      await store.setReminderMinutes(null);
      return;
    }
    final initial = app.reminderMinutes ?? 22 * 60 + 30;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: initial ~/ 60, minute: initial % 60),
    );
    if (picked == null) return;
    final allowed = await BedtimeReminder.requestPermission();
    if (!allowed) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(s.reminderDenied)));
      }
      return;
    }
    final minutes = picked.hour * 60 + picked.minute;
    await BedtimeReminder.schedule(
      minutes,
      title: s.reminderTitle,
      body: s.reminderBody,
      s: s,
    );
    await store.setReminderMinutes(minutes);
  }

  Future<void> _setAlarm(
    BuildContext context,
    WidgetRef ref,
    Strings s,
    int? current,
    bool on,
  ) async {
    final ctl = ref.read(alarmProvider.notifier);
    if (!on) {
      await BedtimeReminder.cancelAlarm();
      await ctl.set(null);
      return;
    }
    final pro = ref.read(proProvider);
    if (!pro.fullyUnlocked) {
      showPaywall(context);
      return;
    }
    final initial = current ?? 7 * 60;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: initial ~/ 60, minute: initial % 60),
    );
    if (picked == null) return;
    final allowed = await BedtimeReminder.requestPermission();
    if (!allowed) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(s.reminderDenied)));
      }
      return;
    }
    final minutes = picked.hour * 60 + picked.minute;
    await BedtimeReminder.scheduleAlarm(
      minutes,
      title: s.alarmTitle,
      body: s.alarmBody,
      s: s,
    );
    await ctl.set(minutes);
  }

  Widget _statsCard(
    BuildContext context,
    WidgetRef ref,
    Strings s,
    ThemeData theme,
  ) {
    final log = ref.watch(sleepStatsProvider);
    final week = SleepLog(log).week(clock.now());
    final total = week.fold<int>(0, (a, e) => a + e.$2);
    final nights = week.where((e) => e.$2 >= 60).length;
    final maxSec = week.fold<int>(1, (a, e) => e.$2 > a ? e.$2 : a);
    final locale = Localizations.localeOf(context).languageCode;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: total < 60
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(s.statsEmpty, style: theme.textTheme.bodyMedium),
                  const SizedBox(height: 8),
                  Text(s.statsLocal, style: theme.textTheme.bodySmall),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(s.statsWeek, style: theme.textTheme.labelLarge),
                  const SizedBox(height: 2),
                  Text(
                    s.statsDuration(total ~/ 60),
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 84,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        for (final e in week)
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Container(
                                  height: 4 + 56.0 * e.$2 / maxSec,
                                  margin: const EdgeInsets.symmetric(
                                    horizontal: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: e.$2 > 0
                                        ? theme.colorScheme.primary
                                        : theme
                                              .colorScheme
                                              .surfaceContainerHighest,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  formatSkeleton(e.$1, locale, 'E'),
                                  style: theme.textTheme.labelSmall,
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '${s.statsNights}: $nights',
                    style: theme.textTheme.bodyMedium,
                  ),
                  Text(
                    '${s.statsAvg}: ${s.statsDuration(nights == 0 ? 0 : total ~/ 60 ~/ nights)}',
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 6),
                  Text(s.statsLocal, style: theme.textTheme.bodySmall),
                ],
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final alarm = ref.watch(alarmProvider);
    final theme = Theme.of(context);
    final app = ref.watch(appProvider);
    final store = ref.read(appProvider.notifier);
    final pro = ref.watch(proProvider);

    return Scaffold(
      appBar: AppBar(title: Text(s.settingsTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 24),
          children: [
            ...[
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.nights_stay),
                      title: Text(
                        pro.isPro ? s.proActiveTitle : s.proName,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(
                        pro.isPro ? s.proActiveBody : s.proTagline,
                      ),
                      trailing: pro.isPro
                          ? null
                          : FilledButton(
                              onPressed: () => showPaywall(context),
                              child: Text(s.goPro),
                            ),
                      onTap: pro.isPro ? null : () => showPaywall(context),
                    ),
                    if (pro.isPro) ...[
                      const Divider(height: 1, indent: 16, endIndent: 16),
                      ListTile(
                        leading: const Icon(Icons.manage_accounts_outlined),
                        title: Text(s.manageSubscription),
                        onTap: () => _open(
                          Platform.isIOS
                              ? 'https://apps.apple.com/account/subscriptions'
                              : 'https://play.google.com/store/account/subscriptions',
                        ),
                      ),
                    ],
                    const Divider(height: 1, indent: 16, endIndent: 16),
                    ListTile(
                      leading: const Icon(Icons.restore),
                      title: Text(s.restorePurchases),
                      onTap: () async {
                        final messenger = ScaffoldMessenger.of(context);
                        try {
                          final ok = await ref
                              .read(proProvider.notifier)
                              .restore();
                          messenger
                            ..clearSnackBars()
                            ..showSnackBar(
                              SnackBar(
                                content: Text(
                                  ok ? s.restoredOk : s.restoreNone,
                                ),
                              ),
                            );
                        } catch (_) {
                          messenger
                            ..clearSnackBars()
                            ..showSnackBar(
                              SnackBar(content: Text(s.purchaseFailed)),
                            );
                        }
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
            ],
            _header(theme, s.statsTitle),
            _statsCard(context, ref, s, theme),
            _header(theme, s.generalSection),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.language),
                    title: Text(s.languageLabel),
                    trailing: DropdownButton<String>(
                      value:
                          app.languageCode == 'system' ||
                              kLanguages.any((l) => l.$1 == app.languageCode)
                          ? app.languageCode
                          : 'system',
                      underline: const SizedBox.shrink(),
                      items: [
                        DropdownMenuItem(
                          value: 'system',
                          child: Text(s.themeSystem),
                        ),
                        for (final l in kLanguages)
                          DropdownMenuItem(value: l.$1, child: Text(l.$2)),
                      ],
                      onChanged: (v) {
                        if (v != null) store.setLanguageCode(v);
                      },
                    ),
                  ),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  ListTile(
                    leading: const Icon(Icons.brightness_6_outlined),
                    title: Text(s.themeLabel),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: SegmentedButton<String>(
                        showSelectedIcon: false,
                        segments: [
                          ButtonSegment(
                            value: 'system',
                            label: Text(s.themeSystem),
                          ),
                          ButtonSegment(
                            value: 'light',
                            label: Text(s.themeLight),
                          ),
                          ButtonSegment(
                            value: 'dark',
                            label: Text(s.themeDark),
                          ),
                        ],
                        selected: {app.themeCode},
                        onSelectionChanged: (v) => store.setThemeCode(v.first),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            _header(theme, s.timerSection),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.hourglass_bottom),
                    title: Text(s.fadeDuration),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: SegmentedButton<int>(
                        segments: [
                          ButtonSegment(
                            value: 30,
                            label: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(s.fadeShort, maxLines: 1),
                            ),
                          ),
                          ButtonSegment(
                            value: 120,
                            label: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(s.fadeMedium, maxLines: 1),
                            ),
                          ),
                          ButtonSegment(
                            value: 300,
                            label: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(s.fadeLong, maxLines: 1),
                            ),
                          ),
                        ],
                        selected: {app.fadeSeconds},
                        onSelectionChanged: (v) =>
                            store.setFadeSeconds(v.first),
                      ),
                    ),
                  ),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  ListTile(
                    leading: const Icon(Icons.alarm_outlined),
                    title: Text(s.bedtimeReminder),
                    subtitle: Text(
                      app.reminderMinutes == null
                          ? s.reminderOff
                          : TimeOfDay(
                              hour: app.reminderMinutes! ~/ 60,
                              minute: app.reminderMinutes! % 60,
                            ).format(context),
                    ),
                    trailing: Switch(
                      value: app.reminderMinutes != null,
                      onChanged: (on) => _setReminder(context, ref, s, app, on),
                    ),
                    onTap: () => _setReminder(context, ref, s, app, true),
                  ),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  ListTile(
                    leading: const Icon(Icons.wb_twilight),
                    title: Text(s.alarmLabel),
                    subtitle: Text(
                      alarm == null
                          ? s.alarmSub
                          : TimeOfDay(
                              hour: alarm ~/ 60,
                              minute: alarm % 60,
                            ).format(context),
                    ),
                    trailing: Switch(
                      value: alarm != null,
                      onChanged: (on) => _setAlarm(context, ref, s, alarm, on),
                    ),
                    onTap: () => _setAlarm(context, ref, s, alarm, true),
                  ),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  ListTile(
                    leading: const Icon(Icons.bedtime_outlined),
                    title: Text(
                      s.keepPlayingNote,
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
            _header(theme, s.aboutSection),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.ios_share),
                    title: Text(s.shareApp),
                    onTap: () {
                      // iPad needs a valid anchor rect for the share sheet.
                      final box = context.findRenderObject() as RenderBox?;
                      final origin = box == null || !box.hasSize
                          ? const Rect.fromLTWH(0, 0, 1, 1)
                          : box.localToGlobal(Offset.zero) & box.size;
                      SharePlus.instance.share(
                        ShareParams(
                          text: '${s.shareText}${Platform.isIOS ? AppConfig.appStoreUrl : AppConfig.playStoreUrl}',
                          subject: s.shareSubject,
                          sharePositionOrigin: origin,
                        ),
                      );
                    },
                  ),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  ListTile(
                    leading: const Icon(Icons.star_outline),
                    title: Text(s.rateApp),
                    onTap: () => _open(Platform.isIOS ? AppConfig.appStoreUrl : AppConfig.playStoreUrl),
                  ),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  ListTile(
                    leading: const Icon(Icons.mail_outline),
                    title: Text(s.feedback),
                    onTap: () => _open(
                      'mailto:${AppConfig.supportEmail}?subject=${Uri.encodeComponent(s.feedbackSubject)}',
                    ),
                  ),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  ListTile(
                    leading: const Icon(Icons.privacy_tip_outlined),
                    title: Text(s.privacyPolicy),
                    onTap: () => _open(AppConfig.privacyPolicyUrl),
                  ),
                  FutureBuilder<bool>(
                    future: AdService.privacyOptionsRequired,
                    builder: (context, snap) => snap.data == true
                        ? Column(
                            children: [
                              const Divider(
                                height: 1,
                                indent: 16,
                                endIndent: 16,
                              ),
                              ListTile(
                                leading: const Icon(Icons.ads_click),
                                title: Text(s.adPrivacyOptions),
                                onTap: AdService.showPrivacyOptions,
                              ),
                            ],
                          )
                        : const SizedBox.shrink(),
                  ),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  ListTile(
                    leading: const Icon(Icons.description_outlined),
                    title: Text(s.termsOfUse),
                    onTap: () => _open(AppConfig.termsOfUseUrl),
                  ),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  ListTile(
                    leading: const Icon(Icons.apps_outlined),
                    title: Text(s.ourApps),
                    onTap: () => _open(AppConfig.ourAppsUrl),
                  ),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  ListTile(
                    leading: const Icon(Icons.info_outline),
                    title: Text(s.aboutApp),
                    onTap: () => _showAbout(context, s),
                  ),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  ListTile(
                    leading: const Icon(Icons.library_music_outlined),
                    title: Text(s.soundCredits),
                    onTap: () => _showCredits(context, s),
                  ),
                ],
              ),
            ),
            _header(theme, ''),
            Card(
              child: ListTile(
                leading: const Icon(
                  Icons.delete_outline,
                  color: AppColors.accent,
                ),
                title: Text(s.resetApp),
                onTap: () => _confirmReset(context, ref, store, s),
              ),
            ),
            const SizedBox(height: 16),
            FutureBuilder<PackageInfo>(
              future: PackageInfo.fromPlatform(),
              builder: (context, snap) => Padding(
                padding: const EdgeInsets.all(16),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _versionTap,
                  child: Text(
                    '${s.version} ${snap.data?.version ?? ''} · ${AppConfig.developerName}',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            ),
          const SizedBox(height: 12),
          RoidnetSettingsSection(skip: {'apps', 'feedback', 'privacy', 'share', 'terms'}),
        ],
        ),
      ),
    );
  }

  Widget _header(ThemeData theme, String label) {
    if (label.isEmpty) return const SizedBox(height: 20);
    return Padding(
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
  }


  Future<void> _showCredits(BuildContext context, Strings s) async {
    final credits =
        await rootBundle.loadString('assets/sounds/CREDITS.md');
    if (!context.mounted) return;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.7,
        maxChildSize: 0.95,
        builder: (ctx, ctrl) => Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(24, 0, 24, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                s.soundCredits,
                style: Theme.of(ctx).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: SingleChildScrollView(
                  controller: ctrl,
                  child: Text(credits),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAbout(BuildContext context, Strings s) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(24, 0, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              s.aboutApp,
              style: Theme.of(ctx).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            Text(s.aboutBody),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmReset(
    BuildContext context,
    WidgetRef ref,
    AppStore store,
    Strings s,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.resetApp),
        content: Text(s.resetConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(s.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(s.reset),
          ),
        ],
      ),
    );
    if (ok == true) {
      await ref.read(mixerProvider.notifier).stopAll();
      await store.resetAll();
    }
  }
}
