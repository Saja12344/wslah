import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'brand/motion.dart';
import 'brand/shapes.dart';
import 'data.dart';
import 'theme.dart';

export 'brand/motion.dart';
export 'brand/shapes.dart';

Future<R?> push<R>(BuildContext context, Widget page) =>
    Navigator.of(context).push<R>(MaterialPageRoute<R>(builder: (_) => page));

void toast(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const SizedBox(width: 22, height: 22, child: Doodle(Shape.paperclip, W.yellow, size: 22, float: false)),
            const SizedBox(width: 10),
            Expanded(child: Text(text)),
          ],
        ),
      ),
    );
}

/// المسافة السفلية فوق شريط التنقل العائم.
double bottomGap(BuildContext context) => MediaQuery.paddingOf(context).bottom + 28;

// ───────────────────────── الأزرار (بطبقتين مثل الشعار) ─────────────────────────

class PrimaryButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Color color;
  final Color foreground;
  final bool busy;
  const PrimaryButton(
    this.label, {
    super.key,
    this.onPressed,
    this.icon,
    this.color = W.purple,
    this.foreground = Colors.white,
    this.busy = false,
  });

  @override
  State<PrimaryButton> createState() => _PrimaryButtonState();
}

class _PrimaryButtonState extends State<PrimaryButton> {
  bool _down = false;
  static const _depth = 6.0;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null && !widget.busy;
    final top = enabled || widget.busy ? widget.color : const Color(0xFFD5D7DE);
    final under = enabled || widget.busy ? layerOf(widget.color) : const Color(0xFFBFC1C9);
    final fg = enabled || widget.busy ? widget.foreground : Colors.white;
    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.label,
      child: GestureDetector(
        onTapDown: enabled ? (_) => setState(() => _down = true) : null,
        onTapUp: enabled ? (_) => setState(() => _down = false) : null,
        onTapCancel: () => setState(() => _down = false),
        onTap: enabled
            ? () {
                HapticFeedback.lightImpact();
                widget.onPressed!();
              }
            : null,
        child: SizedBox(
          height: 58 + _depth,
          width: double.infinity,
          child: Stack(
            children: [
              Positioned.fill(
                top: _depth,
                child: DecoratedBox(
                  decoration: BoxDecoration(color: under, borderRadius: BorderRadius.circular(20)),
                ),
              ),
              AnimatedPositioned(
                duration: const Duration(milliseconds: 90),
                curve: Curves.easeOut,
                left: 0,
                right: 0,
                top: _down ? _depth : 0,
                height: 58,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  decoration: BoxDecoration(color: top, borderRadius: BorderRadius.circular(20)),
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    child: widget.busy
                        ? PaperclipSpinner(key: const ValueKey('busy'), color: fg, size: 30)
                        : Row(
                            key: const ValueKey('label'),
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (widget.icon != null) ...[
                                Icon(widget.icon, size: 21, color: fg),
                                const SizedBox(width: 8),
                              ],
                              Flexible(
                                child: Text(
                                  widget.label,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(color: fg, fontSize: 16, fontWeight: FontWeight.w700),
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SecondaryButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Color color;
  const SecondaryButton(this.label, {super.key, this.onPressed, this.icon, this.color = W.purple});

  @override
  State<SecondaryButton> createState() => _SecondaryButtonState();
}

class _SecondaryButtonState extends State<SecondaryButton> {
  bool _down = false;
  static const _depth = 5.0;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    final c = enabled ? widget.color : W.line;
    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.label,
      child: GestureDetector(
        onTapDown: enabled ? (_) => setState(() => _down = true) : null,
        onTapUp: enabled ? (_) => setState(() => _down = false) : null,
        onTapCancel: () => setState(() => _down = false),
        onTap: enabled
            ? () {
                HapticFeedback.selectionClick();
                widget.onPressed!();
              }
            : null,
        child: SizedBox(
          height: 54 + _depth,
          width: double.infinity,
          child: Stack(
            children: [
              Positioned.fill(
                top: _depth,
                child: DecoratedBox(
                  decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(20)),
                ),
              ),
              AnimatedPositioned(
                duration: const Duration(milliseconds: 90),
                left: 0,
                right: 0,
                top: _down ? _depth : 0,
                height: 54,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: c, width: 2),
                  ),
                  alignment: Alignment.center,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (widget.icon != null) ...[Icon(widget.icon, size: 20, color: c), const SizedBox(width: 8)],
                      Flexible(
                        child: Text(
                          widget.label,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: c, fontSize: 15, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// زر دائري صغير بأيقونة.
class RoundIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final Color color;
  final Color bg;
  final double size;
  const RoundIconButton(
    this.icon, {
    super.key,
    this.onTap,
    this.color = W.purple,
    this.bg = W.purpleSoft,
    this.size = 44,
  });

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      scale: 0.88,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: onTap == null ? W.greySoft : bg, shape: BoxShape.circle),
        child: Icon(icon, color: onTap == null ? W.line : color, size: size * 0.5),
      ),
    );
  }
}

// ───────────────────────── البطاقات والعناصر ─────────────────────────

class WCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color color;
  final Color? layer; // طبقة ملوّنة خلف البطاقة
  const WCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.onTap,
    this.color = Colors.white,
    this.layer,
  });

  @override
  Widget build(BuildContext context) {
    final card = Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(26)),
      child: child,
    );
    final l = layer;
    final body = l == null
        ? card
        : Container(
            padding: const EdgeInsets.only(bottom: 6),
            decoration: BoxDecoration(color: l, borderRadius: BorderRadius.circular(26)),
            child: card,
          );
    return Pressable(onTap: onTap, child: body);
  }
}

class Pill extends StatelessWidget {
  final String text;
  final Color color;
  final Color bg;
  final IconData? icon;
  const Pill(this.text, {super.key, this.color = W.purple, this.bg = W.purpleSoft, this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(99)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon, size: 14, color: color), const SizedBox(width: 5)],
          Flexible(
            child: Text(
              text,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: color, height: 1.3),
            ),
          ),
        ],
      ),
    );
  }
}

