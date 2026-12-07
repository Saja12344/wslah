import 'package:flutter/material.dart';

import '../data.dart';
import '../theme.dart';
import '../widgets.dart';
import 'auth.dart';
import 'chat.dart';
import 'contracts.dart';
import 'explore.dart';
import 'opportunities.dart';
import 'profile.dart';

/// يتحقق أن الحساب معتمد قبل أي إجراء استقطاب. يرجع true إذا مسموح.
bool ensureApproved(BuildContext context) {
  if (app.auth == AuthStatus.approved) return true;
  final guest = app.auth == AuthStatus.guest;
  showBrandSheet<void>(
    context,
    (sheet) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 140,
          height: 96,
          child: Stack(
            alignment: Alignment.center,
            children: [
              const Positioned(left: 0, top: 10, child: Doodle(Shape.wave, W.lavender, size: 40)),
              const Positioned(right: 4, bottom: 6, child: Doodle(Shape.paperclip, W.yellow, size: 40, angle: 0.5)),
              Pop(
                child: Container(
                  width: 76,
                  height: 76,
                  decoration: BoxDecoration(color: W.purple, borderRadius: BorderRadius.circular(26)),
                  child: Icon(guest ? Icons.lock_rounded : Icons.hourglass_top_rounded, color: Colors.white, size: 36),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Text(guest ? 'سجّل عشان تستقطب' : 'حسابك لم يُعتمد بعد', style: T.h1),
        const SizedBox(height: 6),
        Text(
          guest
              ? 'التصفح متاح للجميع، لكن الاستقطاب ونشر الفرص يحتاج حساب موثّق ببيانات رسمية.'
              : 'تقدر تستقطب وتنشر الفرص بعد اعتماد الأدمن لحسابك.',
          style: T.body,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 22),
        PrimaryButton(
          guest ? 'إنشاء حساب' : 'متابعة حالة التوثيق',
          onPressed: () {
            Navigator.of(sheet).pop();
            push(context, guest ? const RegisterScreen() : const ReviewStatusScreen());
          },
        ),
      ],
    ),
  );
  return false;
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> with SingleTickerProviderStateMixin {
  int _tab = 0;
  late final AnimationController _fade = AnimationController(vsync: this, duration: const Duration(milliseconds: 380))
    ..value = 1;

  static const _items = [
    NavItem(Icons.search_rounded, Icons.search_rounded, 'الفنانين'),
    NavItem(Icons.campaign_outlined, Icons.campaign_rounded, 'فرصي'),
    NavItem(Icons.description_outlined, Icons.description_rounded, 'العقود'),
    NavItem(Icons.chat_bubble_outline_rounded, Icons.chat_bubble_rounded, 'المحادثات'),
    NavItem(Icons.person_outline_rounded, Icons.person_rounded, 'حسابي'),
  ];

  @override
  void dispose() {
    _fade.dispose();
    super.dispose();
  }

  void _select(int i) {
    if (i == _tab) return;
    setState(() => _tab = i);
    _fade.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    const pages = [ExploreTab(), OpportunitiesTab(), ContractsTab(), ChatsTab(), ProfileTab()];
    return Scaffold(
      extendBody: true,
      body: AnimatedBuilder(
        animation: _fade,
        builder: (context, child) {
          final t = Curves.easeOutCubic.transform(_fade.value);
          return Opacity(
            opacity: t,
            child: Transform.translate(offset: Offset(0, (1 - t) * 16), child: child),
          );
        },
        child: IndexedStack(
          index: _tab,
          children: [for (var i = 0; i < pages.length; i++) TickerMode(enabled: i == _tab, child: pages[i])],
        ),
      ),
      bottomNavigationBar: BrandNavBar(items: _items, index: _tab, onChanged: _select),
    );
  }
}
