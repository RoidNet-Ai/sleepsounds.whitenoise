import 'dart:async';

import 'package:flutter/services.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/audio/audio_engine.dart';
import '../../core/l10n/strings.dart';
import 'package:clock/clock.dart';

/// Opens the full-screen night clock above the app shell.
Future<void> openNightClock(BuildContext context) {
  return Navigator.of(context, rootNavigator: true).push(
    PageRouteBuilder<void>(
      opaque: true,
      transitionDuration: const Duration(milliseconds: 250),
      pageBuilder: (_, _, _) => const NightClockPage(),
      transitionsBuilder: (_, a, _, child) =>
          FadeTransition(opacity: a, child: child),
    ),
  );
}

/// Dim, low-glare nightstand clock. Shows time and the active sleep timer.
/// Tap anywhere to exit; the slider changes brightness.
class NightClockPage extends ConsumerStatefulWidget {
  const NightClockPage({super.key});

  @override
  ConsumerState<NightClockPage> createState() => _NightClockPageState();
}

class _NightClockPageState extends ConsumerState<NightClockPage> {
  Timer? _tick;
  DateTime _now = clock.now();
  double _brightness = 0.4;

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    WakelockPlus.enable().catchError((_) {});
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = clock.now());
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    WakelockPlus.disable().catchError((_) {});
    super.dispose();
  }

  static String _two(int v) => v.toString().padLeft(2, '0');

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final mixer = ref.watch(mixerProvider);
    // Large digits only need 3:1 on black; hints are fixed at >= 7:1.
    final amber = Color.lerp(
      const Color(0xFF8A632E),
      const Color(0xFFFFC46B),
      _brightness,
    )!;
    const hint = Color(0xFFAAB2D0);
    final left = mixer.timerEndsAt?.difference(_now);
    final timerText = (left != null && !left.isNegative)
        ? '${s.sleepTimer}  ${_two(left.inMinutes)}:${_two(left.inSeconds % 60)}'
        : null;
    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => Navigator.of(context).pop(),
        child: SafeArea(
          child: Column(
            children: [
              const Spacer(flex: 2),
              Directionality(
                textDirection: TextDirection.ltr,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '${_two(_now.hour)}:${_two(_now.minute)}',
                    style: TextStyle(
                      fontFamily: 'Roboto',
                      fontSize: 150,
                      fontWeight: FontWeight.w200,
                      color: amber,
                      height: 1,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              if (timerText != null)
                Text(timerText, style: TextStyle(color: hint, fontSize: 20)),
              const Spacer(flex: 2),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 48),
                child: Row(
                  children: [
                    Icon(Icons.brightness_low, color: hint),
                    Expanded(
                      child: Slider(
                        value: _brightness,
                        min: 0.0,
                        max: 1,
                        onChanged: (v) => setState(() => _brightness = v),
                      ),
                    ),
                    Icon(Icons.brightness_high, color: hint),
                  ],
                ),
              ),
              Text(s.tapToExit, style: TextStyle(color: hint, fontSize: 14)),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
