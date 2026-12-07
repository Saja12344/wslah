import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../theme.dart';

/// أشكال هوية وصلة: الخطوط الملتوية العريضة ومشبك الورق (من النمط والشعار).
enum Shape { loop, wave, zigzag, spiral, arc, ring, dot, triangle, paperclip }

/// يرسم الشكل داخل مربع طول ضلعه [s].
Path shapePath(Shape shape, double s) {
  Offset p(double x, double y) => Offset(x * s, y * s);
  final path = Path();
  switch (shape) {
    case Shape.loop:
      // التفافة حرة مثل الموجودة يمين الشعار
      final a = p(0.08, 0.72);
      path.moveTo(a.dx, a.dy);
      _cubic(path, p(0.34, 0.74), p(0.40, 0.16), p(0.62, 0.18));
      _cubic(path, p(0.86, 0.20), p(0.80, 0.66), p(0.56, 0.62));
      _cubic(path, p(0.34, 0.58), p(0.52, 0.30), p(0.92, 0.38));
      break;
    case Shape.wave:
      path.moveTo(s * 0.08, s * 0.55);
      _cubic(path, p(0.18, 0.25), p(0.30, 0.25), p(0.40, 0.50));
      _cubic(path, p(0.50, 0.75), p(0.62, 0.75), p(0.72, 0.50));
      _cubic(path, p(0.80, 0.30), p(0.88, 0.30), p(0.92, 0.42));
      break;
    case Shape.zigzag:
      path.moveTo(s * 0.08, s * 0.66);
      path.lineTo(s * 0.29, s * 0.34);
      path.lineTo(s * 0.50, s * 0.66);
      path.lineTo(s * 0.71, s * 0.34);
      path.lineTo(s * 0.92, s * 0.66);
      break;
    case Shape.spiral:
      const steps = 70;
      for (var i = 0; i <= steps; i++) {
        final t = i / steps;
        final ang = -math.pi / 2 + t * math.pi * 2.6;
        final r = 0.41 - 0.27 * t;
        final pt = p(0.5 + r * math.cos(ang), 0.5 + r * math.sin(ang));
        if (i == 0) {
          path.moveTo(pt.dx, pt.dy);
        } else {
          path.lineTo(pt.dx, pt.dy);
        }
      }
      break;
    case Shape.arc:
      path.addArc(Rect.fromCircle(center: p(0.5, 0.5), radius: s * 0.38), math.pi * 0.15, math.pi * 1.3);
      break;
    case Shape.ring:
      path.addOval(Rect.fromCircle(center: p(0.5, 0.5), radius: s * 0.32));
      break;
    case Shape.dot:
      path.addOval(Rect.fromCircle(center: p(0.5, 0.5), radius: s * 0.32));
      break;
    case Shape.triangle:
      path.moveTo(s * 0.50, s * 0.14);
      path.lineTo(s * 0.86, s * 0.80);
      path.lineTo(s * 0.14, s * 0.80);
      path.close();
      break;
    case Shape.paperclip:
      // مشبك ورق بثلاث طبقات مثل علامة وصلة
      path.moveTo(s * 0.57, s * 0.32);
      path.lineTo(s * 0.57, s * 0.70);
      path.arcTo(Rect.fromCircle(center: p(0.50, 0.70), radius: s * 0.07), 0, math.pi, false);
      path.lineTo(s * 0.43, s * 0.22);
      path.arcTo(Rect.fromCircle(center: p(0.555, 0.22), radius: s * 0.125), math.pi, math.pi, false);
      path.lineTo(s * 0.68, s * 0.76);
      path.arcTo(Rect.fromCircle(center: p(0.50, 0.76), radius: s * 0.18), 0, math.pi, false);
      path.lineTo(s * 0.32, s * 0.36);
      break;
  }
  return path;
}

void _cubic(Path path, Offset c1, Offset c2, Offset end) => path.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, end.dx, end.dy);

double strokeFor(Shape shape) {
  switch (shape) {
    case Shape.paperclip:
      return 0.075;
    case Shape.triangle:
      return 0.09;
    case Shape.ring:
      return 0.12;
    default:
      return 0.13;
  }
}

