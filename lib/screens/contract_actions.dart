import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data.dart';
import '../theme.dart';
import '../widgets.dart';
import 'celebrate.dart';

// ───────────────────────── الدفع (خيار واحد: احتجاز لدى وصلة) ─────────────────────────

class PaymentScreen extends StatefulWidget {
  final Contract contract;
  const PaymentScreen(this.contract, {super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final _card = TextEditingController();
  final _exp = TextEditingController();
  final _cvv = TextEditingController();
  bool _busy = false;
  bool _failed = false;
  bool _simulateFail = false;

  bool get _valid => _card.text.replaceAll(' ', '').length >= 12 && _exp.text.length >= 4 && _cvv.text.length >= 3;

  Future<void> _pay() async {
    setState(() {
      _busy = true;
      _failed = false;
    });
    await Future<void>.delayed(const Duration(milliseconds: 1800));
    if (!mounted) return;
    if (_simulateFail) {
      HapticFeedback.heavyImpact();
      setState(() {
        _busy = false;
        _failed = true;
      });
      return;
    }
    final c = widget.contract;
    app.pay(c);
    final opp = app.oppById(c.oppId);
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => CelebrationScreen(
          icon: Icons.lock_rounded,
          title: 'تم الدفع والمبلغ محتجز',
          text: '${money(c.price)} محفوظة لدى وصلة، وأُضيف العقد لجدول ${c.artist.name}. يُصرف المبلغ بعد توثيق العمل.',
          button: 'متابعة العقد',
          extra: opp != null && opp.status == OppStatus.closed
              ? Notice(
                  'اكتمل عدد الفنانين المطلوب في «${opp.title}» فأُغلقت الفرصة تلقائياً.',
                  kind: NoticeKind.success,
                )
              : null,
        ),
      ),
    );
  }

