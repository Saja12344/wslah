import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme.dart';
import '../widgets.dart';

/// شاشة احتفال بلون الهوية (مثل بوستر وصلة الأصفر) مع انفجار أشكال.
class CelebrationScreen extends StatelessWidget {
  final String title;
  final String text;
  final String button;
  final IconData icon;
  final Color color;
  final Widget? extra;
  final VoidCallback? onDone;
  const CelebrationScreen({
    super.key,
    required this.title,
    required this.text,
    this.button = 'تمام',
    this.icon = Icons.check_rounded,
    this.color = W.yellow,
    this.extra,
    this.onDone,
  });

  @override
  Widget build(BuildContext context) {
    final onPurple = color == W.purple;
    final fg = onPurple ? Colors.white : W.ink;
    final doodles = onPurple ? Doodles.onPurple : (color == W.teal ? Doodles.onTeal : Doodles.onYellow);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: onPurple ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: color,
        body: Stack(
          children: [
            Positioned.fill(child: DoodleField(doodles)),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
                child: Column(
                  children: [
                    const Spacer(),
                    Pop(
                      delayMs: 150,
                      child: SizedBox(
                        width: 136,
                        height: 136,
                        child: Stack(
                          children: [
                            Positioned(
                              left: 10,
                              top: 12,
                              child: Transform.rotate(
                                angle: 0.3,
                                child: Container(
                                  width: 120,
                                  height: 120,
                                  decoration: BoxDecoration(
                                    color: onPurple ? W.lavender : W.purple,
                                    borderRadius: BorderRadius.circular(40),
                                  ),
                                ),
                              ),
                            ),
                            Container(
                              width: 124,
                              height: 124,
                              decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                              child: Icon(icon, size: 62, color: W.purple),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),
                    Reveal(
                      index: 3,
                      child: Text(
                        title,
                        style: T.display.copyWith(color: fg),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Reveal(
                      index: 4,
                      child: Text(
                        text,
                        style: T.body.copyWith(color: fg.withValues(alpha: 0.9), fontSize: 15),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    if (extra != null) ...[const SizedBox(height: 18), Reveal(index: 5, child: extra!)],
                    const Spacer(),
                    Reveal(
                      index: 6,
                      child: PrimaryButton(
                        button,
                        color: onPurple ? Colors.white : W.purple,
                        foreground: onPurple ? W.purple : Colors.white,
                        onPressed: onDone ?? () => Navigator.of(context).pop(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Positioned.fill(child: ConfettiBurst(origin: Alignment(0, -0.35))),
          ],
        ),
      ),
    );
  }
}
