import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';

class ExpressSpring extends Curve {
  const ExpressSpring({
    required this.ratio,
    required this.stiffness,
    required this.seconds,
  });

  final double ratio;
  final double stiffness;
  final double seconds;

  @override
  double transformInternal(double t) {
    final simulation = SpringSimulation(
      SpringDescription.withDampingRatio(
        mass: 1,
        stiffness: stiffness,
        ratio: ratio,
      ),
      0,
      1,
      0,
    );
    return simulation.x(t * seconds);
  }
}

class Express {
  const Express._();

  static const fast = Duration(milliseconds: 160);
  static const quick = Duration(milliseconds: 280);
  static const normal = Duration(milliseconds: 420);
  static const slow = Duration(milliseconds: 680);

  static const bouncy = ExpressSpring(
    ratio: 0.56,
    stiffness: 380,
    seconds: 0.55,
  );
  static const springy = ExpressSpring(
    ratio: 0.68,
    stiffness: 460,
    seconds: 0.42,
  );
  static const emphasized = Cubic(0.2, 0, 0, 1);
  static const settle = Curves.easeOutCubic;

  static const heroRadius = 28.0;
  static const cardRadius = 24.0;
  static const groupEdge = 22.0;
  static const groupJoint = 8.0;
  static const groupGap = 4.0;
}

class ExpressSquish extends StatefulWidget {
  const ExpressSquish({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.scale = 0.965,
    this.haptic = false,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final double scale;
  final bool haptic;

  @override
  State<ExpressSquish> createState() => _ExpressSquishState();
}

class _ExpressSquishState extends State<ExpressSquish> {
  bool _down = false;

  void _setDown(bool value) {
    if (_down != value) setState(() => _down = value);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null || widget.onLongPress != null;
    final noAnim = MediaQuery.disableAnimationsOf(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: enabled ? (_) => _setDown(true) : null,
      onTapUp: enabled ? (_) => _setDown(false) : null,
      onTapCancel: enabled ? () => _setDown(false) : null,
      onTap: widget.onTap == null
          ? null
          : () {
              if (widget.haptic) HapticFeedback.lightImpact();
              widget.onTap!();
            },
      onLongPress: widget.onLongPress,
      child: AnimatedScale(
        scale: (_down && enabled && !noAnim) ? widget.scale : 1,
        duration: _down ? Express.fast : Express.quick,
        curve: _down ? Express.settle : Express.bouncy,
        child: widget.child,
      ),
    );
  }
}

class Entrance extends StatelessWidget {
  const Entrance({
    super.key,
    this.index = 0,
    this.offset = 18,
    required this.child,
  });

  final int index;
  final double offset;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return child;
    }
    final clamped = index.clamp(0, 6);
    final delayMs = clamped * 45;
    const baseMs = 300;
    final totalMs = baseMs + delayMs;
    final start = delayMs / totalMs;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: totalMs),
      curve: Interval(start, 1, curve: Express.settle),
      builder: (context, value, child) {
        return Opacity(
          opacity: value.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, offset * (1 - value)),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}

class AnimatedNumberText extends StatelessWidget {
  const AnimatedNumberText({
    super.key,
    required this.value,
    required this.formatter,
    required this.style,
    this.duration = const Duration(milliseconds: 360),
  });

  final double value;
  final String Function(double v) formatter;
  final TextStyle style;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return Text(formatter(value), style: style);
    }
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: value),
      duration: duration,
      curve: Express.settle,
      builder: (context, animated, _) =>
          Text(formatter(animated), style: style),
    );
  }
}
