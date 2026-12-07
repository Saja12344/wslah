import 'package:flutter/material.dart';

import '../data.dart';
import '../theme.dart';
import '../widgets.dart';
import 'chat.dart';
import 'explore.dart';
import 'map_picker.dart';
import 'shell.dart';

Pill _oppPill(OppStatus s) {
  switch (s) {
    case OppStatus.review:
      return const Pill('قيد مراجعة الأدمن', color: W.yellowDeep, bg: W.yellowSoft, icon: Icons.hourglass_top_rounded);
    case OppStatus.open:
      return const Pill('منشورة', color: W.tealDeep, bg: W.tealSoft, icon: Icons.public_rounded);
    case OppStatus.closed:
      return const Pill('مغلقة — اكتمل العدد', color: W.grey, bg: W.greySoft, icon: Icons.lock_rounded);
  }
}

// ───────────────────────── فرصي ─────────────────────────

class OpportunitiesTab extends StatelessWidget {
  const OpportunitiesTab({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        return Stack(
          children: [
            ListView(
              padding: EdgeInsets.only(bottom: bottomGap(context) + 80),
              children: [
                const HeroHeader(
                  color: W.yellow,
                  doodles: Doodles.onYellow,
                  eyebrow: 'فرصي',
                  title: 'انشر فرصة وخلّ الفنانين يجونك',
                  subtitle: 'حدّد العدد والموقع، وتُغلق الفرصة تلقائياً أول ما يكتمل.',
                ),
                const SizedBox(height: 18),
                if (app.opps.isEmpty)
                  const EmptyState(
                    Icons.campaign_rounded,
                    'ما نشرت فرص بعد',
                    'انشر أول فرصة وحدّد عدد الفنانين المطلوب.',
                  ),
                for (final (i, o) in app.opps.indexed)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
                    child: Reveal(key: ValueKey(o.id), index: i, child: _OppCard(o)),
                  ),
              ],
            ),
            Positioned(
              left: 20,
              right: 20,
              bottom: bottomGap(context) - 8,
              child: PrimaryButton(
                'نشر فرصة جديدة',
                icon: Icons.add_rounded,
                onPressed: () {
                  if (!ensureApproved(context)) return;
                  push(context, const CreateOpportunityScreen());
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

class _OppCard extends StatelessWidget {
  final Opportunity o;
  const _OppCard(this.o);

  @override
  Widget build(BuildContext context) {
    final st = specStyle(o.specialty);
    final paid = app.paidCount(o);
    return WCard(
      onTap: () => push(context, OpportunityDetailScreen(o)),
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 70,
            decoration: BoxDecoration(
              color: st.soft,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Doodle(st.shape, st.color, size: 40),
                const SizedBox(width: 10),
                Expanded(
                  child: Align(alignment: AlignmentDirectional.centerStart, child: _oppPill(o.status)),
                ),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      money(o.budget),
                      style: T.h3.copyWith(color: W.purple, fontWeight: FontWeight.w700),
                    ),
                    const Text('لكل فنان', style: T.small),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(o.title, style: T.h2.copyWith(fontSize: 17)),
                const SizedBox(height: 4),
                Text('${o.specialty} · ${fmtDate(o.date)} · ${o.place.city}', style: T.small),
                const SizedBox(height: 14),
                SegmentBar(done: paid, total: o.needed),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text('$paid من ${o.needed} بعقد مدفوع', style: T.small.copyWith(color: W.ink)),
                    const Spacer(),
                    const Icon(Icons.groups_rounded, size: 18, color: W.purple),
                    const SizedBox(width: 4),
                    Text('${o.applicantIds.length} متقدم', style: T.small.copyWith(color: W.ink)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ───────────────────────── إعداد ونشر فرصة ─────────────────────────

class CreateOpportunityScreen extends StatefulWidget {
  const CreateOpportunityScreen({super.key});

  @override
  State<CreateOpportunityScreen> createState() => _CreateOpportunityScreenState();
}

class _CreateOpportunityScreenState extends State<CreateOpportunityScreen> {
  final _title = TextEditingController();
  final _desc = TextEditingController();
  final _budget = TextEditingController();
  String _specialty = specialties.first;
  int _needed = 1;
  DateTime? _date;
  Place? _place;

  bool get _valid =>
      _title.text.trim().isNotEmpty &&
      _date != null &&
      _place != null &&
      (double.tryParse(_budget.text.trim()) ?? 0) > 0;

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: _date ?? now.add(const Duration(days: 7)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (d != null) setState(() => _date = d);
  }

  Future<void> _pickPlace() async {
    final p = await push<Place>(context, MapPickerScreen(initial: _place ?? app.refPlace));
    if (p != null) setState(() => _place = p);
  }

  void _publish() {
    app.publishOpportunity(
      Opportunity(
        app.nextId('o'),
        _title.text.trim(),
        _specialty,
        _desc.text.trim(),
        _needed,
        _date!,
        _place!,
        double.parse(_budget.text.trim()),
        OppStatus.review,
        [],
      ),
    );
    Navigator.of(context).pop();
    toast(context, 'أُرسلت الفرصة — تُنشر بعد مراجعة الأدمن');
  }

  @override
  Widget build(BuildContext context) {
    final place = _place;
    final fields = <Widget>[
      Labeled(
        'عنوان الفرصة',
        required: true,
        child: TextField(
          controller: _title,
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(hintText: 'مثال: رسم حي في حفل افتتاح'),
        ),
      ),
      Labeled(
        'التخصص المطلوب',
        required: true,
        child: SizedBox(
          height: 92,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              for (final s in specialties)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 10),
                  child: SpecTile(label: s, selected: _specialty == s, onTap: () => setState(() => _specialty = s)),
                ),
            ],
          ),
        ),
      ),
      Labeled(
        'عدد الفنانين المطلوب',
        required: true,
        child: Counter(
          value: _needed,
          unit: _needed == 1 ? 'فنان' : 'فنانين',
          onChanged: (v) => setState(() => _needed = v),
        ),
      ),
      const Padding(
        padding: EdgeInsets.only(bottom: 16),
        child: Text('تُغلق الفرصة تلقائياً أول ما يكتمل عدد العقود المدفوعة.', style: T.small),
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
        'موقع الإيفنت على الخريطة',
        required: true,
        child: Column(
          children: [
            PickerTile(
              icon: Icons.location_on_rounded,
              text: place == null ? 'حدّد الموقع بالدبوس' : place.title,
              placeholder: place == null,
              onTap: _pickPlace,
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeOutCubic,
              child: place == null
                  ? const SizedBox(width: double.infinity)
                  : Padding(padding: const EdgeInsets.only(top: 10), child: MiniMap(place, height: 130)),
            ),
          ],
        ),
      ),
      Labeled(
        'الميزانية لكل فنان (ر.س)',
        required: true,
        child: TextField(
          controller: _budget,
          keyboardType: TextInputType.number,
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(
            hintText: '0',
            prefixIcon: Icon(Icons.payments_rounded, color: W.purple),
          ),
        ),
      ),
      Labeled(
        'وصف العمل',
        child: TextField(
          controller: _desc,
          maxLines: 4,
          decoration: const InputDecoration(hintText: 'وش المطلوب من الفنان بالضبط؟'),
        ),
      ),
      const Notice('موقع الإيفنت يُقارن تلقائياً بمكان كل فنان متقدم، ويظهر لك تنبيه إذا كان في مدينة أخرى.'),
    ];
    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          const HeroHeader(
            back: true,
            color: W.yellow,
            doodles: Doodles.onYellow,
            eyebrow: 'فرصة جديدة',
            title: 'وش تحتاج لفعاليتك؟',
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
        children: [PrimaryButton('نشر الفرصة', icon: Icons.campaign_rounded, onPressed: _valid ? _publish : null)],
      ),
    );
  }
}

// ───────────────────────── تفاصيل الفرصة والمتقدمون ─────────────────────────

class OpportunityDetailScreen extends StatelessWidget {
  final Opportunity opp;
  const OpportunityDetailScreen(this.opp, {super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        final o = opp;
        final paid = app.paidCount(o);
        final applicants = o.applicantIds.map(app.artistById).toList()
          ..sort((a, b) => distanceKm(a.point, o.place.point).compareTo(distanceKm(b.point, o.place.point)));
        return Scaffold(
          body: ListView(
            padding: const EdgeInsets.only(bottom: 28),
            children: [
              HeroHeader(
                back: true,
                color: W.yellow,
                doodles: Doodles.onYellow,
                eyebrow: o.specialty,
                title: o.title,
                subtitle: o.description.isEmpty ? null : o.description,
                child: Align(alignment: AlignmentDirectional.centerStart, child: _oppPill(o.status)),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 18),
                    Reveal(
                      child: WCard(
                        child: Column(
                          children: [
                            InfoRow(Icons.calendar_today_rounded, 'التاريخ', fmtDate(o.date)),
                            InfoRow(Icons.payments_rounded, 'الميزانية', '${money(o.budget)} لكل فنان'),
                            InfoRow(Icons.location_on_rounded, 'الموقع', o.place.title),
                            const SizedBox(height: 10),
                            MiniMap(o.place, height: 130),
                            const SizedBox(height: 16),
                            SegmentBar(done: paid, total: o.needed),
                            const SizedBox(height: 8),
                            Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: Text('$paid من ${o.needed} فنانين بعقد مدفوع', style: T.small),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (o.status == OppStatus.review)
                      const Reveal(
                        index: 1,
                        child: Notice(
                          'الإعلان قيد مراجعة الأدمن. يظهر للفنانين ويبدأ استقبال المتقدمين بعد الاعتماد.',
                          kind: NoticeKind.warning,
                        ),
                      ),
                    if (o.status == OppStatus.closed)
                      const Reveal(
                        index: 1,
                        child: Notice(
                          'اكتمل عدد الفنانين بعقود مدفوعة، فأُغلقت الفرصة تلقائياً.',
                          title: 'أُغلقت تلقائياً',
                          kind: NoticeKind.success,
                        ),
                      ),
                    if (o.status == OppStatus.open && paid < o.needed && paid > 0)
                      const Reveal(
                        index: 1,
                        child: Notice('تبقى الفرصة مفتوحة حتى يكتمل العدد. كل فنان يُتعاقد معه بعقد مستقل.'),
                      ),
                    SectionTitle(
                      'المتقدمون (${applicants.length})',
                      underline: W.teal,
                      trailing: const Text('الأقرب للموقع أولاً', style: T.small),
                    ),
                    if (applicants.isEmpty)
                      const EmptyState(Icons.groups_rounded, 'لا يوجد متقدمون بعد', 'نرسل لك إشعار أول ما يتقدم فنان.'),
                    for (final (i, a) in applicants.indexed)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: Reveal(
                          index: i + 2,
                          child: ArtistCard(
                            a,
                            place: o.place,
                            onTap: () => push(context, ArtistProfileScreen(a, place: o.place, oppId: o.id)),
                            trailing: RoundIconButton(
                              Icons.chat_bubble_rounded,
                              onTap: o.status == OppStatus.closed
                                  ? null
                                  : () {
                                      if (!ensureApproved(context)) return;
                                      push(context, ChatScreen(a, oppId: o.id));
                                    },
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
      },
    );
  }
}
