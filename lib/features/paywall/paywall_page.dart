import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/config/app_config.dart';
import '../../core/l10n/strings.dart';
import '../../core/pro/pro_store.dart';
import '../../core/reminder/bedtime_reminder.dart';
import '../../core/theme/app_theme.dart';
import '../../../core/format.dart';

/// Why the paywall opened. Drives the one-line context banner.
enum PaywallReason { onboarding, sound, mixer, timer, session, settings }

class PaywallArgs {
  const PaywallArgs({
    this.reason = PaywallReason.settings,
    this.welcome = false,
  });
  final PaywallReason reason;
  final bool welcome;
}

/// Opens the full-screen paywall (always has a visible close button).
void showPaywall(
  BuildContext context, {
  PaywallReason reason = PaywallReason.settings,
}) {
  context.push('/paywall', extra: PaywallArgs(reason: reason));
}

class PaywallPage extends ConsumerStatefulWidget {
  const PaywallPage({super.key, required this.args});
  final PaywallArgs args;

  @override
  ConsumerState<PaywallPage> createState() => _PaywallPageState();
}

class _PaywallPageState extends ConsumerState<PaywallPage> {
  ProKind _selected = ProKind.yearly;

  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(proProvider.notifier).loadOffers());
  }

  void _close() {
    final pro = ref.read(proProvider.notifier);
    // First time the regular paywall is closed: show the welcome offer once.
    if (!widget.args.welcome && pro.welcomeAvailable) {
      pro.markWelcomeShown();
      context.pushReplacement(
        '/paywall',
        extra: PaywallArgs(reason: widget.args.reason, welcome: true),
      );
      return;
    }
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/sounds');
    }
  }

  // Latin digits (0-9) in every language: format with the 'en' locale so
  // Arabic never renders Arabic-Indic digits in prices.
  String _money(double v, String code, String lang) =>
      formatSimpleCurrency(v, 'en', code);

  String _reason(Strings s) => switch (widget.args.reason) {
    PaywallReason.sound => s.reasonSound,
    PaywallReason.mixer => s.reasonMixer,
    PaywallReason.timer => s.reasonTimer,
    PaywallReason.session => s.reasonSession,
    _ => '',
  };

  Future<void> _buy(ProOffer offer, Strings s) async {
    final pro = ref.read(proProvider.notifier);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final r = await pro.buy(offer);
      if (r == true) {
        if (offer.trialDays != null && offer.trialDays! > 1) {
          if (await BedtimeReminder.requestPermission()) {
            await BedtimeReminder.scheduleOnce(
              Duration(days: offer.trialDays! - 1),
              title: s.trialReminderTitle,
              body: s.trialReminderBody,
              s: s,
            );
          }
        }
        if (mounted) _closeAfterPurchase();
      }
    } catch (_) {
      messenger
        ..clearSnackBars()
        ..showSnackBar(SnackBar(content: Text(s.purchaseFailed)));
    }
  }

  void _closeAfterPurchase() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/sounds');
    }
  }

  Future<void> _restore(Strings s) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final ok = await ref.read(proProvider.notifier).restore();
      messenger
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(content: Text(ok ? s.restoredOk : s.restoreNone)),
        );
      if (ok && mounted) _closeAfterPurchase();
    } catch (_) {
      messenger
        ..clearSnackBars()
        ..showSnackBar(SnackBar(content: Text(s.purchaseFailed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final pro = ref.watch(proProvider);
    final lang = Localizations.localeOf(context).languageCode;
    final welcome = widget.args.welcome;
    final theme = Theme.of(context);
    final offers = welcome ? pro.welcomeOffers : pro.offers;
    ProOffer? byKind(ProKind k) {
      for (final o in offers) {
        if (o.kind == k) return o;
      }
      return null;
    }

    final regularYearly = () {
      for (final o in pro.offers) {
        if (o.kind == ProKind.yearly) return o;
      }
      return null;
    }();
    final weekly = () {
      for (final o in pro.offers) {
        if (o.kind == ProKind.weekly) return o;
      }
      return null;
    }();

    // Order: yearly first and highlighted, weekly as the low-price decoy,
    // monthly, lifetime as the high anchor.
    const order = [
      ProKind.yearly,
      ProKind.weekly,
      ProKind.monthly,
      ProKind.lifetime,
    ];
    final plans = [
      for (final k in order)
        if (byKind(k) != null) byKind(k)!,
    ];
    if (plans.isNotEmpty && !plans.any((p) => p.kind == _selected)) {
      _selected = plans.first.kind;
    }
    final selected = plans.isEmpty
        ? null
        : plans.firstWhere(
            (p) => p.kind == _selected,
            orElse: () => plans.first,
          );

    int? savePct(ProOffer yearly) {
      if (welcome && regularYearly != null && regularYearly.price > 0) {
        return ((1 - yearly.price / regularYearly.price) * 100).round();
      }
      if (weekly != null && weekly.price > 0 && yearly.price > 0) {
        final p = ((1 - yearly.price / (weekly.price * 52)) * 100).round();
        return p > 0 ? p : null;
      }
      return null;
    }

    Widget card(ProOffer o) {
      final isSel = selected?.kind == o.kind;
      final isYearly = o.kind == ProKind.yearly;
      final name = switch (o.kind) {
        ProKind.weekly => s.planWeekly,
        ProKind.monthly => s.planMonthly,
        ProKind.yearly => s.planYearly,
        ProKind.lifetime => s.planLifetime,
      };
      final price = switch (o.kind) {
        ProKind.weekly => s.perWeekLabel(o.priceString),
        ProKind.monthly => s.perMonthLabel(o.priceString),
        ProKind.yearly => s.perYearLabel(o.priceString),
        ProKind.lifetime => o.priceString,
      };
      String? sub;
      if (isYearly && o.price > 0) {
        sub = s.equivWeek(_money(o.price / 52, o.currencyCode, lang));
      } else if (o.kind == ProKind.lifetime) {
        sub = s.oneTimePayment;
      }
      final pct = isYearly ? savePct(o) : null;
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Semantics(
          button: true,
          selected: isSel,
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => setState(() => _selected = o.kind),
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: 16,
                vertical: isYearly ? 14 : 10,
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                color: isSel
                    ? AppColors.accent.withValues(alpha: 0.16)
                    : Colors.white.withValues(alpha: 0.06),
                border: Border.all(
                  color: isSel ? AppColors.accent : const Color(0xFF8E97C0),
                  width: isSel ? 2.4 : 1,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    isSel ? Icons.radio_button_checked : Icons.radio_button_off,
                    color: isSel ? AppColors.accent : const Color(0xFFB8C0DE),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 8,
                          children: [
                            Text(
                              name,
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            if (isYearly)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.accent,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  pct != null && pct > 0
                                      ? s.saveBadge(pct)
                                      : s.bestValue,
                                  style: const TextStyle(
                                    color: AppColors.nightTop,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        if (sub != null)
                          Text(
                            sub,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: AppColors.onNightBody,
                            ),
                          ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        price,
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      if (welcome && isYearly && regularYearly != null)
                        Text(
                          regularYearly.priceString,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppColors.onNightBody,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final benefits = [
      s.proBenefitSounds,
      s.proBenefitMixer,
      s.proBenefitTimer,
      s.proBenefitAds,
    ];
    final trialDays = selected?.kind == ProKind.yearly
        ? selected?.trialDays
        : null;
    final cta = selected == null
        ? s.ctaContinue
        : trialDays != null
        ? s.ctaTrial(trialDays)
        : (welcome ? s.offerCta : s.ctaContinue);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.nightTop, AppColors.nightBottom],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Align(
                alignment: AlignmentDirectional.topStart,
                child: IconButton(
                  tooltip: s.closeLabel,
                  iconSize: 28,
                  constraints: const BoxConstraints(
                    minWidth: 48,
                    minHeight: 48,
                  ),
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: pro.busy ? null : _close,
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
                  children: [
                    Icon(Icons.nights_stay, size: 34, color: AppColors.moon),
                    const SizedBox(height: 10),
                    Text(
                      welcome ? s.offerTitle : s.proName,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      welcome && selected != null && savePct(selected) != null
                          ? s.offerBody(savePct(selected)!)
                          : (_reason(s).isNotEmpty ? _reason(s) : s.proTagline),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: AppColors.onNightBody,
                      ),
                    ),
                    const SizedBox(height: 12),
                    for (final b in benefits)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.check_circle,
                              color: AppColors.accent,
                              size: 22,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                b,
                                style: theme.textTheme.bodyLarge?.copyWith(
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 12),
                    if (pro.loading)
                      const Padding(
                        padding: EdgeInsets.all(24),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else if (plans.isEmpty)
                      Column(
                        children: [
                          Text(
                            s.offersUnavailable,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: AppColors.onNightBody,
                            ),
                          ),
                          TextButton(
                            onPressed: ref
                                .read(proProvider.notifier)
                                .loadOffers,
                            child: Text(s.tryAgain),
                          ),
                        ],
                      )
                    else
                      for (final o in plans) card(o),
                    const SizedBox(height: 4),
                    if (welcome && regularYearly != null)
                      Text(
                        s.welcomeRenewLine(regularYearly.priceString),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.white,
                          fontSize: 12,
                        ),
                      ),
                    const SizedBox(height: 4),
                    Text(
                      s.autoRenewNote,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.onNightBody,
                        fontSize: 11,
                      ),
                    ),
                    Wrap(
                      alignment: WrapAlignment.center,
                      children: [
                        TextButton(
                          onPressed: pro.busy ? null : () => _restore(s),
                          child: Text(s.restorePurchases),
                        ),
                        TextButton(
                          onPressed: () => launchUrl(
                            Uri.parse(AppConfig.termsOfUseUrl),
                            mode: LaunchMode.externalApplication,
                          ),
                          child: Text(s.termsOfUse),
                        ),
                        TextButton(
                          onPressed: () => launchUrl(
                            Uri.parse(AppConfig.privacyPolicyUrl),
                            mode: LaunchMode.externalApplication,
                          ),
                          child: Text(s.privacyPolicy),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
                child: Column(
                  children: [
                    if (trialDays != null && selected != null) ...[
                      Text(
                        s.trialLine(trialDays, selected.priceString),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        s.trialReminder,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: AppColors.onNightBody,
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.accent,
                          foregroundColor: AppColors.nightTop,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        onPressed: selected == null || pro.busy
                            ? null
                            : () => _buy(selected, s),
                        child: pro.busy
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.4,
                                ),
                              )
                            : Text(
                                cta,
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                      ),
                    ),
                    if (welcome)
                      TextButton(
                        onPressed: pro.busy ? null : _close,
                        child: Text(s.offerDismiss),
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
}