enum NoticeKind { info, success, warning, danger }

class Notice extends StatelessWidget {
  final String text;
  final String? title;
  final NoticeKind kind;
  final IconData? icon;
  const Notice(this.text, {super.key, this.title, this.kind = NoticeKind.info, this.icon});

  @override
  Widget build(BuildContext context) {
    late final Color c;
    late final Color bg;
    late final IconData ic;
    switch (kind) {
      case NoticeKind.info:
        c = W.purple;
        bg = W.purpleSoft;
        ic = Icons.lightbulb_outline_rounded;
        break;
      case NoticeKind.success:
        c = W.teal;
        bg = W.tealSoft;
        ic = Icons.check_rounded;
        break;
      case NoticeKind.warning:
        c = W.yellow;
        bg = W.yellowSoft;
        ic = Icons.priority_high_rounded;
        break;
      case NoticeKind.danger:
        c = W.danger;
        bg = W.dangerSoft;
        ic = Icons.close_rounded;
        break;
    }
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(22)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Pop(
            child: Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(color: c, shape: BoxShape.circle),
              child: Icon(icon ?? ic, color: Colors.white, size: 19),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 2, top: 2),
                    child: Text(title!, style: T.h3.copyWith(fontWeight: FontWeight.w700)),
                  ),
                Padding(
                  padding: EdgeInsets.only(top: title == null ? 6 : 0),
                  child: Text(text, style: T.small.copyWith(color: W.ink, fontSize: 13)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

const _avatarPairs = [
  [W.purple, W.lavender],
  [W.teal, W.yellow],
  [W.yellow, W.purple],
  [W.lavender, W.teal],
];

/// صورة رمزية بطبقتين: دائرة ملونة فوق شكل مائل بلون ثانٍ.
class Avatar extends StatelessWidget {
  final String name;
  final double size;
  const Avatar(this.name, {super.key, this.size = 48});

  @override
  Widget build(BuildContext context) {
    final pair = _avatarPairs[name.codeUnitAt(0) % _avatarPairs.length];
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: size * 0.10,
            top: size * 0.10,
            child: Transform.rotate(
              angle: 0.35,
              child: Container(
                width: size * 0.9,
                height: size * 0.9,
                decoration: BoxDecoration(color: pair[1], borderRadius: BorderRadius.circular(size * 0.3)),
              ),
            ),
          ),
          Container(
            width: size * 0.92,
            height: size * 0.92,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: pair[0], shape: BoxShape.circle),
            child: Text(
              name.substring(0, 1),
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: size * 0.38, height: 1.2),
            ),
          ),
        ],
      ),
    );
  }
}

