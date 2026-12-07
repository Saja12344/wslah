import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data.dart';
import '../theme.dart';
import '../widgets.dart';
import 'celebrate.dart';
import 'shell.dart';

// ───────────────────────── شاشة البداية ─────────────────────────

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 2700), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(fadeRoute<void>(const WelcomeScreen(), ms: 700));
    });
  }

  @override
  Widget build(BuildContext context) {
    const specs = [
      DoodleSpec(Shape.paperclip, W.yellow, 0.20, 0.34, 58, angle: -0.6, delayMs: 500),
      DoodleSpec(Shape.loop, W.lavender, 0.18, 0.56, 64, angle: 0.2, delayMs: 650),
      DoodleSpec(Shape.dot, W.teal, 0.34, 0.28, 20, delayMs: 800),
      DoodleSpec(Shape.ring, W.teal, 0.12, 0.66, 26, delayMs: 900),
      DoodleSpec(Shape.triangle, W.lavender, 0.80, 0.32, 34, angle: -0.4, delayMs: 700),
      DoodleSpec(Shape.wave, W.lavender, 0.74, 0.40, 54, delayMs: 850),
      DoodleSpec(Shape.paperclip, W.teal, 0.84, 0.60, 52, angle: 0.5, delayMs: 950),
      DoodleSpec(Shape.dot, W.yellow, 0.70, 0.66, 18, delayMs: 1050),
    ];
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: W.purple,
        body: Stack(
          children: [
            const Positioned.fill(child: DoodleField(specs)),
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Pop(
                    delayMs: 200,
                    duration: const Duration(milliseconds: 1100),
                    child: Image.asset('assets/images/logo_white.png', width: 200),
                  ),
                  const SizedBox(height: 22),
                  const Reveal(
                    baseDelayMs: 1100,
                    child: Text(
                      'أبدِع. تواصَل. انتشِر.',
                      style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ───────────────────────── الترحيب ─────────────────────────

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _drift = AnimationController(vsync: this, duration: const Duration(seconds: 14))
    ..repeat(reverse: true);

  @override
  void dispose() {
    _drift.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: W.bg,
        body: Column(
          children: [
            Expanded(
              flex: 9,
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(bottom: Radius.circular(44)),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    // النمط الملتوي يتحرك ببطء
                    AnimatedBuilder(
                      animation: _drift,
                      builder: (context, child) {
                        final t = Curves.easeInOut.transform(_drift.value);
                        return Transform.scale(
                          scale: 1.25,
                          child: Transform.translate(offset: Offset((t - 0.5) * 50, (t - 0.5) * 24), child: child),
                        );
                      },
                      child: Image.asset('assets/images/pattern.png', fit: BoxFit.cover),
                    ),
                    Center(
                      child: Pop(
                        delayMs: 250,
                        duration: const Duration(milliseconds: 1000),
                        child: Container(
                          padding: const EdgeInsets.only(bottom: 8),
                          decoration: BoxDecoration(color: W.lavender, borderRadius: BorderRadius.circular(34)),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 24),
                            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(34)),
                            child: Image.asset('assets/images/logo.png', width: 168),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              flex: 11,
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 26, 24, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Reveal(
                        index: 2,
                        child: Row(
                          children: [
                            const Expanded(child: Text('وصلة تربط فعاليتك\nبالفنان المناسب', style: T.display)),
                            Transform.translate(
                              offset: const Offset(0, -16),
                              child: const Doodle(Shape.loop, W.purple, size: 50, delayMs: 700),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Reveal(
                        index: 3,
                        child: Text(
                          'استقطب فنانين موثّقين، وقّع العقد وادفع بأمان — المبلغ محفوظ لدى وصلة حتى يتوثّق العمل.',
                          style: T.body,
                        ),
                      ),
                      const Spacer(),
                      Reveal(
                        index: 4,
                        child: PrimaryButton(
                          'إنشاء حساب مستقطب',
                          icon: Icons.arrow_back_rounded,
                          onPressed: () => push(context, const RegisterScreen()),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Reveal(
                        index: 5,
                        child: SecondaryButton(
                          'تصفّح الفنانين بدون تسجيل',
                          onPressed: () {
                            app.auth = AuthStatus.guest;
                            Navigator.of(context).pushReplacement(fadeRoute<void>(const HomeShell()));
                          },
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
    );
  }
}

// ───────────────────────── التسجيل ببيانات رسمية ─────────────────────────

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  int _step = 0;
  bool _forward = true;
  bool _company = app.isCompany;
  final _name = TextEditingController(text: app.name);
  final _idNo = TextEditingController();
  final _email = TextEditingController();
  final _org = TextEditingController(text: app.orgName);
  final _cr = TextEditingController();
  final _activity = TextEditingController();
  final List<TextEditingController> _phones = [TextEditingController()];
  final Set<String> _docs = {};

  static const _maxPhones = 4;
  static const _titles = ['نوع الحساب', 'البيانات الرسمية', 'مستندات التوثيق'];

  @override
  void initState() {
    super.initState();
    for (final p in app.phones) {
      if (_phones.first.text.isEmpty) {
        _phones.first.text = p;
      } else if (_phones.length < _maxPhones) {
        _phones.add(TextEditingController(text: p));
      }
    }
  }

  List<String> get _requiredDocs =>
      _company ? ['صورة هوية الممثل', 'السجل التجاري', 'خطاب التفويض'] : ['صورة الهوية أو الجواز'];

  bool get _stepValid {
    if (_step == 0) return true;
    if (_step == 1) {
      final base =
          _name.text.trim().length >= 3 && _idNo.text.trim().length >= 8 && _phones.first.text.trim().length >= 9;
      if (!_company) return base;
      return base && _org.text.trim().isNotEmpty && _cr.text.trim().length >= 8;
    }
    return _requiredDocs.every(_docs.contains);
  }

  void _go(int step) => setState(() {
    _forward = step > _step;
    _step = step;
  });

  void _next() {
    if (_step < 2) {
      _go(_step + 1);
      return;
    }
    app.isCompany = _company;
    app.name = _name.text.trim();
    app.orgName = _org.text.trim();
    app.phones = _phones.map((c) => c.text.trim()).where((t) => t.isNotEmpty).toList();
    app.auth = AuthStatus.pending;
    app.touch();
    Navigator.of(
      context,
    ).pushAndRemoveUntil(MaterialPageRoute<void>(builder: (_) => const ReviewStatusScreen()), (r) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          HeroHeader(
            back: true,
            color: const [W.purple, W.yellow, W.teal][_step],
            doodles: const [Doodles.onPurple, Doodles.onYellow, Doodles.onTeal][_step],
            eyebrow: 'الخطوة ${_step + 1} من 3',
            title: _titles[_step],
            key: ValueKey(_step),
            child: Row(
              children: [
                for (var i = 0; i < 3; i++)
                  Expanded(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 450),
                      curve: Curves.easeOutCubic,
                      height: 7,
                      margin: const EdgeInsetsDirectional.only(end: 6),
                      decoration: BoxDecoration(
                        color: i <= _step
                            ? (_step == 0 ? Colors.white : W.purple)
                            : (_step == 0 ? Colors.white24 : Colors.white54),
                        borderRadius: BorderRadius.circular(9),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 380),
              switchInCurve: Curves.easeOutCubic,
              transitionBuilder: (child, a) {
                final dir = _forward ? -1.0 : 1.0; // RTL: التالي يدخل من اليسار
                return FadeTransition(
                  opacity: a,
                  child: SlideTransition(
                    position: Tween(begin: Offset(0.15 * dir, 0), end: Offset.zero).animate(a),
                    child: child,
                  ),
                );
              },
              child: ListView(
                key: ValueKey(_step),
                padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
                children: [
                  if (_step == 0) ..._typeStep(),
                  if (_step == 1) ..._dataStep(),
                  if (_step == 2) ..._docsStep(),
                ],
              ),
            ),
          ),
          BottomBar(
            children: [
              PrimaryButton(
                _step == 2 ? 'إرسال للمراجعة' : 'التالي',
                icon: _step == 2 ? Icons.send_rounded : Icons.arrow_back_rounded,
                onPressed: _stepValid ? _next : null,
              ),
            ],
          ),
        ],
      ),
    );
  }

  // الخطوة ١
  List<Widget> _typeStep() => [
    const Reveal(child: Text('كيف راح تستقطب؟', style: T.h2)),
    const Reveal(index: 1, child: Text('نوع الحساب يحدد المستندات المطلوبة للتوثيق.', style: T.small)),
    const SizedBox(height: 18),
    Reveal(
      index: 2,
      child: _typeCard(false, Icons.person_rounded, 'فرد', 'هوية وطنية أو جواز مطابق لاسم الحساب', Shape.loop),
    ),
    const SizedBox(height: 14),
    Reveal(
      index: 3,
      child: _typeCard(
        true,
        Icons.apartment_rounded,
        'شركة أو ممثل جهة',
        'هوية الممثل + بيانات المنشأة والنشاط والسجل التجاري',
        Shape.paperclip,
      ),
    ),
  ];

  Widget _typeCard(bool company, IconData icon, String title, String sub, Shape shape) {
    final sel = _company == company;
    return Pressable(
      onTap: () => setState(() {
        _company = company;
        _docs.clear();
      }),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
        padding: EdgeInsets.only(bottom: sel ? 6 : 0),
        decoration: BoxDecoration(color: W.lavender, borderRadius: BorderRadius.circular(26)),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(color: sel ? W.purple : Colors.white, borderRadius: BorderRadius.circular(26)),
          child: Row(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: sel ? Colors.white : W.purpleSoft,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(icon, color: W.purple, size: 28),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: T.h3.copyWith(color: sel ? Colors.white : W.ink, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 2),
                    Text(sub, style: T.small.copyWith(color: sel ? Colors.white70 : W.grey)),
                  ],
                ),
              ),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: sel
                    ? Doodle(shape, W.yellow, key: const ValueKey('on'), size: 34)
                    : const Icon(Icons.circle_outlined, key: ValueKey('off'), color: W.line),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // الخطوة ٢
  List<Widget> _dataStep() => [
    Labeled(
      'الاسم كما في الهوية',
      required: true,
      child: TextField(controller: _name, onChanged: (_) => setState(() {})),
    ),
    Labeled(
      'رقم الهوية / الجواز',
      required: true,
      child: TextField(controller: _idNo, keyboardType: TextInputType.number, onChanged: (_) => setState(() {})),
    ),
    AnimatedSize(
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
      child: _company
          ? Column(
              children: [
                Labeled(
                  'اسم المنشأة / الجهة',
                  required: true,
                  child: TextField(controller: _org, onChanged: (_) => setState(() {})),
                ),
                Labeled(
                  'رقم السجل التجاري',
                  required: true,
                  child: TextField(
                    controller: _cr,
                    keyboardType: TextInputType.number,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                Labeled('النشاط', child: TextField(controller: _activity)),
              ],
            )
          : const SizedBox(width: double.infinity),
    ),
    Labeled(
      'البريد الإلكتروني',
      child: TextField(controller: _email, keyboardType: TextInputType.emailAddress),
    ),
    const SizedBox(height: 4),
    WCard(
      layer: W.tealSoft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Doodle(Shape.wave, W.teal, size: 30),
              const SizedBox(width: 8),
              const Expanded(child: Text('أرقام التواصل', style: T.h3)),
              Pill('${_phones.length}/$_maxPhones', color: W.tealDeep, bg: W.tealSoft),
            ],
          ),
          const SizedBox(height: 4),
          const Text('أضف أكثر من رقم عشان الفنان ووصلة يوصلون لك يوم الإيفنت.', style: T.small),
          const SizedBox(height: 12),
          for (var i = 0; i < _phones.length; i++)
            Reveal(
              key: ObjectKey(_phones[i]),
              baseDelayMs: 0,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _phones[i],
                        keyboardType: TextInputType.phone,
                        textDirection: TextDirection.ltr,
                        textAlign: TextAlign.end,
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          fillColor: W.greySoft,
                          hintText: '05XXXXXXXX',
                          prefixIcon: const Icon(Icons.phone_rounded, color: W.purple, size: 20),
                          suffixIcon: i == 0
                              ? const Padding(
                                  padding: EdgeInsets.all(10),
                                  child: Pill('أساسي', color: W.tealDeep, bg: W.tealSoft),
                                )
                              : null,
                        ),
                      ),
                    ),
                    if (i > 0) ...[
                      const SizedBox(width: 8),
                      RoundIconButton(
                        Icons.delete_outline_rounded,
                        color: W.danger,
                        bg: W.dangerSoft,
                        onTap: () => setState(() => _phones.removeAt(i)),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          if (_phones.length < _maxPhones)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: () => setState(() => _phones.add(TextEditingController())),
                icon: const Icon(Icons.add_circle_rounded),
                label: const Text('إضافة رقم آخر'),
              ),
            ),
        ],
      ),
    ),
  ];

  // الخطوة ٣
  List<Widget> _docsStep() => [
    const Reveal(child: Text('ارفع المستندات', style: T.h2)),
    const Reveal(
      index: 1,
      child: Text('يراجعها فريق وصلة ويعتمد الحساب. الاسم لازم يطابق اسم الحساب.', style: T.small),
    ),
    const SizedBox(height: 18),
    for (var i = 0; i < _requiredDocs.length; i++)
      Reveal(
        index: i + 2,
        child: Padding(padding: const EdgeInsets.only(bottom: 12), child: _docTile(_requiredDocs[i])),
      ),
    const SizedBox(height: 6),
    const Notice('بياناتك تُستخدم للتوثيق فقط ولا تظهر للفنانين.', icon: Icons.lock_rounded),
  ];

  Widget _docTile(String d) {
    final done = _docs.contains(d);
    return WCard(
      onTap: () => setState(() => done ? _docs.remove(d) : _docs.add(d)),
      layer: done ? W.teal : null,
      child: Row(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: 52,
            height: 52,
            decoration: BoxDecoration(color: done ? W.teal : W.greySoft, borderRadius: BorderRadius.circular(18)),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 350),
              transitionBuilder: (c, a) => ScaleTransition(
                scale: CurvedAnimation(parent: a, curve: Curves.elasticOut),
                child: c,
              ),
              child: Icon(
                done ? Icons.check_rounded : Icons.cloud_upload_rounded,
                key: ValueKey(done),
                color: done ? Colors.white : W.grey,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(d, style: T.h3),
                Text(done ? 'تم الإرفاق — اضغط للإزالة' : 'اضغط للرفع (صورة أو PDF)', style: T.small),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ───────────────────────── حالة مراجعة الأدمن ─────────────────────────

class ReviewStatusScreen extends StatelessWidget {
  const ReviewStatusScreen({super.key});

  void _enter(BuildContext context) {
    Navigator.of(context).pushAndRemoveUntil(fadeRoute<void>(const HomeShell()), (r) => false);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        final rejected = app.auth == AuthStatus.rejected;
        final approved = app.auth == AuthStatus.approved;
        if (approved) {
          return CelebrationScreen(
            color: W.purple,
            icon: Icons.verified_rounded,
            title: 'تم اعتماد حسابك',
            text: 'تقدر الحين تستقطب الفنانين، تنشر الفرص، وتوقّع العقود داخل وصلة.',
            button: 'يلا نبدأ',
            onDone: () => _enter(context),
          );
        }
        final color = rejected ? W.danger : W.yellow;
        return Scaffold(
          body: ListView(
            padding: EdgeInsets.zero,
            children: [
              HeroHeader(
                color: rejected ? W.lavender : W.yellow,
                doodles: rejected ? Doodles.onLavender : Doodles.onYellow,
                eyebrow: 'حالة التوثيق',
                title: rejected ? 'نحتاج تصحيح بعض البيانات' : 'حسابك قيد المراجعة',
                subtitle: rejected
                    ? 'الاسم في المستند لا يطابق اسم الحساب. صحّح البيانات وأعد الإرسال.'
                    : 'فريق وصلة يراجع بياناتك ومستنداتك. نرسل لك إشعار أول ما يُعتمد الحساب.',
                child: Center(
                  child: _Orbit(color: color, rejected: rejected),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Reveal(
                      index: 2,
                      child: WCard(
                        child: Column(
                          children: [
                            _row('استلام البيانات والمستندات', 2, 0),
                            _row('مراجعة الأدمن', rejected ? 3 : 1, 1),
                            _row('اعتماد الحساب', 0, 2),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    if (!rejected)
                      const Reveal(
                        index: 3,
                        child: Notice('إلى أن يُعتمد الحساب تقدر تتصفح الفنانين، لكن الاستقطاب ونشر الفرص مقفلة.'),
                      ),
                    const SizedBox(height: 22),
                    Reveal(
                      index: 4,
                      child: rejected
                          ? PrimaryButton(
                              'تصحيح البيانات',
                              icon: Icons.edit_rounded,
                              onPressed: () => push(context, const RegisterScreen()),
                            )
                          : PrimaryButton('تصفّح الفنانين', onPressed: () => _enter(context)),
                    ),
                    const SizedBox(height: 28),
                    const Text('للتجربة فقط — محاكاة قرار الأدمن', style: T.small),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: SecondaryButton(
                            'اعتماد',
                            color: W.teal,
                            onPressed: () {
                              app.auth = AuthStatus.approved;
                              app.touch();
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: SecondaryButton(
                            'طلب تصحيح',
                            color: W.danger,
                            onPressed: () {
                              app.auth = AuthStatus.rejected;
                              app.touch();
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// state: 0 قادم، 1 جارٍ، 2 تم، 3 مرفوض
  Widget _row(String text, int state, int i) {
    const icons = [Icons.more_horiz_rounded, Icons.hourglass_top_rounded, Icons.check_rounded, Icons.close_rounded];
    const colors = [Color(0xFFDADCE2), W.yellow, W.teal, W.danger];
    final circle = Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(color: colors[state], shape: BoxShape.circle),
      child: Icon(icons[state], color: Colors.white, size: 19),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          state == 1 ? Pulse(color: W.yellow, size: 34, child: circle) : Pop(delayMs: 300 + i * 150, child: circle),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              text,
              style: T.body.copyWith(
                fontWeight: state == 1 ? FontWeight.w700 : FontWeight.w500,
                color: state == 0 ? W.grey : W.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// أشكال تدور حول أيقونة الحالة.
class _Orbit extends StatefulWidget {
  final Color color;
  final bool rejected;
  const _Orbit({required this.color, required this.rejected});

  @override
  State<_Orbit> createState() => _OrbitState();
}

class _OrbitState extends State<_Orbit> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(seconds: 9))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const shapes = [Shape.paperclip, Shape.dot, Shape.triangle, Shape.ring];
    const colors = [W.purple, W.teal, Colors.white, W.purple];
    return SizedBox(
      width: 190,
      height: 150,
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, child) => Stack(
          alignment: Alignment.center,
          children: [
            for (var i = 0; i < shapes.length; i++)
              Transform.translate(
                offset: Offset(
                  math.cos(_c.value * math.pi * 2 + i * math.pi / 2) * 78,
                  math.sin(_c.value * math.pi * 2 + i * math.pi / 2) * 52,
                ),
                child: Doodle(shapes[i], colors[i], size: i == 0 ? 36 : 22, delayMs: 300 + i * 150, float: false),
              ),
            child!,
          ],
        ),
        child: Pop(
          delayMs: 150,
          child: Container(
            width: 92,
            height: 92,
            decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
            child: Icon(
              widget.rejected ? Icons.assignment_late_rounded : Icons.hourglass_top_rounded,
              size: 44,
              color: widget.rejected ? W.danger : W.purple,
            ),
          ),
        ),
      ),
    );
  }
}
