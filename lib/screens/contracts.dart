import 'package:flutter/material.dart';

import '../data.dart';
import '../theme.dart';
import '../widgets.dart';
import 'chat.dart';
import 'contract_actions.dart';
import 'map_picker.dart';

// ───────────────────────── قائمة العقود ─────────────────────────

class ContractsTab extends StatefulWidget {
  const ContractsTab({super.key});

  @override
  State<ContractsTab> createState() => _ContractsTabState();
}

class _ContractsTabState extends State<ContractsTab> {
  int _filter = 0;

  bool _match(Contract c) {
    final ended = c.status == CStatus.cancelled || c.status == CStatus.rejected;
    if (_filter == 1) return c.status == CStatus.closed;
    if (_filter == 2) return ended;
    return c.status != CStatus.closed && !ended;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        final list = app.contracts.where(_match).toList();
        final held = app.contracts.where((c) => c.amountHeld).fold<double>(0, (a, c) => a + c.price);
        return ListView(
          padding: EdgeInsets.only(bottom: bottomGap(context)),
          children: [
            HeroHeader(
              color: W.teal,
              doodles: Doodles.onTeal,
              eyebrow: 'العقود',
              title: 'كل تعاقد من التوقيع للإقفال',
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22)),
                child: Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(color: W.purple, borderRadius: BorderRadius.circular(16)),
                      child: const Icon(Icons.lock_rounded, color: Colors.white),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('محتجز لدى وصلة', style: T.small),
                          CountUp(
                            held,
                            format: money,
                            style: T.h2.copyWith(color: W.purple),
                          ),
                        ],
                      ),
                    ),
                    const Text('يُصرف بعد\nالتوثيق', style: T.small, textAlign: TextAlign.end),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 6),
              child: SegmentTabs(
                labels: const ['النشطة', 'المكتملة', 'الملغاة'],
                index: _filter,
                onChanged: (i) => setState(() => _filter = i),
              ),
            ),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: Column(
                key: ValueKey(_filter),
                children: [
                  const SizedBox(height: 10),
                  if (list.isEmpty)
                    const EmptyState(
                      Icons.description_rounded,
                      'لا توجد عقود هنا',
                      'تبدأ العقود من محادثتك مع الفنان.',
                    ),
                  for (final (i, c) in list.indexed)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
                      child: Reveal(index: i, child: _ContractCard(c)),
                    ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ContractCard extends StatelessWidget {
  final Contract c;
  const _ContractCard(this.c);

  @override
  Widget build(BuildContext context) {
    final s = statusStyle(c.status);
    return WCard(
      onTap: () => push(context, ContractDetailScreen(c)),
      padding: EdgeInsets.zero,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: 8,
              decoration: BoxDecoration(
                color: s.color == W.grey ? W.line : s.color,
                borderRadius: const BorderRadiusDirectional.horizontal(start: Radius.circular(26)),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 16, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Align(alignment: AlignmentDirectional.centerStart, child: StatusPill(c.status)),
                        ),
                        if (c.status == CStatus.paid) Pill(whenText(c.date), icon: Icons.event_rounded),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(c.title, style: T.h3.copyWith(fontWeight: FontWeight.w700, fontSize: 16)),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Avatar(c.artist.name, size: 34),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                c.artist.name,
                                style: T.small.copyWith(color: W.ink, fontWeight: FontWeight.w600),
                              ),
                              Text('${fmtDate(c.date)} · ${c.place.city}', style: T.small),
                            ],
                          ),
                        ),
                        Text(
                          money(c.price),
                          style: T.h3.copyWith(color: W.purple, fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String whenText(DateTime d) {
  final n = daysUntil(d);
  if (n == 0) return 'اليوم';
  if (n == 1) return 'بكرة';
  if (n < 0) return 'انتهى الموعد';
  return 'بعد $n يوم';
}

// ───────────────────────── تحرير / تعديل العقد ─────────────────────────

class ContractFormScreen extends StatefulWidget {
  final Artist artist;
  final Opportunity? opp;
  final Contract? existing;
  const ContractFormScreen({super.key, required this.artist, this.opp, this.existing});

  @override
  State<ContractFormScreen> createState() => _ContractFormScreenState();
}

class _ContractFormScreenState extends State<ContractFormScreen> {
  late final TextEditingController _title;
  late final TextEditingController _price;
  late final TextEditingController _details;
  DateTime? _date;
  int _hours = 3;
  Place? _place;
  bool _agree = false;

  Contract? get _old => widget.existing;

  /// تعديل عقد موقّع (يحتاج موافقة الطرفين من جديد) وليس إعادة إرسال مسودة.
  bool get _editingSigned => _old != null && (_old!.status == CStatus.signed || _old!.status == CStatus.paid);

  @override
  void initState() {
    super.initState();
    final e = _old;
    final o = widget.opp;
    _title = TextEditingController(text: e?.title ?? o?.title ?? '');
    _price = TextEditingController(text: e != null ? e.price.round().toString() : (o?.budget.round().toString() ?? ''));
    _details = TextEditingController(text: e?.details ?? o?.description ?? '');
    _date = e?.date ?? o?.date;
    _hours = e?.hours ?? 3;
    _place = e?.place ?? o?.place ?? app.refPlace;
  }

  double get _priceValue => double.tryParse(_price.text.trim()) ?? 0;

  bool get _valid => _title.text.trim().isNotEmpty && _date != null && _place != null && _priceValue > 0 && _agree;

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final init = _date != null && _date!.isAfter(now) ? _date! : now.add(const Duration(days: 7));
    final d = await showDatePicker(
      context: context,
      initialDate: init,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (d != null) setState(() => _date = d);
  }

  Future<void> _pickPlace() async {
    final p = await push<Place>(context, MapPickerScreen(initial: _place));
    if (p != null) setState(() => _place = p);
  }

  void _submit() {
    final e = _old;
    if (e == null) {
      final c = Contract(
        app.nextId('c'),
        widget.artist,
        widget.opp?.id,
        _title.text.trim(),
        _date!,
        _hours,
        _priceValue,
        _details.text.trim(),
        _place!,
        CStatus.awaitingArtist,
      );
      app.sendContract(c);
      Navigator.of(context).pushReplacement(MaterialPageRoute<void>(builder: (_) => ContractDetailScreen(c)));
      return;
    }
    if (_editingSigned) {
      app.proposeEdit(e, ContractEdit(_date!, _hours, _priceValue, _details.text.trim(), _place!));
    } else {
      e
        ..title = _title.text.trim()
        ..date = _date!
        ..hours = _hours
        ..price = _priceValue
        ..details = _details.text.trim()
        ..place = _place!;
      app.sendContract(e);
    }
    Navigator.of(context).pop();
    toast(context, 'أُرسل للفنان — بانتظار موافقته');
  }

  @override
  Widget build(BuildContext context) {
    final e = _old;
    final place = _place;
    final diff = e == null ? 0.0 : _priceValue - e.price;
    final fields = <Widget>[
      if (e != null && e.artistNote != null) ...[
        Notice(e.artistNote!, title: 'طلب الفنان', kind: NoticeKind.warning, icon: Icons.edit_note_rounded),
        const SizedBox(height: 16),
      ],
      if (_editingSigned) ...[
        const Notice('أي تعديل على عقد موقّع يحتاج موافقة الطرفين من جديد، وبعدها يتحدّث جدول الفنان.'),
        const SizedBox(height: 16),
      ],
      Labeled(
        'عنوان العمل',
        required: true,
        child: TextField(controller: _title, enabled: !_editingSigned, onChanged: (_) => setState(() {})),
      ),
      Labeled(
        'تاريخ الإيفنت',
        required: true,
        child: PickerTile(
          icon: Icons.calendar_today_rounded,
          text: _date == null ? 'اختر التاريخ' : fmtDate(_date!),
          placeholder: _date == null,
          onTap: _pickDate,
        ),
      ),
      Labeled(
        'المدة',
        required: true,
        child: Counter(value: _hours, max: 24, unit: 'ساعات', onChanged: (v) => setState(() => _hours = v)),
      ),
      Labeled(
        'السعر الكامل (ر.س)',
        required: true,
        child: TextField(
          controller: _price,
          keyboardType: TextInputType.number,
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(
            hintText: '0',
            prefixIcon: Icon(Icons.payments_rounded, color: W.purple),
          ),
        ),
      ),
      AnimatedSize(
        duration: const Duration(milliseconds: 300),
        child: e != null && e.status == CStatus.paid && diff != 0
            ? Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Notice(
                  diff > 0
                      ? 'السعر زاد ${money(diff)}. بعد موافقة الفنان تدفع الفرق ويُحتجز مع المبلغ الأصلي لدى وصلة.'
                      : 'السعر نقص ${money(diff)}. بعد موافقة الفنان يُرد لك الفرق من المبلغ المحتجز.',
                  title: 'تسوية فرق المبلغ',
                  kind: NoticeKind.warning,
                ),
              )
            : const SizedBox(width: double.infinity),
      ),
      Labeled(
        'موقع الإيفنت على الخريطة',
        required: true,
        child: PickerTile(
          icon: Icons.location_on_rounded,
          text: place == null ? 'حدّد الموقع بالدبوس' : place.title,
          placeholder: place == null,
          onTap: _pickPlace,
        ),
      ),
      if (place != null) ...[
        MiniMap(place, height: 130),
        const SizedBox(height: 12),
        DistanceCompare(artist: widget.artist, place: place),
        const SizedBox(height: 16),
      ],
      Labeled(
        'تفاصيل العمل والبنود',
        child: TextField(
          controller: _details,
          maxLines: 5,
          decoration: const InputDecoration(hintText: 'المطلوب، الأدوات، التنقل، أي شروط متفق عليها…'),
        ),
      ),
      const Notice(
        'تدفع كامل المبلغ لوصلة قبل الموعد ويبقى محتجزاً، وما يوصل للفنان إلا بعد توثيق العمل من الطرفين.',
        title: 'طريقة الدفع',
        icon: Icons.lock_rounded,
      ),
      const SizedBox(height: 14),
      _SignBox(
        name: app.name.isEmpty ? 'المستقطب' : app.name,
        signed: _agree,
        onTap: () => setState(() => _agree = !_agree),
      ),
    ];
    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          HeroHeader(
            back: true,
            eyebrow: e == null ? 'عقد جديد' : 'تعديل العقد',
            title: e == null ? 'حرّر العقد مع ${widget.artist.name.split(' ').first}' : e.title,
            trailing: Avatar(widget.artist.name, size: 56),
            child: Row(
              children: [
                Pill(widget.artist.specialty, color: W.purple, bg: Colors.white),
                const SizedBox(width: 6),
                Pill(widget.artist.city, icon: Icons.place_rounded, color: W.purple, bg: Colors.white),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [for (final (i, f) in fields.indexed) Reveal(index: i, child: f)],
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomBar(
        children: [
          PrimaryButton(
            _editingSigned ? 'إرسال التعديل لموافقة الفنان' : 'توقيع وإرسال للفنان',
            icon: Icons.draw_rounded,
            onPressed: _valid ? _submit : null,
          ),
        ],
      ),
    );
  }
}

/// مربع التوقيع: يُرسم خط التوقيع عند الموافقة.
class _SignBox extends StatelessWidget {
  final String name;
  final bool signed;
  final VoidCallback onTap;
  const _SignBox({required this.name, required this.signed, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return WCard(
      onTap: onTap,
      layer: signed ? W.lavender : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: signed ? W.purple : Colors.white,
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(color: signed ? W.purple : W.lavender, width: 2),
                ),
                child: signed ? const Pop(child: Icon(Icons.check_rounded, color: Colors.white, size: 18)) : null,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text('أوافق وأوقّع على العقد باسم الحساب', style: T.body.copyWith(fontWeight: FontWeight.w600)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            height: 64,
            width: double.infinity,
            decoration: BoxDecoration(color: W.greySoft, borderRadius: BorderRadius.circular(16)),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Text(name, style: T.h3.copyWith(color: signed ? W.purple : W.line)),
                const SizedBox(width: 12),
                Expanded(
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: signed ? 1 : 0),
                    duration: const Duration(milliseconds: 800),
                    curve: Curves.easeInOutCubic,
                    builder: (context, v, _) => CustomPaint(
                      size: const Size(double.infinity, 30),
                      painter: WavePainter(
                        color: W.purple,
                        progress: v,
                        stroke: 3,
                        waves: 3,
                        rtl: Directionality.of(context) == TextDirection.rtl,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ───────────────────────── تفاصيل العقد ومتابعته ─────────────────────────

class ContractDetailScreen extends StatelessWidget {
  final Contract contract;
  const ContractDetailScreen(this.contract, {super.key});

  int get _stage {
    switch (contract.status) {
      case CStatus.awaitingArtist:
      case CStatus.changeRequested:
      case CStatus.rejected:
        return 0;
      case CStatus.signed:
        return 1;
      case CStatus.paid:
      case CStatus.disputed:
        return 2;
      case CStatus.awaitingDocs:
        return 3;
      case CStatus.closed:
        return 5;
      case CStatus.cancelled:
        return -1;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        final c = contract;
        final s = c.status;
        final canEdit = (s == CStatus.signed || s == CStatus.paid) && c.pendingEdit == null;
        final canCancel = s == CStatus.awaitingArtist || s == CStatus.signed || s == CStatus.paid;
        final canReport = s == CStatus.paid || s == CStatus.awaitingDocs;
        final hasMenu = canEdit || canCancel || canReport;
        final sections = <Widget>[
          if (_stage >= 0)
            WCard(
              padding: const EdgeInsets.fromLTRB(8, 18, 8, 14),
              child: StageTracker(names: const ['العقد', 'الدفع', 'التنفيذ', 'التوثيق', 'الإقفال'], current: _stage),
            ),
          if (c.pendingEdit != null)
            const Notice(
              'أرسلت تعديلاً على العقد. يُعتمد ويتحدّث جدول الفنان بعد موافقته.',
              title: 'تعديل بانتظار موافقة الفنان',
              kind: NoticeKind.warning,
            ),
          ..._statusSection(context, c),
          const SectionTitle('تفاصيل العقد'),
          WCard(
            child: Column(
              children: [
                Row(
                  children: [
                    Avatar(c.artist.name, size: 46),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(c.artist.name, style: T.h3.copyWith(fontWeight: FontWeight.w700)),
                          Text('${c.artist.specialty} · ${c.artist.city}', style: T.small),
                        ],
                      ),
                    ),
                    RoundIconButton(
                      Icons.chat_bubble_rounded,
                      onTap: () => push(context, ChatScreen(c.artist, oppId: c.oppId)),
                    ),
                  ],
                ),
                const Divider(height: 26),
                InfoRow(Icons.calendar_today_rounded, 'التاريخ', fmtDate(c.date)),
                InfoRow(Icons.schedule_rounded, 'المدة', '${c.hours} ساعات'),
                InfoRow(Icons.payments_rounded, 'السعر', money(c.price)),
                InfoRow(Icons.notes_rounded, 'التفاصيل', c.details.isEmpty ? '—' : c.details),
                InfoRow(
                  Icons.draw_rounded,
                  'التوقيع',
                  s == CStatus.awaitingArtist || s == CStatus.changeRequested || s == CStatus.rejected
                      ? 'وقّعت أنت — الفنان لم يوقّع'
                      : 'موقّع من الطرفين باسم الحساب',
                ),
              ],
            ),
          ),
          const SectionTitle('موقع الإيفنت', underline: W.teal),
          MiniMap(c.place),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              children: [
                const Icon(Icons.location_on_rounded, size: 18, color: W.purple),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(c.place.title, style: T.body.copyWith(fontWeight: FontWeight.w600)),
                ),
                Text(c.place.coords, style: T.small, textDirection: TextDirection.ltr),
              ],
            ),
          ),
          DistanceCompare(artist: c.artist, place: c.place),
        ];
        return Scaffold(
          body: ListView(
            padding: const EdgeInsets.only(bottom: 24),
            children: [
              HeroHeader(
                back: true,
                eyebrow: 'العقد',
                title: c.title,
                trailing: hasMenu
                    ? PopupMenuButton<String>(
                        child: Container(
                          width: 42,
                          height: 42,
                          decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                          child: const Icon(Icons.more_horiz_rounded, color: W.purple),
                        ),
                        onSelected: (v) {
                          if (v == 'edit') push(context, ContractFormScreen(artist: c.artist, existing: c));
                          if (v == 'cancel') push(context, CancelScreen(c));
                          if (v == 'report') push(context, ReportScreen(c));
                        },
                        itemBuilder: (_) => [
                          if (canEdit) const PopupMenuItem(value: 'edit', child: Text('تعديل العقد')),
                          if (canReport) const PopupMenuItem(value: 'report', child: Text('فتح بلاغ')),
                          if (canCancel)
                            const PopupMenuItem(
                              value: 'cancel',
                              child: Text('إلغاء التعاقد', style: TextStyle(color: W.danger)),
                            ),
                        ],
                      )
                    : null,
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(99)),
                    child: StatusPill(s),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final (i, w) in sections.indexed)
                      Padding(
                        padding: EdgeInsets.only(bottom: w is SectionTitle ? 0 : 12),
                        child: Reveal(index: i, child: w),
                      ),
                  ],
                ),
              ),
            ],
          ),
          bottomNavigationBar: _bottom(context, c),
        );
      },
    );
  }

  List<Widget> _statusSection(BuildContext context, Contract c) {
    switch (c.status) {
      case CStatus.awaitingArtist:
        return const [
          Notice(
            'الفنان يراجع المدة والسعر والتفاصيل. إذا وافق يوقّع وينتقل العقد للدفع.',
            title: 'بانتظار موافقة الفنان',
            kind: NoticeKind.warning,
            icon: Icons.hourglass_top_rounded,
          ),
        ];
      case CStatus.changeRequested:
        return [
          Notice(
            c.artistNote ?? 'الفنان طلب تعديل على العقد.',
            title: 'الفنان طلب تعديل',
            kind: NoticeKind.warning,
            icon: Icons.edit_note_rounded,
          ),
        ];
      case CStatus.rejected:
        return const [
          Notice(
            'لا يوجد عقد مكتمل ولا إضافة لجدول الفنان. تقدر تتابع التفاوض أو تختار فنان آخر.',
            title: 'الفنان رفض العقد',
            kind: NoticeKind.danger,
          ),
        ];
      case CStatus.signed:
        return const [
          Notice(
            'ادفع كامل المبلغ لوصلة لتثبيت الموعد في جدول الفنان. المبلغ يبقى محتجزاً حتى توثيق العمل.',
            title: 'العقد موقّع وجاهز للدفع',
            icon: Icons.lock_rounded,
          ),
        ];
      case CStatus.paid:
        final n = daysUntil(c.date);
        return [
          HeldCard(c),
          WCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(child: Text('متابعة الحضور', style: T.h3)),
                    Pill(whenText(c.date), icon: Icons.event_rounded),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    c.artistSharedLocation
                        ? const Pulse(
                            color: W.teal,
                            size: 34,
                            child: CircleAvatar(
                              radius: 17,
                              backgroundColor: W.teal,
                              child: Icon(Icons.near_me_rounded, color: Colors.white, size: 18),
                            ),
                          )
                        : const CircleAvatar(
                            radius: 17,
                            backgroundColor: W.greySoft,
                            child: Icon(Icons.near_me_disabled_rounded, color: W.grey, size: 18),
                          ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        c.artistSharedLocation
                            ? 'الفنان شارك موقعه وهو في الطريق — يبعد ${kmText(c.distance)} تقريباً.'
                            : (n <= 0
                                  ? 'الفنان لم يشارك موقعه. مشاركة الموقع اختيارية، وغيابها وحده لا يثبت التخلّف.'
                                  : 'يقدر الفنان يشارك موقعه اختيارياً قبل الإيفنت بساعتين.'),
                        style: T.small.copyWith(color: W.ink),
                      ),
                    ),
                  ],
                ),
                if (n > 0) ...[
                  const SizedBox(height: 12),
                  Text(
                    canCancelOn(c.date)
                        ? 'الإلغاء متاح حتى قبل الإيفنت بـ $kCancelMinDays أيام.'
                        : 'انتهت مهلة الإلغاء (قبل الإيفنت بـ $kCancelMinDays أيام).',
                    style: T.small,
                  ),
                ],
              ],
            ),
          ),
        ];
      case CStatus.awaitingDocs:
        return [
          HeldCard(c),
          WCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Doodle(Shape.ring, W.yellow, size: 28),
                    SizedBox(width: 8),
                    Text('توثيق العمل', style: T.h3),
                  ],
                ),
                const SizedBox(height: 10),
                _docRow('تصويرك للعمل', c.myDocs > 0, c.myDocs > 0 ? '${c.myDocs} صور' : 'لم يُرفع'),
                _docRow('تصوير الفنان', c.artistDocsDone, c.artistDocsDone ? 'تم الرفع' : 'بانتظار الفنان'),
                const SizedBox(height: 8),
                const Text('لا إقفال ولا صرف للمبلغ قبل اكتمال التوثيق من الطرفين.', style: T.small),
              ],
            ),
          ),
        ];
      case CStatus.closed:
        final r = c.review;
        return [
          Notice(
            'اكتمل التوثيق من الطرفين وصُرف ${money(c.price)} للفنان.',
            title: 'أُقفل التعاقد',
            kind: NoticeKind.success,
            icon: Icons.verified_rounded,
          ),
          if (r != null)
            WCard(
              layer: W.yellowSoft,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Expanded(child: Text('تقييمك', style: T.h3)),
                      Stars(r.stars.toDouble(), size: 20),
                    ],
                  ),
                  if (r.reason != null) ...[
                    const SizedBox(height: 8),
                    Pill('السبب: ${r.reason}', color: W.danger, bg: W.dangerSoft),
                  ],
                  if (r.text.isNotEmpty) ...[const SizedBox(height: 8), Text(r.text, style: T.body)],
                ],
              ),
            ),
        ];
      case CStatus.cancelled:
        return [
          Notice(
            'سبب الإلغاء: ${c.cancelReason ?? '—'}\nأي مبلغ محتجز لدى وصلة يُرد لك كاملاً.',
            title: 'أُلغي التعاقد',
            kind: NoticeKind.danger,
            icon: Icons.block_rounded,
          ),
        ];
      case CStatus.disputed:
        final r = c.report;
        return [
          if (c.amountHeld) HeldCard(c),
          WCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const CircleAvatar(
                      radius: 17,
                      backgroundColor: W.danger,
                      child: Icon(Icons.flag_rounded, color: Colors.white, size: 18),
                    ),
                    const SizedBox(width: 10),
                    Expanded(child: Text('بلاغ: ${r?.type ?? ''}', style: T.h3)),
                  ],
                ),
                if (r != null) ...[
                  const SizedBox(height: 8),
                  Text(r.text, style: T.body),
                  Text('${r.evidence} مرفقات · ${fmtDate(r.at)}', style: T.small),
                ],
                const Divider(height: 26),
                _docRow('استلام البلاغ', true, 'تم'),
                _docRow('الأدمن يراجع الأدلة والعذر', false, 'جارٍ', active: true),
                _docRow('القرار والتسوية', false, 'قادم'),
                const SizedBox(height: 8),
                const Text(
                  'إذا ثبت عدم حضور الفنان يُرد لك المبلغ المحتجز كاملاً ويُحظر الفنان بعد التحقق.',
                  style: T.small,
                ),
              ],
            ),
          ),
        ];
    }
  }

  Widget _docRow(String label, bool done, String state, {bool active = false}) {
    final icon = Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(color: done ? W.teal : (active ? W.yellow : W.greySoft), shape: BoxShape.circle),
      child: Icon(
        done ? Icons.check_rounded : (active ? Icons.more_horiz_rounded : Icons.circle),
        size: done || active ? 15 : 6,
        color: done || active ? Colors.white : W.line,
      ),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          active ? Pulse(color: W.yellow, size: 24, child: icon) : icon,
          const SizedBox(width: 10),
          Expanded(child: Text(label, style: T.body)),
          Text(state, style: T.small),
        ],
      ),
    );
  }

  Widget? _bottom(BuildContext context, Contract c) {
    switch (c.status) {
      case CStatus.changeRequested:
        return BottomBar(
          children: [
            PrimaryButton(
              'تعديل العقد وإعادة الإرسال',
              icon: Icons.edit_rounded,
              onPressed: () => push(context, ContractFormScreen(artist: c.artist, existing: c)),
            ),
          ],
        );
      case CStatus.rejected:
        return BottomBar(
          children: [
            PrimaryButton(
              'متابعة التفاوض مع الفنان',
              icon: Icons.chat_bubble_rounded,
              onPressed: () => push(context, ChatScreen(c.artist, oppId: c.oppId)),
            ),
          ],
        );
      case CStatus.signed:
        return BottomBar(
          children: [
            PrimaryButton(
              'ادفع ${money(c.price)}',
              icon: Icons.lock_rounded,
              onPressed: () => push(context, PaymentScreen(c)),
            ),
          ],
        );
      case CStatus.paid:
        if (daysUntil(c.date) > 0) return null;
        return BottomBar(
          children: [
            PrimaryButton(
              'تأكيد الحضور وانتهاء العمل',
              icon: Icons.check_rounded,
              color: W.teal,
              onPressed: () => app.confirmWorkDone(c),
            ),
            const SizedBox(height: 8),
            SecondaryButton(
              'الفنان لم يحضر / يوجد خلاف',
              color: W.danger,
              onPressed: () => push(context, ReportScreen(c, noShow: true)),
            ),
          ],
        );
      case CStatus.awaitingDocs:
        if (c.myDocs > 0) return null;
        return BottomBar(
          children: [
            PrimaryButton(
              'رفع تصوير التوثيق',
              icon: Icons.photo_camera_rounded,
              onPressed: () => push(context, DocumentationScreen(c)),
            ),
          ],
        );
      case CStatus.closed:
        if (c.review != null) return null;
        return BottomBar(
          children: [
            PrimaryButton(
              'اكتب ريفيو للفنان',
              icon: Icons.star_rounded,
              color: W.yellow,
              foreground: W.ink,
              onPressed: () => push(context, ReviewScreen(c)),
            ),
          ],
        );
      case CStatus.awaitingArtist:
      case CStatus.cancelled:
      case CStatus.disputed:
        return null;
    }
  }
}

/// بطاقة المبلغ المحتجز: بنفسجي فوق طبقة لافندر مع أشكال.
class HeldCard extends StatelessWidget {
  final Contract c;
  const HeldCard(this.c, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(bottom: 7),
      decoration: BoxDecoration(color: W.lavender, borderRadius: BorderRadius.circular(26)),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: Container(
          color: W.purple,
          child: Stack(
            children: [
              const PositionedDirectional(
                end: 10,
                top: 8,
                child: Doodle(Shape.paperclip, W.yellow, size: 44, angle: 0.5),
              ),
              const PositionedDirectional(end: 60, bottom: 8, child: Doodle(Shape.dot, W.teal, size: 16)),
              Padding(
                padding: const EdgeInsets.all(18),
                child: Row(
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(Icons.lock_rounded, color: Colors.white),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('محتجز لدى وصلة', style: T.small.copyWith(color: Colors.white70)),
                          CountUp(
                            c.price,
                            format: money,
                            style: T.h1.copyWith(color: Colors.white),
                          ),
                          Text('يُصرف للفنان بعد توثيق العمل فقط', style: T.small.copyWith(color: Colors.white)),
                        ],
                      ),
                    ),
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