/// يرسم جزءاً من المسار حسب [progress] (للرسم التدريجي).
Path trimPath(Path source, double progress) {
  if (progress >= 1) return source;
  final metrics = source.computeMetrics().toList();
  final total = metrics.fold<double>(0, (a, m) => a + m.length);
  var remain = total * progress.clamp(0.0, 1.0);
  final out = Path();
  for (final m in metrics) {
    if (remain <= 0) break;
    final len = math.min(remain, m.length);
    out.addPath(m.extractPath(0, len), Offset.zero);
    remain -= len;
  }
  return out;
}

void drawShape(Canvas canvas, Shape shape, double s, Color color, {double progress = 1, double? stroke}) {
  if (shape == Shape.dot) {
    final r = s * 0.30 * Curves.easeOutBack.transform(progress.clamp(0.0, 1.0));
    canvas.drawCircle(Offset(s / 2, s / 2), math.max(0, r), Paint()..color = color);
    return;
  }
  final paint = Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = s * (stroke ?? strokeFor(shape));
  canvas.drawPath(trimPath(shapePath(shape, s), progress), paint);
}

class ShapePainter extends CustomPainter {
  final Shape shape;
  final Color color;
  final double progress;
  final double? stroke;
  ShapePainter(this.shape, this.color, {this.progress = 1, this.stroke});

  @override
  void paint(Canvas canvas, Size size) {
    final s = math.min(size.width, size.height);
    canvas.save();
    canvas.translate((size.width - s) / 2, (size.height - s) / 2);
    drawShape(canvas, shape, s, color, progress: progress, stroke: stroke);
    canvas.restore();
  }

  @override
  bool shouldRepaint(ShapePainter old) =>
      old.progress != progress || old.color != color || old.shape != shape || old.stroke != stroke;
}

/// شكل زخرفي يُرسم تدريجياً ثم يطفو بهدوء.
class Doodle extends StatefulWidget {
  final Shape shape;
  final Color color;
  final double size;
  final double angle;
  final int delayMs;
  final bool float;
  final double? stroke;
  const Doodle(
    this.shape,
    this.color, {
    super.key,
    this.size = 40,
    this.angle = 0,
    this.delayMs = 0,
    this.float = true,
    this.stroke,
  });

  @override
  State<Doodle> createState() => _DoodleState();
}