class Stars extends StatelessWidget {
  final double value;
  final double size;
  const Stars(this.value, {super.key, this.size = 16});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 1; i <= 5; i++)
          Icon(Icons.star_rounded, size: size, color: i <= value.round() ? W.yellow : const Color(0xFFDADCE2)),
      ],
    );
  }
}

/// عنوان قسم بخط متموّج تحته يُرسم عند الظهور.
class SectionTitle extends StatelessWidget {
  final String text;
  final Widget? trailing;
  final Color underline;
  const SectionTitle(this.text, {super.key, this.trailing, this.underline = W.yellow});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(text, style: T.h2.copyWith(fontSize: 17)),
                const SizedBox(height: 4),
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: const Duration(milliseconds: 900),
                  curve: Curves.easeInOutCubic,
                  builder: (context, v, _) => CustomPaint(
                    size: const Size(42, 9),
                    painter: WavePainter(color: underline, progress: v, stroke: 3.5, waves: 1.5),
                  ),
                ),
              ],
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

class Labeled extends StatelessWidget {
  final String label;
  final Widget child;
  final bool required;
  const Labeled(this.label, {super.key, required this.child, this.required = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(label, style: T.label.copyWith(color: W.ink)),
              if (required)
                const Padding(
                  padding: EdgeInsetsDirectional.only(start: 4),
                  child: Doodle(Shape.dot, W.yellow, size: 10, float: false),
                ),
            ],
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}

class InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const InfoRow(this.icon, this.label, this.value, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(color: W.purpleSoft, borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, size: 18, color: W.purple),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: T.small),
                Text(value, style: T.body.copyWith(fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// صف قابل للضغط لاختيار قيمة (تاريخ، موقع...).
class PickerTile extends StatelessWidget {
  final IconData icon;
  final String text;
  final bool placeholder;
  final VoidCallback onTap;
  const PickerTile({super.key, required this.icon, required this.text, required this.onTap, this.placeholder = false});

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
        child: Row(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: placeholder ? W.purpleSoft : W.purple,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 19, color: placeholder ? W.purple : Colors.white),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                text,
                style: T.body.copyWith(
                  color: placeholder ? const Color(0xFFADAFB6) : W.ink,
                  fontWeight: placeholder ? FontWeight.w400 : FontWeight.w600,
                ),
              ),
            ),
            const Icon(Icons.chevron_left_rounded, color: W.grey),
          ],
        ),
      ),
    );
  }
}

/// عدّاد بزرّين ورقم متحرك.
class Counter extends StatelessWidget {
  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;
  final String? unit;
  const Counter({super.key, required this.value, required this.onChanged, this.min = 1, this.max = 20, this.unit});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
      child: Row(
        children: [
          RoundIconButton(Icons.remove_rounded, onTap: value > min ? () => onChanged(value - 1) : null),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 260),
              transitionBuilder: (child, a) => ScaleTransition(
                scale: CurvedAnimation(parent: a, curve: Curves.easeOutBack),
                child: FadeTransition(opacity: a, child: child),
              ),
              child: Text(
                unit == null ? '$value' : '$value $unit',
                key: ValueKey(value),
                style: T.h1.copyWith(color: W.purple),
                textAlign: TextAlign.center,
              ),
            ),
          ),
          RoundIconButton(
            Icons.add_rounded,
            onTap: value < max ? () => onChanged(value + 1) : null,
            color: Colors.white,
            bg: W.purple,
          ),
        ],
      ),
    );
  }
}

