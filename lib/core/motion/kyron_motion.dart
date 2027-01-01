import 'package:flutter/material.dart';

/// Shared motion language for KYRON: consistent timing, curves and touch feedback.
abstract final class KyronMotion {
  static const Duration instant = Duration(milliseconds: 100);
  static const Duration fast = Duration(milliseconds: 180);
  static const Duration standard = Duration(milliseconds: 280);
  static const Duration deliberate = Duration(milliseconds: 420);
  static const Duration entrance = Duration(milliseconds: 560);

  static const Curve enterCurve = Curves.easeOutCubic;
  static const Curve exitCurve = Curves.easeInCubic;
  static const Curve emphasizedCurve = Curves.easeInOutCubic;
  static const Curve springCurve = Curves.easeOutBack;

  /// Respects Android's system-level reduced-animation preference.
  static Duration duration(BuildContext context, Duration preferred) {
    return MediaQuery.of(context).disableAnimations ? Duration.zero : preferred;
  }
}

/// Consistent tactile scale feedback for actionable controls.
class MotionPressable extends StatefulWidget {
  const MotionPressable({
    super.key,
    required this.onTap,
    required this.child,
    this.scale = .965,
    this.borderRadius,
    this.enabled = true,
  });

  final VoidCallback onTap;
  final Widget child;
  final double scale;
  final BorderRadius? borderRadius;
  final bool enabled;

  @override
  State<MotionPressable> createState() => _MotionPressableState();
}

class _MotionPressableState extends State<MotionPressable> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (!mounted || _pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.of(context).disableAnimations;
    return Semantics(
      button: true,
      enabled: widget.enabled,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: widget.enabled && !reduced ? (_) => _setPressed(true) : null,
        onTapUp: widget.enabled && !reduced ? (_) => _setPressed(false) : null,
        onTapCancel: () => _setPressed(false),
        onTap: widget.enabled ? widget.onTap : null,
        child: AnimatedScale(
          scale: _pressed && !reduced ? widget.scale : 1,
          duration: KyronMotion.duration(context, KyronMotion.instant),
          curve: KyronMotion.enterCurve,
          child: widget.child,
        ),
      ),
    );
  }
}