  String get _masked {
    final digits = _card.text.replaceAll(' ', '');
    final b = StringBuffer();
    for (var i = 0; i < 16; i++) {
      if (i > 0 && i % 4 == 0) b.write('  ');
      b.write(i < digits.length ? digits[i] : '•');
    }
    return b.toString();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.contract;
    final steps = [
      (Icons.credit_card_rounded, 'تدفع كامل المبلغ الآن', 'قبل موعد الإيفنت، لحساب وصلة.', W.purple),
      (Icons.lock_rounded, 'وصلة تحتجز المبلغ', 'ما يوصل للفنان أي مبلغ قبل تنفيذ العمل.', W.lavender),
      (Icons.photo_camera_rounded, 'توثيق العمل من الطرفين', 'أنت والفنان ترفعون تصوير العمل بعد انتهائه.', W.teal),
      (Icons.payments_rounded, 'يُصرف المبلغ للفنان', 'بعد اكتمال التوثيق فقط ويُقفل التعاقد.', W.yellow),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('الدفع')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          // بطاقة دفع بهوية وصلة تتحدّث أثناء الكتابة
          Reveal(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              padding: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: _failed ? const Color(0xFFA83434) : W.lavender,
                borderRadius: BorderRadius.circular(28),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(28),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  height: 190,
                  color: _failed ? W.danger : W.purple,
                  child: Stack(
                    children: [
                      const PositionedDirectional(
                        start: -10,
                        bottom: -14,
                        child: Doodle(Shape.spiral, W.lavender, size: 110),
                      ),
                      const PositionedDirectional(
                        end: 70,
                        top: 18,
                        child: Doodle(Shape.dot, W.teal, size: 18, delayMs: 200),
                      ),
                      const PositionedDirectional(
                        end: 16,
                        bottom: 54,
                        child: Doodle(Shape.wave, W.yellow, size: 54, delayMs: 300),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Image.asset('assets/images/logo_white.png', height: 24),
                                const Spacer(),
                                CountUp(
                                  c.price,
                                  format: money,
                                  style: T.h2.copyWith(color: Colors.white),
                                ),
                              ],
                            ),
                            const Spacer(),
                            Directionality(
                              textDirection: TextDirection.ltr,
                              child: Text(
                                _masked,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 19,
                                  letterSpacing: 1,
                                  fontWeight: FontWeight.w600,
                                  fontFamily: 'ReadexProLatin',
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    '${c.title} · ${c.artist.name}',
                                    style: T.small.copyWith(color: Colors.white70),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                Text(
                                  _exp.text.isEmpty ? 'MM/YY' : _exp.text,
                                  style: const TextStyle(color: Colors.white, fontFamily: 'ReadexProLatin'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Reveal(
            index: 1,
            child: TextField(
              controller: _card,
              keyboardType: TextInputType.number,
              textDirection: TextDirection.ltr,
              textAlign: TextAlign.end,
              maxLength: 16,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                hintText: 'رقم البطاقة',
                counterText: '',
                prefixIcon: Icon(Icons.credit_card_rounded, color: W.purple),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Reveal(
            index: 2,
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _exp,
                    keyboardType: TextInputType.datetime,
                    textDirection: TextDirection.ltr,
                    textAlign: TextAlign.end,
                    maxLength: 5,
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(hintText: 'MM/YY', counterText: ''),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _cvv,
                    keyboardType: TextInputType.number,
                    obscureText: true,
                    textDirection: TextDirection.ltr,
                    textAlign: TextAlign.end,
                    maxLength: 4,
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(hintText: 'CVV', counterText: ''),
                  ),
                ),
              ],
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 300),
            child: _failed
                ? const Padding(
                    padding: EdgeInsets.only(top: 14),
                    child: Notice(
                      'ما انخصم أي مبلغ والعقد لم يُضف لجدول الفنان. تأكد من بيانات البطاقة أو الرصيد وحاول مرة ثانية. إذا كان الخلل من وصلة أو البنك نعالجه ونبلغك.',
                      title: 'لم يكتمل الدفع',
                      kind: NoticeKind.danger,
                    ),
                  )
                : const SizedBox(width: double.infinity),
          ),
          const SectionTitle('كيف يتم الدفع؟', underline: W.lavender),
          for (final (i, s) in steps.indexed)
            Reveal(index: i + 3, child: _step(s.$1, s.$2, s.$3, s.$4, i < steps.length - 1)),
          const SizedBox(height: 10),
          Row(
            children: [
              const Expanded(child: Text('للتجربة فقط — محاكاة فشل الدفع', style: T.small)),
              Switch(value: _simulateFail, onChanged: (v) => setState(() => _simulateFail = v)),
            ],
          ),
        ],
      ),
      bottomNavigationBar: BottomBar(
        children: [
          PrimaryButton(
            _failed ? 'إعادة المحاولة' : 'ادفع ${money(c.price)} واحتجزها لدى وصلة',
            icon: Icons.lock_rounded,
            busy: _busy,
            onPressed: _valid && !_busy ? _pay : null,
          ),
        ],
      ),
    );
  }

  Widget _step(IconData icon, String title, String sub, Color c, bool line) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Column(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(14)),
              child: Icon(icon, color: c == W.yellow ? W.ink : Colors.white, size: 20),
            ),
            if (line)
              Expanded(
                child: Container(
                  width: 3,
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  decoration: BoxDecoration(color: W.line, borderRadius: BorderRadius.circular(3)),
                ),
              ),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 16, top: 2),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: T.h3.copyWith(fontWeight: FontWeight.w700)),
                Text(sub, style: T.small),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

// ───────────────────────── التوثيق ─────────────────────────

class DocumentationScreen extends StatefulWidget {
  final Contract contract;
  const DocumentationScreen(this.contract, {super.key});

  @override
  State<DocumentationScreen> createState() => _DocumentationScreenState();
}

