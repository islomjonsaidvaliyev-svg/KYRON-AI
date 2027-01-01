import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/kyron_colors.dart';

enum CoreOrbMode {
  idle,
  listening,
  thinking,
  responding,
}

extension on CoreOrbMode {
  Duration get cycleDuration => switch (this) {
        CoreOrbMode.idle => const Duration(seconds: 9),
        CoreOrbMode.listening => const Duration(seconds: 3),
        CoreOrbMode.thinking => const Duration(seconds: 4),
        CoreOrbMode.responding => const Duration(seconds: 5),
      };

  String get semanticsLabel => switch (this) {
        CoreOrbMode.idle => 'KYRON core, kutish holati',
        CoreOrbMode.listening => 'KYRON core, tinglamoqda',
        CoreOrbMode.thinking => 'KYRON core, ishlamoqda',
        CoreOrbMode.responding => 'KYRON core, javob bermoqda',
      };
}

/// A state-driven orb. Connect [mode] to real voice and task state when those
/// services are available; the visual must never imply a fake live connection.
class KyronCoreOrb extends StatefulWidget {
  const KyronCoreOrb({
    super.key,
    this.mode = CoreOrbMode.idle,
    this.size = 148,
  });

  final CoreOrbMode mode;
  final double size;

  @override
  State<KyronCoreOrb> createState() => _KyronCoreOrbState();
}

class _KyronCoreOrbState extends State<KyronCoreOrb>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.mode.cycleDuration,
  )..repeat();

  @override
  void didUpdateWidget(covariant KyronCoreOrb oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.mode != widget.mode) {
      _controller
        ..duration = widget.mode.cycleDuration
        ..repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reducedMotion = MediaQuery.of(context).disableAnimations;
    return Semantics(
      label: widget.mode.semanticsLabel,
      child: SizedBox(
        width: widget.size,
        height: widget.size,
        child: RepaintBoundary(
          child: TickerMode(
            enabled: !reducedMotion,
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) => CustomPaint(
                painter: _CoreOrbPainter(
                  phase: reducedMotion ? 0 : _controller.value,
                  mode: widget.mode,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CoreOrbPainter extends CustomPainter {
  const _CoreOrbPainter({required this.phase, required this.mode});

  final double phase;
  final CoreOrbMode mode;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final pulseStrength = switch (mode) {
      CoreOrbMode.idle => .045,
      CoreOrbMode.listening => .095,
      CoreOrbMode.thinking => .075,
      CoreOrbMode.responding => .065,
    };
    final pulse = 1 + pulseStrength * math.sin(phase * math.pi * 2);
    final speed = switch (mode) {
      CoreOrbMode.idle => 1.0,
      CoreOrbMode.listening => 1.8,
      CoreOrbMode.thinking => 1.35,
      CoreOrbMode.responding => 1.55,
    };
    final radius = size.shortestSide * .255;

    final glow = Paint()
      ..shader = RadialGradient(
        colors: [
          C.violet.withValues(alpha: mode == CoreOrbMode.idle ? .25 : .34),
          C.deep.withValues(alpha: .12),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius * 2.1));
    canvas.drawCircle(center, radius * 2.1, glow);

    for (var i = 0; i < 3; i++) {
      canvas.save();
      canvas.translate(center.dx, center.dy);
      final direction = i.isEven ? 1.0 : -.72;
      canvas.rotate(phase * math.pi * 2 * speed * direction + i * .82);
      final orbit = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = i == 0 ? 1.25 : .85
        ..color = C.violet.withValues(alpha: .25 + i * .09);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset.zero,
          width: radius * (2.8 + i * .42),
          height: radius * (.78 + i * .24),
        ),
        orbit,
      );
      canvas.restore();
    }

    final coreRadius = radius * .82 * pulse;
    final core = Paint()
      ..shader = RadialGradient(
        colors: const [
          Color(0xFFF1E5FF),
          Color(0xFFBE79FF),
          Color(0xFF7928B8),
          Color(0xFF180E22),
        ],
        stops: const [0, .22, .66, 1],
      ).createShader(Rect.fromCircle(center: center, radius: coreRadius));
    canvas.drawCircle(center, coreRadius, core);

    final rim = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.15
      ..color = const Color(0x99D8A8FF);
    canvas.drawCircle(center, coreRadius * 1.08, rim);

    final particlePaint = Paint()..color = const Color(0xFFDDBBFF);
    for (var i = 0; i < 16; i++) {
      final angle = phase * math.pi * 2 * speed + i * math.pi / 8;
      final orbitX = radius * 1.52;
      final orbitY = radius * .82;
      final particle = Offset(
        center.dx + orbitX * math.cos(angle),
        center.dy + orbitY * math.sin(angle),
      );
      canvas.drawCircle(particle, i.isEven ? 1.55 : 1.05, particlePaint);
    }

    final highlight = Paint()
      ..shader = RadialGradient(
        colors: [Colors.white.withValues(alpha: .20), Colors.transparent],
      ).createShader(
        Rect.fromCircle(
          center: center.translate(-coreRadius * .28, -coreRadius * .32),
          radius: coreRadius * .72,
        ),
      );
    canvas.drawCircle(center, coreRadius, highlight);
  }

  @override
  bool shouldRepaint(covariant _CoreOrbPainter oldDelegate) {
    return oldDelegate.phase != phase || oldDelegate.mode != mode;
  }
}
