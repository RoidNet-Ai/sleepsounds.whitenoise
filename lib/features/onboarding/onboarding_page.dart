import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/l10n/strings.dart';
import '../../core/pro/pro_store.dart';
import '../../core/store/app_store.dart';
import '../../core/theme/app_theme.dart';

class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});

  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  final _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    await ref.read(appProvider.notifier).setOnboarded();
    if (!mounted) return;
    // Value first, then the full-screen paywall (it has a visible close).
    context.go(ref.read(proProvider).gated ? '/paywall' : '/sounds');
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final slides = <(IconData, String, String)>[
      (Icons.nights_stay_outlined, s.welcomeTitle, s.welcomeBody),
      (Icons.graphic_eq, s.mixTitle, s.mixBody),
      (Icons.hourglass_bottom, s.timerTitle, s.timerBody),
      (Icons.cloud_off_outlined, s.offlineTitle, s.offlineBody),
    ];
    final total = slides.length + 1;
    final last = _page == total - 1;
    final goal = ref.watch(appProvider).goal;
    final goals = <(String, String, IconData)>[
      ('fall_asleep', s.goalFallAsleep, Icons.bedtime_outlined),
      ('stay_asleep', s.goalStayAsleep, Icons.nightlight_round),
      ('block_noise', s.goalBlockNoise, Icons.volume_off_outlined),
      ('baby', s.goalBaby, Icons.child_care_outlined),
      ('focus', s.goalFocus, Icons.self_improvement_outlined),
    ];
    return Scaffold(
      body: RepaintBoundary(
        child: Container(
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
                  alignment: AlignmentDirectional.topEnd,
                  child: TextButton(onPressed: _finish, child: Text(s.skip)),
                ),
                Expanded(
                  child: PageView.builder(
                    controller: _controller,
                    itemCount: total,
                    onPageChanged: (i) => setState(() => _page = i),
                    itemBuilder: (_, i) {
                      if (i == slides.length) {
                        return ListView(
                          padding: const EdgeInsets.all(28),
                          children: [
                            const SizedBox(height: 12),
                            Text(
                              s.goalTitle,
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.headlineSmall
                                  ?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                  ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              s.goalBody,
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodyLarge
                                  ?.copyWith(color: AppColors.onNightBody),
                            ),
                            const SizedBox(height: 20),
                            for (final g in goals)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(16),
                                  onTap: () => ref
                                      .read(appProvider.notifier)
                                      .setGoal(g.$1),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 16,
                                    ),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(16),
                                      color: goal == g.$1
                                          ? AppColors.accent.withValues(
                                              alpha: 0.18,
                                            )
                                          : Colors.white.withValues(
                                              alpha: 0.06,
                                            ),
                                      border: Border.all(
                                        color: goal == g.$1
                                            ? AppColors.accent
                                            : const Color(0xFF8E97C0),
                                        width: goal == g.$1 ? 2.2 : 1,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(g.$3, color: AppColors.accent),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Text(
                                            g.$2,
                                            style: Theme.of(context)
                                                .textTheme
                                                .titleMedium
                                                ?.copyWith(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                          ),
                                        ),
                                        if (goal == g.$1)
                                          const Icon(
                                            Icons.check_circle,
                                            color: AppColors.accent,
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        );
                      }
                      final (icon, title, body) = slides[i];
                      return LayoutBuilder(
                        builder: (context, constraints) {
                          return SingleChildScrollView(
                            padding: const EdgeInsets.all(32),
                            child: ConstrainedBox(
                              constraints:
                                BoxConstraints(minHeight: constraints.maxHeight - 64),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    width: 132,
                                    height: 132,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: AppColors.accent.withValues(alpha: 0.12),
                                    ),
                                    child: Icon(
                                      icon,
                                      size: 64,
                                      color: AppColors.accent,
                                    ),
                                  ),
                                  const SizedBox(height: 36),
                                  Text(
                                    title,
                                    textAlign: TextAlign.center,
                                    style: Theme.of(context).textTheme.headlineSmall
                                        ?.copyWith(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w800,
                                        ),
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    body,
                                    textAlign: TextAlign.center,
                                    style: Theme.of(context).textTheme.bodyLarge
                                        ?.copyWith(color: AppColors.onNightBody),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < total; i++)
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.all(4),
                        width: i == _page ? 24 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: i == _page
                              ? AppColors.accent
                              : const Color(0xFF8E97C0),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.accent,
                        foregroundColor: AppColors.nightTop,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      onPressed: () {
                        if (last) {
                          _finish();
                        } else {
                          _controller.nextPage(
                            duration: const Duration(milliseconds: 250),
                            curve: Curves.easeOut,
                          );
                        }
                      },
                      child: Text(last ? s.getStarted : s.next),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