class _DocumentationScreenState extends State<DocumentationScreen> {
  final List<int> _items = [];
  int _next = 0;
  static const _tints = [W.lavender, W.teal, W.yellow, W.purple];
  static const _shapes = [Shape.loop, Shape.spiral, Shape.zigzag, Shape.wave];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          const HeroHeader(
            back: true,
            color: W.teal,
            doodles: Doodles.onTeal,
            eyebrow: 'توثيق العمل',
            title: 'صوّر العمل المنفّذ',
            subtitle: 'صور أو فيديو قصير يثبت التنفيذ. الفنان يرفع توثيقه من جهته.',
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                GridView.count(
                  crossAxisCount: 3,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  children: [
                    for (final id in _items)
                      Pop(
                        key: ValueKey(id),
                        duration: const Duration(milliseconds: 600),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                color: _tints[id % _tints.length].withValues(alpha: 0.28),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              alignment: Alignment.center,
                              child: Doodle(_shapes[id % _shapes.length], _tints[id % _tints.length], size: 48),
                            ),
                            PositionedDirectional(
                              top: 6,
                              end: 6,
                              child: GestureDetector(
                                onTap: () => setState(() => _items.remove(id)),
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                                  child: const Icon(Icons.close_rounded, size: 15, color: W.grey),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    if (_items.length < 9)
                      Pressable(
                        onTap: () => setState(() => _items.add(_next++)),
                        scale: 0.92,
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: W.lavender, width: 2),
                          ),
                          child: const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.add_a_photo_rounded, color: W.purple, size: 28),
                              SizedBox(height: 4),
                              Text(
                                'إضافة',
                                style: TextStyle(fontWeight: FontWeight.w700, color: W.purple),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 18),
                const Notice(
                  'بعد اكتمال التوثيق من الطرفين يُصرف المبلغ المحتجز للفنان ويُقفل التعاقد. قبل كذا: لا إقفال ولا صرف.',
                  icon: Icons.lock_rounded,
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomBar(
        children: [
          PrimaryButton(
            _items.isEmpty ? 'إرسال التوثيق' : 'إرسال ${_items.length} ملفات',
            icon: Icons.cloud_upload_rounded,
            onPressed: _items.isEmpty
                ? null
                : () {
                    app.submitDocs(widget.contract, _items.length);
                    Navigator.of(context).pop();
                    toast(context, 'تم رفع توثيقك');
                  },
          ),
        ],
      ),
    );
  }
}

// ───────────────────────── الريفيو بعد الإقفال ─────────────────────────

const List<String> kOneStarReasons = [
  'لم يلتزم بالوقت',
  'جودة العمل أقل من المتفق',
  'لم يلتزم ببنود العقد',
  'سوء تعامل',
  'سبب آخر',
];

class ReviewScreen extends StatefulWidget {
  final Contract contract;
  const ReviewScreen(this.contract, {super.key});

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  int _stars = 0;
  String? _reason;
  final _text = TextEditingController();

  bool get _oneStar => _stars == 1;

  /// نجمة واحدة = لازم سبب + توضيح مكتوب.
  bool get _valid {
    if (_stars == 0) return false;
    if (_oneStar) return _reason != null && _text.text.trim().length >= 10;
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.contract;
    const hints = ['اختر عدد النجوم', 'سيئ', 'مقبول', 'جيد', 'جيد جداً', 'ممتاز'];
    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          HeroHeader(
            back: true,
            color: W.yellow,
            doodles: Doodles.onYellow,
            eyebrow: c.title,
            title: 'كيف كانت تجربتك مع ${c.artist.name}؟',
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var i = 1; i <= 5; i++)
                        GestureDetector(
                          onTap: () {
                            HapticFeedback.selectionClick();
                            setState(() {
                              _stars = i;
                              if (i != 1) _reason = null;
                            });
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 3),
                            child: AnimatedScale(
                              scale: i <= _stars ? 1.15 : 1,
                              duration: Duration(milliseconds: 300 + i * 60),
                              curve: Curves.elasticOut,
                              child: AnimatedSwitcher(
                                duration: const Duration(milliseconds: 250),
                                transitionBuilder: (child, a) => RotationTransition(
                                  turns: Tween<double>(begin: 0.6, end: 1).animate(a),
                                  child: ScaleTransition(scale: a, child: child),
                                ),
                                child: Icon(
                                  i <= _stars ? Icons.star_rounded : Icons.star_outline_rounded,
                                  key: ValueKey(i <= _stars),
                                  size: 46,
                                  color: i <= _stars ? W.yellow : const Color(0xFFD5D7DE),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    child: Text(
                      hints[_stars],
                      key: ValueKey(_stars),
                      style: T.h3.copyWith(color: _oneStar ? W.danger : W.purple, fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AnimatedSize(
                  duration: const Duration(milliseconds: 400),
                  curve: Curves.easeOutCubic,
                  child: _oneStar
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Reveal(
                              baseDelayMs: 0,
                              child: Notice(
                                'تقييم النجمة الواحدة يأثر على الفنان، فلازم تختار السبب وتوضّحه كتابياً.',
                                title: 'السبب إلزامي',
                                kind: NoticeKind.warning,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Labeled(
                              'سبب التقييم',
                              required: true,
                              child: Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  for (final (i, r) in kOneStarReasons.indexed)
                                    Reveal(
                                      index: i,
                                      baseDelayMs: 100,
                                      dy: 10,
                                      child: ChoiceChip(
                                        label: Text(r, style: TextStyle(color: _reason == r ? Colors.white : W.ink)),
                                        selected: _reason == r,
                                        selectedColor: W.danger,
                                        onSelected: (_) => setState(() => _reason = r),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        )
                      : const SizedBox(width: double.infinity),
                ),
                Labeled(
                  _oneStar ? 'وضّح اللي صار (10 أحرف على الأقل)' : 'اكتب ريفيو (اختياري)',
                  required: _oneStar,
                  child: TextField(
                    controller: _text,
                    maxLines: 5,
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(hintText: 'شاركنا تجربتك مع الفنان…'),
                  ),
                ),
                const Notice('الريفيو يُنشر في حساب الفنان ويظهر لكل المستقطبين كنص فقط بدون صور.'),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomBar(
        children: [
          PrimaryButton(
            'نشر الريفيو',
            icon: Icons.send_rounded,
            onPressed: !_valid
                ? null
                : () {
                    app.addReview(
                      c,
                      Review(
                        app.name.isEmpty ? 'مستقطب' : app.name,
                        _stars,
                        _text.text.trim(),
                        DateTime.now(),
                        reason: _oneStar ? _reason : null,
                      ),
                    );
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute<void>(
                        builder: (_) => CelebrationScreen(
                          color: W.teal,
                          icon: Icons.star_rounded,
                          title: 'شكراً على الريفيو',
                          text: 'نُشر تقييمك في حساب ${c.artist.name} ويساعد المستقطبين الجايين يختارون صح.',
                        ),
                      ),
                    );
                  },
          ),
        ],
      ),
    );
  }
}

// ───────────────────────── الإلغاء (حتى قبل الإيفنت بـ ٤ أيام) ─────────────────────────

class CancelScreen extends StatefulWidget {
  final Contract contract;
  const CancelScreen(this.contract, {super.key});

  @override
  State<CancelScreen> createState() => _CancelScreenState();
}

class _CancelScreenState extends State<CancelScreen> {
  String? _reason;
  final _note = TextEditingController();
  static const _reasons = ['تغيّر موعد الإيفنت', 'إلغاء الإيفنت', 'تغيّر الميزانية', 'اتفقت مع فنان آخر', 'سبب آخر'];

  @override
  Widget build(BuildContext context) {
    final c = widget.contract;
    final left = daysUntil(c.date);
    final allowed = canCancelOn(c.date);
    final paid = c.status == CStatus.paid;

    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          HeroHeader(
            back: true,
            color: allowed ? W.lavender : W.yellow,
            doodles: allowed ? Doodles.onLavender : Doodles.onYellow,
            eyebrow: 'إلغاء التعاقد',
            title: c.title,
            subtitle: fmtDate(c.date),
            child: Center(
              child: _DaysRing(left: left, allowed: allowed),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!allowed)
                  const Reveal(
                    child: Notice(
                      'الإلغاء مسموح كحد أقصى قبل الإيفنت بـ $kCancelMinDays أيام، عشان الفنان حجز الموعد في جدوله. '
                      'إذا عندك ظرف قاهر أو خلاف مع الفنان افتح بلاغ ويراجعه فريق وصلة.',
                      title: 'انتهت مهلة الإلغاء',
                      kind: NoticeKind.danger,
                    ),
                  )
                else ...[
                  Reveal(
                    child: Notice(
                      paid
                          ? 'يُرد لك المبلغ المحتجز كاملاً (${money(c.price)}) لأن المبلغ ما يوصل للفنان قبل التوثيق.'
                          : 'لم تدفع بعد، فالإلغاء بدون أي مبالغ.',
                      title: 'تسوية الإلغاء',
                      kind: NoticeKind.success,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Reveal(
                    index: 1,
                    child: Labeled(
                      'سبب الإلغاء',
                      required: true,
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final r in _reasons)
                            ChoiceChip(
                              label: Text(r, style: TextStyle(color: _reason == r ? Colors.white : W.ink)),
                              selected: _reason == r,
                              onSelected: (_) => setState(() => _reason = r),
                            ),
                        ],
                      ),
                    ),
                  ),
                  Reveal(
                    index: 2,
                    child: Labeled('ملاحظة للفنان (اختياري)', child: TextField(controller: _note, maxLines: 3)),
                  ),
                  Reveal(
                    index: 3,
                    child: Pill(
                      'آخر يوم للإلغاء: ${fmtDate(c.date.subtract(const Duration(days: kCancelMinDays)))}',
                      icon: Icons.event_busy_rounded,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomBar(
        children: [
          if (allowed)
            PrimaryButton(
              'تأكيد الإلغاء',
              color: W.danger,
              icon: Icons.block_rounded,
              onPressed: _reason == null
                  ? null
                  : () {
                      app.cancel(c, _reason!);
                      Navigator.of(context).pop();
                      toast(context, 'أُلغي التعاقد');
                    },
            )
          else
            PrimaryButton(
              'فتح بلاغ لفريق وصلة',
              icon: Icons.flag_rounded,
              onPressed: () =>
                  Navigator.of(context).pushReplacement(MaterialPageRoute<void>(builder: (_) => ReportScreen(c))),
            ),
        ],
      ),
    );
  }
}

/// حلقة الأيام المتبقية على الإيفنت مقارنة بمهلة الإلغاء.
class _DaysRing extends StatelessWidget {
  final int left;
  final bool allowed;
  const _DaysRing({required this.left, required this.allowed});

  @override
  Widget build(BuildContext context) {
    final target = (left / 14).clamp(0.05, 1.0);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: target),
      duration: const Duration(milliseconds: 1200),
      curve: Curves.easeOutCubic,
      builder: (context, v, _) => SizedBox(
        width: 150,
        height: 150,
        child: CustomPaint(
          painter: _RingPainter(v, allowed ? W.purple : W.danger),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('${math.max(left, 0)}', style: T.display.copyWith(fontSize: 44, height: 1.1)),
                Text(
                  'يوم على الإيفنت',
                  style: T.small.copyWith(color: W.ink, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double v;
  final Color color;
  _RingPainter(this.v, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final r = Rect.fromLTWH(8, 8, size.width - 16, size.height - 16);
    final base = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14;
    canvas.drawOval(r, Paint()..color = Colors.white.withValues(alpha: 0.6));
    canvas.drawArc(r, 0, math.pi * 2, false, base);
    canvas.drawArc(
      r,
      -math.pi / 2,
      math.pi * 2 * v,
      false,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 14
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.v != v || old.color != color;
}

// ───────────────────────── عدم الحضور والبلاغات ─────────────────────────

class ReportScreen extends StatefulWidget {
  final Contract contract;
  final bool noShow;
  const ReportScreen(this.contract, {super.key, this.noShow = false});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  static const _types = [
    (Icons.person_off_rounded, 'الفنان لم يحضر'),
    (Icons.handshake_rounded, 'خلاف على تنفيذ العمل'),
    (Icons.thunderstorm_rounded, 'ظرف قاهر / عذر'),
    (Icons.more_horiz_rounded, 'أخرى'),
  ];
  late String _type = widget.noShow ? _types.first.$2 : _types[1].$2;
  final _text = TextEditingController();
  int _evidence = 0;

  bool get _valid => _text.text.trim().length >= 10;

  @override
  Widget build(BuildContext context) {
    final c = widget.contract;
    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          HeroHeader(
            back: true,
            color: W.lavender,
            doodles: Doodles.onLavender,
            eyebrow: 'فتح بلاغ',
            title: c.title,
            subtitle: '${c.artist.name} · ${fmtDate(c.date)}',
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('نوع البلاغ', style: T.h3),
                const SizedBox(height: 10),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 1.6,
                  children: [
                    for (final (i, t) in _types.indexed)
                      Reveal(
                        index: i,
                        child: Pressable(
                          onTap: () => setState(() => _type = t.$2),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 280),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: _type == t.$2 ? W.purple : Colors.white,
                              borderRadius: BorderRadius.circular(22),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Icon(t.$1, color: _type == t.$2 ? W.yellow : W.purple, size: 26),
                                Text(
                                  t.$2,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                    color: _type == t.$2 ? Colors.white : W.ink,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 18),
                Labeled(
                  'اشرح اللي صار',
                  required: true,
                  child: TextField(
                    controller: _text,
                    maxLines: 5,
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(hintText: 'التفاصيل، الوقت، محاولات التواصل…'),
                  ),
                ),
                Labeled(
                  'الأدلة (صور، محادثات)',
                  child: PickerTile(
                    icon: Icons.attach_file_rounded,
                    text: _evidence == 0 ? 'إرفاق أدلة' : '$_evidence مرفقات — اضغط لإضافة المزيد',
                    placeholder: _evidence == 0,
                    onTap: () => setState(() => _evidence++),
                  ),
                ),
                if (c.amountHeld) ...[
                  Notice(
                    'المبلغ (${money(c.price)}) يبقى محتجزاً لدى وصلة إلى أن يصدر قرار الأدمن. '
                    'إذا ثبت عدم الحضور يُرد لك كاملاً ويُحظر الفنان بعد التحقق.',
                    title: 'مبلغك محفوظ',
                    icon: Icons.lock_rounded,
                  ),
                  const SizedBox(height: 10),
                ],
                const Notice(
                  'الأدمن يراجع الأدلة وعذر الطرف الآخر قبل القرار. عدم مشاركة الفنان لموقعه وحده لا يثبت التخلّف.',
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomBar(
        children: [
          PrimaryButton(
            'إرسال البلاغ',
            icon: Icons.flag_rounded,
            color: W.danger,
            onPressed: !_valid
                ? null
                : () {
                    app.openReport(c, Report(_type, _text.text.trim(), _evidence, DateTime.now()));
                    Navigator.of(context).pop();
                    toast(context, 'استلمنا بلاغك — يراجعه فريق وصلة');
                  },
          ),
        ],
      ),
    );
  }
}
