import 'package:flutter/material.dart';

import '../data.dart';
import '../theme.dart';
import '../widgets.dart';
import 'chat.dart';
import 'map_picker.dart';
import 'shell.dart';

// ───────────────────────── الإكسبلور ─────────────────────────

class ExploreTab extends StatefulWidget {
  const ExploreTab({super.key});

  @override
  State<ExploreTab> createState() => _ExploreTabState();
}

class _ExploreTabState extends State<ExploreTab> {
  String _query = '';
  String? _specialty;
  double? _maxKm; // فلتر المسافة

  Future<void> _pickPlace() async {
    final p = await push<Place>(context, MapPickerScreen(initial: app.refPlace));
    if (p != null) {
      app.refPlace = p;
      app.touch();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        final ref = app.refPlace;
        final list = app.artists.where((a) {
          final q = _query.trim();
          final okQ = q.isEmpty || a.name.contains(q) || a.specialty.contains(q);
          final okS = _specialty == null || a.specialty == _specialty;
          final okD = ref == null || _maxKm == null || distanceKm(a.point, ref.point) <= _maxKm!;
          return okQ && okS && okD;
        }).toList();
        if (ref != null) {
          list.sort((a, b) => distanceKm(a.point, ref.point).compareTo(distanceKm(b.point, ref.point)));
        }
        final first = app.name.isEmpty ? null : app.name.split(' ').first;

        return ListView(
          padding: EdgeInsets.only(bottom: bottomGap(context)),
          children: [
            HeroHeader(
              eyebrow: first == null ? 'أهلاً بك في وصلة' : 'أهلاً $first',
              title: 'لاقِ الفنان اللي يكمّل فعاليتك',
              leading: Image.asset('assets/images/logo_white.png', height: 30),
              child: _LocationCard(place: ref, onTap: _pickPlace),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
              child: Reveal(
                child: TextField(
                  onChanged: (v) => setState(() => _query = v),
                  decoration: const InputDecoration(
                    hintText: 'ابحث بالاسم أو التخصص',
                    prefixIcon: Icon(Icons.search_rounded, color: W.purple),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 92,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  for (final (i, s) in ['الكل', ...specialties].indexed)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 10),
                      child: Reveal(
                        index: i,
                        dy: 12,
                        child: SpecTile(
                          label: s,
                          selected: s == 'الكل' ? _specialty == null : _specialty == s,
                          onTap: () => setState(() => _specialty = s == 'الكل' ? null : s),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeOutCubic,
              child: ref == null
                  ? const SizedBox(width: double.infinity)
                  : Padding(
                      padding: const EdgeInsets.only(top: 14),
                      child: SizedBox(
                        height: 44,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          children: [
                            const Center(
                              child: Padding(
                                padding: EdgeInsetsDirectional.only(end: 8),
                                child: Icon(Icons.social_distance_rounded, color: W.purple, size: 20),
                              ),
                            ),
                            _chip('أي مسافة', _maxKm == null, () => setState(() => _maxKm = null)),
                            for (final k in const [25.0, 50.0, 150.0])
                              _chip('حتى ${k.round()} كم', _maxKm == k, () => setState(() => _maxKm = k)),
                          ],
                        ),
                      ),
                    ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
              child: SectionTitle(
                ref != null ? 'الأقرب لموقع الإيفنت' : 'فنانين موثّقين',
                trailing: Pill('${list.length} فنان', icon: Icons.verified_rounded),
              ),
            ),
            if (list.isEmpty)
              const EmptyState(Icons.person_search_rounded, 'ما لقينا فنانين', 'جرّب توسّع المسافة أو تغيّر التخصص.'),
            for (final (i, a) in list.indexed)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
                child: Reveal(
                  key: ValueKey('${a.id}$_specialty$_maxKm'),
                  index: i,
                  child: ArtistCard(a, place: ref, onTap: () => push(context, ArtistProfileScreen(a))),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _chip(String label, bool selected, VoidCallback onTap) => Padding(
    padding: const EdgeInsetsDirectional.only(end: 8),
    child: ChoiceChip(
      label: Text(label, style: TextStyle(color: selected ? Colors.white : W.ink)),
      selected: selected,
      onSelected: (_) => onTap(),
    ),
  );
}

/// بطاقة موقع الإيفنت داخل الترويسة.
class _LocationCard extends StatelessWidget {
  final Place? place;
  final VoidCallback onTap;
  const _LocationCard({required this.place, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final p = place;
    return Pressable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22)),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(color: W.yellow, borderRadius: BorderRadius.circular(16)),
              child: const Icon(Icons.location_on_rounded, color: W.purple),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(p == null ? 'وين الإيفنت؟' : 'موقع الإيفنت', style: T.small),
                  Text(
                    p == null ? 'حدّده على الخريطة ونرتّب لك الأقرب' : p.title,
                    style: T.h3.copyWith(fontWeight: FontWeight.w700),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(color: W.purpleSoft, borderRadius: BorderRadius.circular(99)),
              child: Text(
                p == null ? 'تحديد' : 'تغيير',
                style: const TextStyle(color: W.purple, fontWeight: FontWeight.w700, fontSize: 12.5),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ArtistCard extends StatelessWidget {
  final Artist artist;
  final Place? place;
  final VoidCallback? onTap;
  final Widget? trailing;
  const ArtistCard(this.artist, {super.key, this.place, this.onTap, this.trailing});

  @override
  Widget build(BuildContext context) {
    final p = place;
    final d = p == null ? null : distanceKm(artist.point, p.point);
    final other = p != null && artist.city != p.city;
    final far = d != null && (other || d > kFarKm);
    final st = specStyle(artist.specialty);
    return WCard(
      onTap: onTap,
      padding: EdgeInsets.zero,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: Stack(
          children: [
            PositionedDirectional(
              end: -8,
              top: -6,
              child: Opacity(opacity: 0.9, child: Doodle(st.shape, st.soft, size: 70, float: false)),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Avatar(artist.name, size: 58),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    artist.name,
                                    style: T.h3.copyWith(fontWeight: FontWeight.w700, fontSize: 16),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                const Icon(Icons.verified_rounded, size: 17, color: W.teal),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Pill(artist.specialty, color: st.color == W.yellow ? W.yellowDeep : st.color, bg: st.soft),
                          ],
                        ),
                      ),
                      if (trailing != null) trailing!,
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      const Icon(Icons.star_rounded, size: 18, color: W.yellow),
                      const SizedBox(width: 3),
                      Text(
                        artist.reviews.isEmpty ? 'جديد' : artist.rating.toStringAsFixed(1),
                        style: T.h3.copyWith(fontSize: 13.5),
                      ),
                      if (artist.reviews.isNotEmpty) Text(' (${artist.reviews.length})', style: T.small),
                      const Spacer(),
                      const Text('يبدأ من ', style: T.small),
                      Text(money(artist.priceFrom), style: T.h3.copyWith(color: W.purple, fontSize: 14)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        Pill(artist.city, icon: Icons.place_rounded, color: W.grey, bg: W.greySoft),
                        if (d != null)
                          Pill(
                            'يبعد ${kmText(d)}',
                            icon: Icons.near_me_rounded,
                            color: far ? W.yellowDeep : W.tealDeep,
                            bg: far ? W.yellowSoft : W.tealSoft,
                          ),
                        if (other)
                          const Pill(
                            'مدينة أخرى',
                            icon: Icons.warning_amber_rounded,
                            color: W.yellowDeep,
                            bg: W.yellowSoft,
                          ),
                      ],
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

// ───────────────────────── ملف الفنان ─────────────────────────

class ArtistProfileScreen extends StatelessWidget {
  final Artist artist;
  final Place? place; // موقع الإيفنت إن جاء من فرصة
  final String? oppId;
  const ArtistProfileScreen(this.artist, {super.key, this.place, this.oppId});

  List<DoodleSpec> _doodles(Color c) {
    if (c == W.teal) return Doodles.onTeal;
    if (c == W.yellow) return Doodles.onYellow;
    if (c == W.lavender) return Doodles.onLavender;
    return Doodles.onPurple;
  }

  @override
  Widget build(BuildContext context) {
    final st = specStyle(artist.specialty);
    final fg = st.color == W.purple ? Colors.white : W.ink;
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        final ref = place ?? app.refPlace;
        return Scaffold(
          body: ListView(
            padding: const EdgeInsets.only(bottom: 24),
            children: [
              HeroHeader(
                back: true,
                color: st.color,
                doodles: _doodles(st.color),
                eyebrow: artist.specialty,
                title: artist.name,
                trailing: Pop(delayMs: 200, child: Avatar(artist.name, size: 64)),
                child: Row(
                  children: [
                    _stat(
                      artist.reviews.isEmpty ? '—' : artist.rating.toStringAsFixed(1),
                      'التقييم',
                      Icons.star_rounded,
                      fg,
                    ),
                    _stat('${artist.reviews.length}', 'ريفيو', Icons.chat_rounded, fg),
                    _stat(artist.city, 'المدينة', Icons.place_rounded, fg),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 18),
                    Reveal(
                      child: WCard(
                        layer: st.soft,
                        child: Row(
                          children: [
                            Expanded(child: Text(artist.bio, style: T.body)),
                            const SizedBox(width: 12),
                            Column(
                              children: [
                                const Text('يبدأ من', style: T.small),
                                Text(money(artist.priceFrom), style: T.h3.copyWith(color: W.purple)),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SectionTitle('المكان مقارنة بالإيفنت', underline: W.teal),
                    if (ref == null)
                      Reveal(
                        index: 1,
                        child: WCard(
                          onTap: () async {
                            final p = await push<Place>(context, const MapPickerScreen());
                            if (p != null) {
                              app.refPlace = p;
                              app.touch();
                            }
                          },
                          child: const Row(
                            children: [
                              Doodle(Shape.paperclip, W.purple, size: 36),
                              SizedBox(width: 12),
                              Expanded(
                                child: Text('حدّد موقع الإيفنت على الخريطة لمعرفة بُعد الفنان عنه', style: T.body),
                              ),
                              Icon(Icons.chevron_left_rounded, color: W.grey),
                            ],
                          ),
                        ),
                      )
                    else
                      Reveal(
                        index: 1,
                        child: DistanceCompare(artist: artist, place: ref),
                      ),
                    SectionTitle(
                      'الريفيوهات (${artist.reviews.length})',
                      underline: W.lavender,
                      trailing: const Text('نصوص فقط', style: T.small),
                    ),
                    if (artist.reviews.isEmpty) const Text('لا توجد ريفيوهات بعد.', style: T.small),
                    for (final (i, r) in artist.reviews.indexed)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Reveal(
                          index: i + 2,
                          child: WCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Avatar(r.author, size: 34),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(r.author, style: T.h3),
                                          Text(fmtDate(r.date), style: T.small),
                                        ],
                                      ),
                                    ),
                                    Stars(r.stars.toDouble()),
                                  ],
                                ),
                                if (r.reason != null) ...[
                                  const SizedBox(height: 10),
                                  Pill('السبب: ${r.reason}', color: W.danger, bg: W.dangerSoft),
                                ],
                                const SizedBox(height: 10),
                                Text(r.text, style: T.body),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          bottomNavigationBar: BottomBar(
            children: [
              PrimaryButton(
                'استقطاب — ابدأ محادثة',
                icon: Icons.chat_bubble_rounded,
                onPressed: () {
                  if (!ensureApproved(context)) return;
                  push(context, ChatScreen(artist, oppId: oppId));
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _stat(String v, String l, IconData icon, Color fg) => Expanded(
    child: Container(
      margin: const EdgeInsetsDirectional.only(end: 8),
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.22), borderRadius: BorderRadius.circular(18)),
      child: Column(
        children: [
          Icon(icon, color: fg, size: 18),
          Text(
            v,
            style: T.h3.copyWith(color: fg, fontWeight: FontWeight.w700),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(l, style: T.small.copyWith(color: fg.withValues(alpha: 0.8))),
        ],
      ),
    ),
  );
}
