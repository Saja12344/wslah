import 'package:flutter/material.dart';

import '../data.dart';
import '../theme.dart';
import '../widgets.dart';
import 'auth.dart';

const int kMaxPhones = 4;

class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  Future<void> _addPhone(BuildContext context) async {
    final ctrl = TextEditingController();
    final v = await showBrandSheet<String>(
      context,
      (sheet) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Doodle(Shape.wave, W.teal, size: 34),
              SizedBox(width: 8),
              Text('إضافة رقم تواصل', style: T.h1),
            ],
          ),
          const SizedBox(height: 4),
          const Text('يُستخدم للتواصل معك بخصوص عقودك ويوم الإيفنت.', style: T.small),
          const SizedBox(height: 16),
          TextField(
            controller: ctrl,
            autofocus: true,
            keyboardType: TextInputType.phone,
            textDirection: TextDirection.ltr,
            textAlign: TextAlign.end,
            decoration: const InputDecoration(
              hintText: '05XXXXXXXX',
              fillColor: W.greySoft,
              prefixIcon: Icon(Icons.phone_rounded, color: W.purple),
            ),
          ),
          const SizedBox(height: 16),
          PrimaryButton('إضافة', icon: Icons.add_rounded, onPressed: () => Navigator.of(sheet).pop(ctrl.text.trim())),
        ],
      ),
    );
    if (v != null && v.length >= 9) {
      app.phones.add(v);
      app.touch();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        if (app.auth == AuthStatus.guest) {
          return ListView(
            padding: EdgeInsets.only(bottom: bottomGap(context)),
            children: [
              const HeroHeader(eyebrow: 'حسابي', title: 'أنت تتصفح كضيف'),
              const EmptyState(
                Icons.person_rounded,
                'سجّل وخلك مستقطب موثّق',
                'أنشئ حساب عشان تستقطب الفنانين وتنشر الفرص وتوقّع العقود.',
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: PrimaryButton('إنشاء حساب', onPressed: () => push(context, const RegisterScreen())),
              ),
            ],
          );
        }
        final approved = app.auth == AuthStatus.approved;
        return ListView(
          padding: EdgeInsets.only(bottom: bottomGap(context)),
          children: [
            HeroHeader(
              eyebrow: app.isCompany ? 'ممثل جهة · ${app.orgName}' : 'مستقطب فرد',
              title: app.name,
              trailing: Pop(delayMs: 200, child: Avatar(app.name.isEmpty ? 'م' : app.name, size: 70)),
              child: Pressable(
                onTap: approved ? null : () => push(context, const ReviewStatusScreen()),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: approved ? W.teal : W.yellow,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(approved ? Icons.verified_rounded : Icons.hourglass_top_rounded, color: W.ink, size: 18),
                      const SizedBox(width: 6),
                      Text(
                        approved
                            ? 'حساب معتمد'
                            : (app.auth == AuthStatus.rejected ? 'يحتاج تصحيح' : 'قيد مراجعة الأدمن'),
                        style: const TextStyle(fontWeight: FontWeight.w700, color: W.ink, fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  SectionTitle(
                    'أرقام التواصل',
                    underline: W.teal,
                    trailing: Pill('${app.phones.length}/$kMaxPhones', color: W.tealDeep, bg: W.tealSoft),
                  ),
                  Reveal(
                    child: WCard(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: Column(
                        children: [
                          for (var i = 0; i < app.phones.length; i++) ...[
                            if (i > 0) const Divider(),
                            _PhoneRow(phone: app.phones[i], primary: i == 0, index: i),
                          ],
                          if (app.phones.length < kMaxPhones) ...[
                            if (app.phones.isNotEmpty) const Divider(),
                            Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: TextButton.icon(
                                onPressed: () => _addPhone(context),
                                icon: const Icon(Icons.add_circle_rounded),
                                label: const Text('إضافة رقم آخر'),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SectionTitle('الإعدادات', underline: W.lavender),
                  Reveal(
                    index: 1,
                    child: WCard(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      child: Column(
                        children: [
                          _item(Icons.notifications_rounded, 'الإشعارات', W.purple),
                          const Divider(),
                          _item(Icons.account_balance_wallet_rounded, 'المدفوعات والمبالغ المحتجزة', W.teal),
                          const Divider(),
                          _item(Icons.flag_rounded, 'بلاغاتي', W.danger),
                          const Divider(),
                          _item(Icons.support_agent_rounded, 'الدعم والمساعدة', W.yellow),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Reveal(
                    index: 2,
                    child: SecondaryButton(
                      'تسجيل الخروج',
                      color: W.danger,
                      icon: Icons.logout_rounded,
                      onPressed: () {
                        app.logout();
                        Navigator.of(context).pushAndRemoveUntil(fadeRoute<void>(const WelcomeScreen()), (r) => false);
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _item(IconData icon, String text, Color c) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 10),
    child: Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(13)),
          child: Icon(icon, color: Colors.white, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(text, style: T.body.copyWith(fontWeight: FontWeight.w600)),
        ),
        const Icon(Icons.chevron_left_rounded, color: W.grey),
      ],
    ),
  );
}

class _PhoneRow extends StatelessWidget {
  final String phone;
  final bool primary;
  final int index;
  const _PhoneRow({required this.phone, required this.primary, required this.index});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(color: primary ? W.teal : W.purpleSoft, borderRadius: BorderRadius.circular(13)),
            child: Icon(Icons.phone_rounded, color: primary ? Colors.white : W.purple, size: 19),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              phone,
              style: T.body.copyWith(fontWeight: FontWeight.w600),
              textDirection: TextDirection.ltr,
              textAlign: TextAlign.end,
            ),
          ),
          const SizedBox(width: 10),
          if (primary)
            const Pill('أساسي', color: W.tealDeep, bg: W.tealSoft)
          else
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_horiz_rounded, color: W.grey),
              onSelected: (v) {
                final p = app.phones.removeAt(index);
                if (v == 'primary') app.phones.insert(0, p);
                app.touch();
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'primary', child: Text('تعيين كرقم أساسي')),
                PopupMenuItem(value: 'delete', child: Text('حذف الرقم')),
              ],
            ),
        ],
      ),
    );
  }
}