/// شريط تقدّم مقسّم يمتلئ بحركة.
class SegmentBar extends StatelessWidget {
  final int done;
  final int total;
  final Color color;
  const SegmentBar({super.key, required this.done, required this.total, this.color = W.teal});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < total; i++)
          Expanded(
            child: Container(
              height: 8,
              margin: const EdgeInsetsDirectional.only(end: 4),
              decoration: BoxDecoration(color: W.greySoft, borderRadius: BorderRadius.circular(9)),
              alignment: AlignmentDirectional.centerStart,
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: i < done ? 1 : 0),
                duration: Duration(milliseconds: 500 + i * 120),
                curve: Curves.easeOutCubic,
                builder: (context, v, _) => FractionallySizedBox(
                  widthFactor: v,
                  child: Container(
                    decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(9)),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// تبويبات بمؤشر ينزلق بين الخيارات.
class SegmentTabs extends StatelessWidget {
  final List<String> labels;
  final int index;
  final ValueChanged<int> onChanged;
  const SegmentTabs({super.key, required this.labels, required this.index, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Container(
      height: 50,
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(99)),
      child: LayoutBuilder(
        builder: (context, c) {
          final w = c.maxWidth / labels.length;
          final x = rtl ? c.maxWidth - w * (index + 1) : w * index;
          return Stack(
            children: [
              AnimatedPositioned(
                duration: const Duration(milliseconds: 380),
                curve: Curves.easeOutBack,
                left: x,
                top: 0,
                bottom: 0,
                width: w,
                child: Container(
                  decoration: BoxDecoration(color: W.purple, borderRadius: BorderRadius.circular(99)),
                ),
              ),
              Row(
                children: [
                  for (var i = 0; i < labels.length; i++)
                    Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          onChanged(i);
                        },
                        child: Center(
                          child: AnimatedDefaultTextStyle(
                            duration: const Duration(milliseconds: 250),
                            style: TextStyle(
                              fontFamily: kFont,
                              fontFamilyFallback: kFontFallback,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: i == index ? Colors.white : W.grey,
                            ),
                            child: Text(labels[i]),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

// ───────────────────────── الترويسة الملونة ─────────────────────────

/// ترويسة بلون من الهوية مع أشكال طافية.
class HeroHeader extends StatelessWidget {
  final String title;
  final String? eyebrow;
  final String? subtitle;
  final Color color;
  final List<DoodleSpec> doodles;
  final Widget? child;
  final Widget? leading;
  final Widget? trailing;
  final bool back;
  const HeroHeader({
    super.key,
    required this.title,
    this.eyebrow,
    this.subtitle,
    this.color = W.purple,
    this.doodles = Doodles.onPurple,
    this.child,
    this.leading,
    this.trailing,
    this.back = false,
  });

  Color get fg => color == W.purple ? Colors.white : W.ink;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    final dark = color == W.purple;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(36)),
        child: Container(
          color: color,
          child: Stack(
            children: [
              Positioned.fill(child: DoodleField(doodles)),
              Padding(
                padding: EdgeInsets.fromLTRB(20, top + (back ? 4 : 18), 20, 26),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (back || leading != null || trailing != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Row(
                          children: [
                            if (back)
                              RoundIconButton(
                                Icons.arrow_back_rounded,
                                onTap: () => Navigator.of(context).maybePop(),
                                bg: Colors.white,
                                size: 42,
                              ),
                            if (leading != null) leading!,
                            const Spacer(),
                            if (trailing != null) trailing!,
                          ],
                        ),
                      ),
                    if (eyebrow != null)
                      Reveal(
                        baseDelayMs: 0,
                        child: Text(eyebrow!, style: T.label.copyWith(color: fg.withValues(alpha: 0.85), fontSize: 14)),
                      ),
                    Reveal(
                      index: 1,
                      baseDelayMs: 0,
                      child: Padding(
                        padding: const EdgeInsetsDirectional.only(end: 56),
                        child: Text(title, style: T.display.copyWith(color: fg)),
                      ),
                    ),
                    if (subtitle != null)
                      Reveal(
                        index: 2,
                        baseDelayMs: 0,
                        child: Padding(
                          padding: const EdgeInsetsDirectional.only(top: 6, end: 40),
                          child: Text(subtitle!, style: T.body.copyWith(color: fg.withValues(alpha: 0.85))),
                        ),
                      ),
                    if (child != null) ...[const SizedBox(height: 18), Reveal(index: 3, baseDelayMs: 0, child: child!)],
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

// ───────────────────────── شريط التنقل العائم ─────────────────────────

class NavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  const NavItem(this.icon, this.activeIcon, this.label);
}

class BrandNavBar extends StatelessWidget {
  final List<NavItem> items;
  final int index;
  final ValueChanged<int> onChanged;
  const BrandNavBar({super.key, required this.items, required this.index, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
        child: Container(
          height: 70,
          padding: const EdgeInsets.symmetric(horizontal: 6),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(30),
            boxShadow: [BoxShadow(color: W.purple.withValues(alpha: 0.12), blurRadius: 24, offset: const Offset(0, 8))],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              for (var i = 0; i < items.length; i++)
                _NavButton(
                  item: items[i],
                  active: i == index,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    onChanged(i);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  final NavItem item;
  final bool active;
  final VoidCallback onTap;
  const _NavButton({required this.item, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: active,
      label: item.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 380),
          curve: Curves.easeOutCubic,
          padding: EdgeInsets.symmetric(horizontal: active ? 14 : 10, vertical: 11),
          decoration: BoxDecoration(
            color: active ? W.purple : Colors.transparent,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedScale(
                scale: active ? 1.1 : 1,
                duration: const Duration(milliseconds: 380),
                curve: Curves.elasticOut,
                child: Icon(active ? item.activeIcon : item.icon, color: active ? Colors.white : W.grey, size: 23),
              ),
              AnimatedSize(
                duration: const Duration(milliseconds: 320),
                curve: Curves.easeOutCubic,
                child: active
                    ? Padding(
                        padding: const EdgeInsetsDirectional.only(start: 6),
                        child: Text(
                          item.label,
                          style: const TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w700),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ───────────────────────── التخصصات ─────────────────────────

class SpecStyle {
  final Shape shape;
  final Color color;
  final Color soft;
  const SpecStyle(this.shape, this.color, this.soft);
}

SpecStyle specStyle(String? s) {
  switch (s) {
    case 'رسام':
      return const SpecStyle(Shape.loop, W.purple, W.purpleSoft);
    case 'خطاط':
      return const SpecStyle(Shape.wave, W.teal, W.tealSoft);
    case 'مصور':
      return const SpecStyle(Shape.ring, W.yellow, W.yellowSoft);
    case 'موسيقي':
      return const SpecStyle(Shape.zigzag, W.lavender, W.purpleSoft);
    case 'نحات':
      return const SpecStyle(Shape.triangle, W.teal, W.tealSoft);
    case 'فنان رقمي':
      return const SpecStyle(Shape.spiral, W.purple, W.purpleSoft);
    default:
      return const SpecStyle(Shape.paperclip, W.yellow, W.yellowSoft);
  }
}

/// بلاطة تخصص بشكلها ولونها.
class SpecTile extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const SpecTile({super.key, required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final st = specStyle(label == 'الكل' ? null : label);
    return Pressable(
      onTap: onTap,
      scale: 0.92,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
        width: 84,
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(color: selected ? st.color : Colors.white, borderRadius: BorderRadius.circular(22)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Doodle(
              st.shape,
              selected ? Colors.white : st.color,
              key: ValueKey('$label$selected'),
              size: 34,
              float: selected,
            ),
            const SizedBox(height: 6),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: selected ? (st.color == W.yellow || st.color == W.lavender ? W.ink : Colors.white) : W.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ───────────────────────── المسافة بين الفنان والإيفنت ─────────────────────────

class DistanceCompare extends StatefulWidget {
  final Artist artist;
  final Place place;
  const DistanceCompare({super.key, required this.artist, required this.place});

  @override
  State<DistanceCompare> createState() => _DistanceCompareState();
}

class _DistanceCompareState extends State<DistanceCompare> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 2600))
    ..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final a = widget.artist;
    final p = widget.place;
    final d = distanceKm(a.point, p.point);
    final other = a.city != p.city;
    final far = other || d > kFarKm;
    final lineColor = far ? W.yellow : W.teal;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Column(
      children: [
        WCard(
          padding: const EdgeInsets.fromLTRB(14, 16, 14, 16),
          child: Row(
            children: [
              _end(Icons.brush_rounded, 'الفنان', a.city, W.purple),
              Expanded(
                child: Column(
                  children: [
                    Text(kmText(d), style: T.h2.copyWith(color: far ? W.yellowDeep : W.tealDeep)),
                    const SizedBox(height: 6),
                    AnimatedBuilder(
                      animation: _c,
                      builder: (context, _) => CustomPaint(
                        size: const Size(double.infinity, 16),
                        painter: WavePainter(
                          color: lineColor,
                          stroke: 3,
                          waves: 2.5,
                          dashed: true,
                          dot: Curves.easeInOut.transform(_c.value),
                          dotColor: W.purple,
                          rtl: rtl,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(far ? 'بعيد عن الموقع' : 'قريب من الموقع', style: T.small),
                  ],
                ),
              ),
              _end(Icons.location_on_rounded, 'الإيفنت', p.city, W.teal),
            ],
          ),
        ),
        if (far) ...[
          const SizedBox(height: 10),
          Reveal(
            child: Notice(
              other
                  ? 'الفنان في ${a.city} والإيفنت في ${p.city} (${kmText(d)}). اتفقوا على تكاليف التنقل والإقامة داخل العقد قبل التوقيع.'
                  : 'الفنان يبعد ${kmText(d)} عن موقع الإيفنت. تأكد من مناسبة الموعد ووقت الوصول.',
              title: other ? 'الفنان في مدينة أخرى' : 'مسافة بعيدة',
              kind: NoticeKind.warning,
            ),
          ),
        ],
      ],
    );
  }

  Widget _end(IconData icon, String label, String city, Color c) => SizedBox(
    width: 76,
    child: Column(
      children: [
        Pop(
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(16)),
            child: Icon(icon, color: Colors.white, size: 22),
          ),
        ),
        const SizedBox(height: 6),
        Text(label, style: T.small),
        Text(
          city,
          style: T.h3.copyWith(fontSize: 13),
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    ),
  );
}

// ───────────────────────── حالات العقد ─────────────────────────

class StatusStyle {
  final String label;
  final Color color;
  final Color bg;
  final IconData icon;
  const StatusStyle(this.label, this.color, this.bg, this.icon);
}

StatusStyle statusStyle(CStatus s) {
  switch (s) {
    case CStatus.awaitingArtist:
      return const StatusStyle('بانتظار موافقة الفنان', W.yellowDeep, W.yellowSoft, Icons.hourglass_top_rounded);
    case CStatus.changeRequested:
      return const StatusStyle('الفنان طلب تعديل', W.yellowDeep, W.yellowSoft, Icons.edit_note_rounded);
    case CStatus.rejected:
      return const StatusStyle('مرفوض', W.danger, W.dangerSoft, Icons.close_rounded);
    case CStatus.signed:
      return const StatusStyle('موقّع — بانتظار الدفع', W.purple, W.purpleSoft, Icons.draw_rounded);
    case CStatus.paid:
      return const StatusStyle('مدفوع ومجدول', W.tealDeep, W.tealSoft, Icons.event_available_rounded);
    case CStatus.awaitingDocs:
      return const StatusStyle('بانتظار التوثيق', W.purple, W.purpleSoft, Icons.photo_camera_rounded);
    case CStatus.closed:
      return const StatusStyle('مقفل', W.grey, W.greySoft, Icons.verified_rounded);
    case CStatus.cancelled:
      return const StatusStyle('ملغى', W.danger, W.dangerSoft, Icons.block_rounded);
    case CStatus.disputed:
      return const StatusStyle('بلاغ قيد المراجعة', W.danger, W.dangerSoft, Icons.flag_rounded);
  }
}

class StatusPill extends StatelessWidget {
  final CStatus status;
  const StatusPill(this.status, {super.key});

  @override
  Widget build(BuildContext context) {
    final s = statusStyle(status);
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      transitionBuilder: (child, a) => ScaleTransition(scale: a, child: child),
      child: Pill(s.label, key: ValueKey(status), color: s.color, bg: s.bg, icon: s.icon),
    );
  }
}

/// مراحل العقد كسلسلة مترابطة؛ المرحلة الحالية تنبض.
class StageTracker extends StatelessWidget {
  final List<String> names;
  final int current; // = names.length يعني الكل مكتمل
  const StageTracker({super.key, required this.names, required this.current});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < names.length; i++)
          Expanded(
            child: Column(
              children: [
                SizedBox(
                  height: 40,
                  child: Row(
                    children: [
                      Expanded(child: _link(i > 0, i <= current, i)),
                      _node(i),
                      Expanded(child: _link(i < names.length - 1, i < current, i)),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  names[i],
                  style: T.small.copyWith(
                    fontSize: 11.5,
                    color: i <= current ? W.ink : W.grey,
                    fontWeight: i == current ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _link(bool show, bool done, int i) {
    if (!show) return const SizedBox();
    return Container(
      height: 4,
      decoration: BoxDecoration(color: W.greySoft, borderRadius: BorderRadius.circular(4)),
      alignment: AlignmentDirectional.centerStart,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: done ? 1 : 0),
        duration: Duration(milliseconds: 300 + i * 160),
        curve: Curves.easeOutCubic,
        builder: (context, v, _) => FractionallySizedBox(
          widthFactor: v,
          child: Container(
            decoration: BoxDecoration(color: W.teal, borderRadius: BorderRadius.circular(4)),
          ),
        ),
      ),
    );
  }

  Widget _node(int i) {
    if (i < current) {
      return Pop(
        delayMs: i * 120,
        child: Container(
          width: 28,
          height: 28,
          decoration: const BoxDecoration(color: W.teal, shape: BoxShape.circle),
          child: const Icon(Icons.check_rounded, color: Colors.white, size: 17),
        ),
      );
    }
    final dot = Container(
      width: 28,
      height: 28,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: i == current ? W.purple : Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: i == current ? W.purple : const Color(0xFFDADCE2), width: 2),
      ),
      child: Text(
        '${i + 1}',
        style: TextStyle(
          fontSize: 11.5,
          height: 1.2,
          fontWeight: FontWeight.w700,
          color: i == current ? Colors.white : W.grey,
        ),
      ),
    );
    return i == current ? Pulse(color: W.purple, size: 28, child: dot) : dot;
  }
}

/// شريط سفلي ثابت لأزرار الإجراء.
class BottomBar extends StatelessWidget {
  final List<Widget> children;
  const BottomBar({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
          child: Column(mainAxisSize: MainAxisSize.min, children: children),
        ),
      ),
    );
  }
}

/// حالة فارغة برسمة متحركة من أشكال الهوية.
class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String text;
  const EmptyState(this.icon, this.title, this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 150,
            height: 110,
            child: Stack(
              alignment: Alignment.center,
              children: [
                const Positioned(left: 4, top: 8, child: Doodle(Shape.loop, W.lavender, size: 44, delayMs: 100)),
                const Positioned(right: 6, top: 0, child: Doodle(Shape.dot, W.teal, size: 18, delayMs: 300)),
                const Positioned(right: 2, bottom: 6, child: Doodle(Shape.triangle, W.yellow, size: 30, delayMs: 400)),
                Pop(
                  child: Container(
                    width: 70,
                    height: 70,
                    decoration: BoxDecoration(color: W.purple, borderRadius: BorderRadius.circular(24)),
                    child: Icon(icon, color: Colors.white, size: 32),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Text(title, style: T.h2.copyWith(fontSize: 17), textAlign: TextAlign.center),
          const SizedBox(height: 4),
          Text(text, style: T.small, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

/// ورقة سفلية بتصميم الهوية.
Future<R?> showBrandSheet<R>(BuildContext context, WidgetBuilder builder) {
  return showModalBottomSheet<R>(
    context: context,
    isScrollControlled: true,
    builder: (sheet) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(sheet).bottom),
      child: SafeArea(
        child: Padding(padding: const EdgeInsets.fromLTRB(24, 0, 24, 20), child: builder(sheet)),
      ),
    ),
  );
}
