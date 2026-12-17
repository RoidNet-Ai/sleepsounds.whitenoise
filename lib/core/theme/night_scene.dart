import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'app_theme.dart';

/// Full-screen night scene: animated indigo gradient, twinkling stars, a
/// crescent moon and layered hills. [dim] (0..1) darkens the whole scene;
/// the sounds page raises it as the sleep timer runs out.
class NightScene extends StatefulWidget {
  const NightScene({super.key, this.dim = 0, this.child});

  final double dim;
  final Widget? child;

  @override
  State<NightScene> createState() => _NightSceneState();
}

class _NightSceneState extends State<NightScene>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 8),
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
      builder: (context, child) => CustomPaint(
        painter: _NightPainter(t: _c.value, dim: widget.dim),
        child: child,
      ),
      child: widget.child,
    );
  }
}

class _NightPainter extends CustomPainter {
  _NightPainter({required this.t, required this.dim});

  final double t;
  final double dim;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    // Animated gradient: the midpoint drifts slowly between night and indigo.
    final mid = 0.35 + 0.1 * math.sin(t * math.pi);
    final bg = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: const [AppColors.night, AppColors.indigo],
        stops: [mid, 1.0],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, bg);

    // Stars: deterministic positions, twinkle phase from the animation.
    final starPaint = Paint();
    final rnd = math.Random(7);
    for (var i = 0; i < 60; i++) {
      final x = rnd.nextDouble() * w;
      final y = rnd.nextDouble() * h * 0.55;
      final r = 0.6 + rnd.nextDouble() * 1.4;
      final tw = 0.35 + 0.65 * (0.5 + 0.5 * math.sin(t * 2 * math.pi + i));
      starPaint.color = Colors.white.withValues(alpha: tw * 0.9);
      canvas.drawCircle(Offset(x, y), r, starPaint);
    }

    // Crescent moon, upper right.
    // Below the app-bar zone so the page title never overlaps the moon.
    final moonCenter = Offset(w * 0.82, h * 0.24);
    final moonR = w * 0.09;
    final moon = Paint()..color = AppColors.moonGold;
    canvas.drawCircle(moonCenter, moonR, moon);
    final bite = Paint()..color = AppColors.night.withValues(alpha: 0.92);
    canvas.drawCircle(moonCenter + Offset(moonR * 0.45, -moonR * 0.2),
        moonR * 0.85, bite);

    // Layered hills, darkest at the back.
    _hill(canvas, size, h * 0.78, h * 0.10, AppColors.indigo.withValues(alpha: 0.55), 1.7);
    _hill(canvas, size, h * 0.86, h * 0.08, AppColors.night.withValues(alpha: 0.75), 2.3);
    _hill(canvas, size, h * 0.94, h * 0.07, AppColors.night, 3.1);

    // Timer dimming veil.
    if (dim > 0) {
      canvas.drawRect(
          Offset.zero & size, Paint()..color = Colors.black.withValues(alpha: dim * 0.85));
    }
  }

  void _hill(Canvas canvas, Size size, double base, double amp, Color color,
      double freq) {
    final path = Path()..moveTo(0, size.height);
    for (var x = 0.0; x <= size.width; x += 8) {
      final y = base - amp * math.sin(x / size.width * math.pi * freq);
      path.lineTo(x, y);
    }
    path
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_NightPainter old) => old.t != t || old.dim != dim;
}

/// The big central play orb: moon-gold radial disc with the mix's play/pause
/// state, wrapped in a ring that sweeps down as the sleep timer runs out.
class PlayOrb extends StatelessWidget {
  const PlayOrb({
    super.key,
    required this.playing,
    required this.enabled,
    required this.timerProgress, // 0..1 remaining; null = no timer
    required this.onTap,
  });

  final bool playing;
  final bool enabled;
  final double? timerProgress;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const double size = 148;
    return Semantics(
      button: true,
      enabled: enabled,
      label: playing ? 'Pause' : 'Play',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: enabled ? onTap : null,
        child: SizedBox(
          width: size,
          height: size,
          child: CustomPaint(
            painter: _TimerRingPainter(progress: timerProgress),
            child: Center(
              child: Container(
                width: size - 26,
                height: size - 26,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColors.moonGold,
                      AppColors.moonGold.withValues(alpha: 0.85),
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.moonGold.withValues(alpha: 0.35),
                      blurRadius: 32,
                      spreadRadius: 6,
                    ),
                  ],
                ),
                child: Icon(
                  playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                  size: 56,
                  color: AppColors.night.withValues(alpha: enabled ? 1 : 0.4),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TimerRingPainter extends CustomPainter {
  _TimerRingPainter({required this.progress});

  final double? progress;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2 - 4;
    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..color = AppColors.lilac.withValues(alpha: 0.25);
    canvas.drawCircle(c, r, track);
    final p = progress;
    if (p != null) {
      final arc = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round
        ..color = AppColors.moonGold;
      canvas.drawArc(Rect.fromCircle(center: c, radius: r), -math.pi / 2,
          2 * math.pi * p.clamp(0.0, 1.0), false, arc);
    }
  }

  @override
  bool shouldRepaint(_TimerRingPainter old) => old.progress != progress;
}
