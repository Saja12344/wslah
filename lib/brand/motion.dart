import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

bool _still(BuildContext context) => MediaQuery.maybeDisableAnimationsOf(context) ?? false;

/// ظهور متدرّج: تلاشي + صعود خفيف، بتأخير حسب الترتيب.
class Reveal extends StatefulWidget {
  final Widget child;
  final int index;
  final int baseDelayMs;
  final double dy;
  const Reveal({super.key, required this.child, this.index = 0, this.baseDelayMs = 60, this.dy = 22});

  @override
  State<Reveal> createState() => _RevealState();
}

class _RevealState extends State<Reveal> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 520));

  @override
  void initState() {
    super.initState();
    final delay = math.min(widget.index * 70, 560) + widget.baseDelayMs;
    Future.delayed(Duration(milliseconds: delay), () {
      if (mounted) _c.forward();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_still(context)) return widget.child;
    return AnimatedBuilder(
      animation: _c,
      child: widget.child,
      builder: (context, child) {
        final t = Curves.easeOutCubic.transform(_c.value);
        return Opacity(
          opacity: t,
          child: Transform.translate(offset: Offset(0, (1 - t) * widget.dy), child: child),
        );
      },
    );
  }
}

/// ظهور بارتداد (للأيقونات والعلامات المهمة).
class Pop extends StatelessWidget {
  final Widget child;
  final int delayMs;
  final Duration duration;
  const Pop({super.key, required this.child, this.delayMs = 0, this.duration = const Duration(milliseconds: 750)});

  @override
  Widget build(BuildContext context) {
    if (_still(context)) return child;
    final total = duration + Duration(milliseconds: delayMs);
    final start = delayMs / total.inMilliseconds;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: total,
      child: child,
      builder: (context, v, child) {
        final t = v <= start ? 0.0 : (v - start) / (1 - start);
        return Opacity(
          opacity: t.clamp(0.0, 1.0),
          child: Transform.scale(scale: Curves.elasticOut.transform(t), child: child),
        );
      },
    );
  }
}

/// ضغط مرن: يصغر العنصر قليلاً عند اللمس.
class Pressable extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double scale;
  const Pressable({super.key, required this.child, this.onTap, this.scale = 0.97});

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;

  void _set(bool v) {
    if (_down != v) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.onTap == null) return widget.child;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _set(true),
      onTapUp: (_) => _set(false),
      onTapCancel: () => _set(false),
      onTap: () {
        HapticFeedback.selectionClick();
        widget.onTap!();
      },
      child: AnimatedScale(
        scale: _down ? widget.scale : 1,
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

/// رقم مبلغ يعدّ تصاعدياً.
class CountUp extends StatelessWidget {
  final double value;
  final String Function(double) format;
  final TextStyle? style;
  const CountUp(this.value, {super.key, required this.format, this.style});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value),
      duration: const Duration(milliseconds: 1100),
      curve: Curves.easeOutCubic,
      builder: (context, v, _) => Text(format(v), style: style),
    );
  }
}

/// حلقة نابضة خلف عنصر (للمرحلة الحالية).
class Pulse extends StatefulWidget {
  final Widget child;
  final Color color;
  final double size;
  const Pulse({super.key, required this.child, required this.color, required this.size});

  @override
  State<Pulse> createState() => _PulseState();
}

class _PulseState extends State<Pulse> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600))
    ..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          AnimatedBuilder(
            animation: _c,
            builder: (context, _) {
              final t = Curves.easeOut.transform(_c.value);
              return Container(
                width: widget.size * (1 + t * 0.8),
                height: widget.size * (1 + t * 0.8),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: widget.color.withValues(alpha: (1 - t) * 0.35),
                ),
              );
            },
          ),
          widget.child,
        ],
      ),
    );
  }
}

/// انتقال الصفحات: صعود + تلاشي، والصفحة السابقة تتراجع قليلاً.
class WslaPageTransitionsBuilder extends PageTransitionsBuilder {
  const WslaPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final inCurve = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic, reverseCurve: Curves.easeInCubic);
    final outCurve = CurvedAnimation(parent: secondaryAnimation, curve: Curves.easeOutCubic);
    return FadeTransition(
      opacity: Tween<double>(begin: 1, end: 0.6).animate(outCurve),
      child: ScaleTransition(
        scale: Tween<double>(begin: 1, end: 0.96).animate(outCurve),
        child: FadeTransition(
          opacity: inCurve,
          child: SlideTransition(
            position: Tween<Offset>(begin: const Offset(0, 0.06), end: Offset.zero).animate(inCurve),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// مسار بتلاشي فقط (من شاشة البداية).
Route<T> fadeRoute<T>(Widget page, {int ms = 600}) => PageRouteBuilder<T>(
  transitionDuration: Duration(milliseconds: ms),
  pageBuilder: (context, a, s) => page,
  transitionsBuilder: (context, a, s, child) => FadeTransition(opacity: a, child: child),
);