class _DoodleState extends State<Doodle> with TickerProviderStateMixin {
  static final _rnd = math.Random();
  late final AnimationController _draw = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
  late final AnimationController _float = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: 2600 + _rnd.nextInt(1800)),
  );

  @override
  void initState() {
    super.initState();
    _float.value = _rnd.nextDouble();
    Future.delayed(Duration(milliseconds: widget.delayMs), () {
      if (!mounted) return;
      _draw.forward();
      if (widget.float) _float.repeat(reverse: true);
    });
  }

  @override
  void dispose() {
    _draw.dispose();
    _float.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (still) {
      return Transform.rotate(
        angle: widget.angle,
        child: CustomPaint(
          size: Size.square(widget.size),
          painter: ShapePainter(widget.shape, widget.color, stroke: widget.stroke),
        ),
      );
    }
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: Listenable.merge([_draw, _float]),
        builder: (context, _) {
          final f = Curves.easeInOut.transform(_float.value) - 0.5;
          return Transform.translate(
            offset: Offset(0, f * 8),
            child: Transform.rotate(
              angle: widget.angle + f * 0.14,
              child: CustomPaint(
                size: Size.square(widget.size),
                painter: ShapePainter(
                  widget.shape,
                  widget.color,
                  progress: Curves.easeInOutCubic.transform(_draw.value),
                  stroke: widget.stroke,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// موضع شكل زخرفي داخل مساحة (x, y نسب من العرض والارتفاع).
class DoodleSpec {
  final Shape shape;
  final Color color;
  final double x;
  final double y;
  final double size;
  final double angle;
  final int delayMs;
  const DoodleSpec(this.shape, this.color, this.x, this.y, this.size, {this.angle = 0, this.delayMs = 0});
}

/// مجموعة أشكال متناثرة تملأ الخلفية.
class DoodleField extends StatelessWidget {
  final List<DoodleSpec> specs;
  const DoodleField(this.specs, {super.key});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: LayoutBuilder(
        builder: (context, c) {
          return Stack(
            clipBehavior: Clip.none,
            children: [
              for (final d in specs)
                Positioned(
                  left: d.x * c.maxWidth - d.size / 2,
                  top: d.y * c.maxHeight - d.size / 2,
                  child: Doodle(d.shape, d.color, size: d.size, angle: d.angle, delayMs: d.delayMs),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// مجموعات جاهزة مستوحاة من جانبي الشعار.
class Doodles {
  static const onPurple = [
    DoodleSpec(Shape.paperclip, W.yellow, 0.90, 0.30, 46, angle: -0.5),
    DoodleSpec(Shape.dot, W.teal, 0.76, 0.16, 18, delayMs: 150),
    DoodleSpec(Shape.wave, W.lavender, 0.12, 0.20, 44, angle: -0.2, delayMs: 250),
    DoodleSpec(Shape.ring, W.teal, 0.05, 0.62, 22, delayMs: 350),
    DoodleSpec(Shape.triangle, W.lavender, 0.94, 0.78, 26, angle: 0.4, delayMs: 450),
  ];
  static const onYellow = [
    DoodleSpec(Shape.loop, W.purple, 0.88, 0.28, 48, angle: 0.2),
    DoodleSpec(Shape.dot, W.teal, 0.72, 0.14, 16, delayMs: 150),
    DoodleSpec(Shape.paperclip, W.teal, 0.10, 0.24, 40, angle: 0.5, delayMs: 250),
    DoodleSpec(Shape.triangle, W.purple, 0.95, 0.80, 24, angle: -0.3, delayMs: 350),
    DoodleSpec(Shape.zigzag, W.lavender, 0.06, 0.74, 34, delayMs: 450),
  ];
  static const onTeal = [
    DoodleSpec(Shape.spiral, W.yellow, 0.88, 0.30, 44),
    DoodleSpec(Shape.dot, W.purple, 0.74, 0.14, 16, delayMs: 150),
    DoodleSpec(Shape.wave, Colors.white, 0.10, 0.22, 42, angle: 0.2, delayMs: 250),
    DoodleSpec(Shape.ring, W.yellow, 0.06, 0.72, 22, delayMs: 350),
    DoodleSpec(Shape.paperclip, W.purple, 0.94, 0.80, 34, angle: 0.6, delayMs: 450),
  ];
  static const onLavender = [
    DoodleSpec(Shape.zigzag, W.purple, 0.88, 0.26, 44, angle: -0.2),
    DoodleSpec(Shape.dot, W.yellow, 0.74, 0.12, 18, delayMs: 150),
    DoodleSpec(Shape.loop, W.teal, 0.10, 0.22, 46, delayMs: 250),
    DoodleSpec(Shape.triangle, W.yellow, 0.06, 0.74, 24, angle: 0.3, delayMs: 350),
    DoodleSpec(Shape.ring, W.purple, 0.95, 0.78, 22, delayMs: 450),
  ];
}

/// مشبك ورق يدور ويُعاد رسمه (مؤشر تحميل).
class PaperclipSpinner extends StatefulWidget {
  final Color color;
  final double size;
  const PaperclipSpinner({super.key, this.color = W.purple, this.size = 28});

  @override
  State<PaperclipSpinner> createState() => _PaperclipSpinnerState();
}

class _PaperclipSpinnerState extends State<PaperclipSpinner> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))
    ..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        final t = _c.value;
        final draw = t < 0.5 ? Curves.easeOut.transform(t * 2) : 1 - Curves.easeIn.transform((t - 0.5) * 2) * 0.85;
        return Transform.rotate(
          angle: t * math.pi * 2,
          child: CustomPaint(
            size: Size.square(widget.size),
            painter: ShapePainter(Shape.paperclip, widget.color, progress: math.max(0.15, draw), stroke: 0.1),
          ),
        );
      },
    );
  }
}

/// خط متموّج أفقي (تحت العناوين، وبين نقطتين).
class WavePainter extends CustomPainter {
  final Color color;
  final double progress;
  final double stroke;
  final double waves;
  final bool dashed;
  final double? dot; // موضع نقطة متحركة 0..1
  final Color? dotColor;
  final bool rtl;
  WavePainter({
    required this.color,
    this.progress = 1,
    this.stroke = 4,
    this.waves = 2,
    this.dashed = false,
    this.dot,
    this.dotColor,
    this.rtl = false,
  });

  Offset _at(Size size, double t) {
    final amp = (size.height - stroke) / 2;
    final x = rtl ? size.width * (1 - t) : size.width * t;
    final y = size.height / 2 + math.sin(t * waves * math.pi * 2) * amp;
    return Offset(x, y);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path();
    const steps = 60;
    for (var i = 0; i <= steps; i++) {
      final pt = _at(size, i / steps);
      if (i == 0) {
        path.moveTo(pt.dx, pt.dy);
      } else {
        path.lineTo(pt.dx, pt.dy);
      }
    }
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    final trimmed = trimPath(path, progress);
    if (dashed) {
      for (final m in trimmed.computeMetrics()) {
        var d = 0.0;
        while (d < m.length) {
          canvas.drawPath(m.extractPath(d, math.min(d + 8, m.length)), paint);
          d += 15;
        }
      }
    } else {
      canvas.drawPath(trimmed, paint);
    }
    final dt = dot;
    if (dt != null) {
      canvas.drawCircle(_at(size, dt), stroke * 1.8, Paint()..color = dotColor ?? color);
    }
  }

  @override
  bool shouldRepaint(WavePainter old) => old.progress != progress || old.dot != dot || old.color != color;
}

/// انفجار احتفالي بأشكال الهوية.
class ConfettiBurst extends StatefulWidget {
  final Alignment origin;
  final int count;
  final int delayMs;
  const ConfettiBurst({super.key, this.origin = const Alignment(0, -0.3), this.count = 30, this.delayMs = 150});

  @override
  State<ConfettiBurst> createState() => _ConfettiBurstState();
}

class _Particle {
  final Shape shape;
  final Color color;
  final double angle;
  final double speed;
  final double spin;
  final double size;
  final double rot0;
  _Particle(this.shape, this.color, this.angle, this.speed, this.spin, this.size, this.rot0);
}

class _ConfettiBurstState extends State<ConfettiBurst> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 2200));
  late final List<_Particle> _ps;

  @override
  void initState() {
    super.initState();
    final r = math.Random();
    const shapes = [Shape.paperclip, Shape.loop, Shape.wave, Shape.zigzag, Shape.triangle, Shape.ring, Shape.dot];
    const colors = [W.purple, W.lavender, W.teal, W.yellow];
    _ps = List.generate(widget.count, (i) {
      return _Particle(
        shapes[i % shapes.length],
        colors[r.nextInt(colors.length)],
        -math.pi / 2 + (r.nextDouble() - 0.5) * math.pi * 1.5,
        420 + r.nextDouble() * 460,
        (r.nextDouble() - 0.5) * 8,
        16 + r.nextDouble() * 16,
        r.nextDouble() * math.pi,
      );
    });
    Future.delayed(Duration(milliseconds: widget.delayMs), () {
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
    return IgnorePointer(
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) =>
              CustomPaint(size: Size.infinite, painter: _BurstPainter(_ps, _c.value, widget.origin)),
        ),
      ),
    );
  }
}

class _BurstPainter extends CustomPainter {
  final List<_Particle> ps;
  final double t;
  final Alignment origin;
  _BurstPainter(this.ps, this.t, this.origin);

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0 || t >= 1) return;
    final o = origin.alongSize(size);
    final secs = t * 2.2;
    final fade = t < 0.65 ? 1.0 : 1 - (t - 0.65) / 0.35;
    for (final p in ps) {
      final drag = 1 - math.exp(-secs * 2.2);
      final dist = p.speed * drag / 2.2;
      final x = o.dx + math.cos(p.angle) * dist;
      final y = o.dy + math.sin(p.angle) * dist + 260 * secs * secs;
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(p.rot0 + p.spin * secs);
      canvas.translate(-p.size / 2, -p.size / 2);
      drawShape(canvas, p.shape, p.size, p.color.withValues(alpha: fade.clamp(0.0, 1.0)));
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_BurstPainter old) => old.t != t;
}

/// يحوّل صورة لونها واحد إلى لون آخر (للشعار).
ColorFilter tint(Color c) => ColorFilter.mode(c, ui.BlendMode.srcIn);
