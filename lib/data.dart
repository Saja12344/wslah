import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';

// ───────────────────────── أدوات عامة ─────────────────────────

const _months = [
  'يناير',
  'فبراير',
  'مارس',
  'أبريل',
  'مايو',
  'يونيو',
  'يوليو',
  'أغسطس',
  'سبتمبر',
  'أكتوبر',
  'نوفمبر',
  'ديسمبر',
];

String fmtDate(DateTime d) => '${d.day} ${_months[d.month - 1]} ${d.year}';

String money(num v) {
  final s = v.round().abs().toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write(',');
    b.write(s[i]);
  }
  return '$b ر.س';
}

String kmText(double d) => d < 1 ? 'أقل من 1 كم' : '${d.round()} كم';

double _rad(double d) => d * math.pi / 180;

/// المسافة بالكيلومتر بين نقطتين (Haversine).
double distanceKm(LatLng a, LatLng b) {
  const r = 6371.0;
  final dLat = _rad(b.latitude - a.latitude);
  final dLng = _rad(b.longitude - a.longitude);
  final h =
      math.sin(dLat / 2) * math.sin(dLat / 2) +
      math.cos(_rad(a.latitude)) * math.cos(_rad(b.latitude)) * math.sin(dLng / 2) * math.sin(dLng / 2);
  return 2 * r * math.asin(math.sqrt(h));
}

int daysUntil(DateTime d) {
  final n = DateTime.now();
  return DateTime(d.year, d.month, d.day).difference(DateTime(n.year, n.month, n.day)).inDays;
}

/// الحد الأدنى للأيام قبل الإيفنت للسماح بالإلغاء.
const int kCancelMinDays = 4;

bool canCancelOn(DateTime eventDate) => daysUntil(eventDate) >= kCancelMinDays;

/// المسافة التي يظهر بعدها تنبيه بُعد الفنان حتى لو كان بنفس المدينة.
const double kFarKm = 80;

// ───────────────────────── المدن والمواقع ─────────────────────────

class City {
  final String name;
  final LatLng point;
  City(this.name, this.point);
}

final List<City> cities = [
  City('الرياض', const LatLng(24.7136, 46.6753)),
  City('جدة', const LatLng(21.5433, 39.1728)),
  City('مكة المكرمة', const LatLng(21.3891, 39.8579)),
  City('المدينة المنورة', const LatLng(24.5247, 39.5692)),
  City('الدمام', const LatLng(26.4207, 50.0888)),
  City('الخبر', const LatLng(26.2172, 50.1971)),
  City('الطائف', const LatLng(21.2703, 40.4158)),
  City('أبها', const LatLng(18.2164, 42.5053)),
  City('تبوك', const LatLng(28.3838, 36.5550)),
  City('بريدة', const LatLng(26.3260, 43.9750)),
  City('العلا', const LatLng(26.6085, 37.9232)),
];

String nearestCity(LatLng p) {
  var best = cities.first;
  var bd = double.infinity;
  for (final c in cities) {
    final d = distanceKm(p, c.point);
    if (d < bd) {
      bd = d;
      best = c;
    }
  }
  return best.name;
}

/// موقع محدد بدبوس على الخريطة.
class Place {
  final LatLng point;
  final String label;
  Place(this.point, this.label);

  String get city => nearestCity(point);
  String get title => label.trim().isEmpty ? city : '$label، $city';
  String get coords => '${point.latitude.toStringAsFixed(5)}, ${point.longitude.toStringAsFixed(5)}';
}

// ───────────────────────── النماذج ─────────────────────────

class Review {
  final String author;
  final int stars;
  final String text;
  final String? reason; // إلزامي إذا كان التقييم نجمة واحدة
  final DateTime date;
  Review(this.author, this.stars, this.text, this.date, {this.reason});
}

class Artist {
  final String id;
  final String name;
  final String specialty;
  final LatLng point;
  final double priceFrom;
  final String bio;
  final List<Review> reviews;
  Artist(this.id, this.name, this.specialty, this.point, this.priceFrom, this.bio, this.reviews);

  String get city => nearestCity(point);
  double get rating => reviews.isEmpty ? 0 : reviews.map((r) => r.stars).reduce((a, b) => a + b) / reviews.length;
}

enum OppStatus { review, open, closed }

class Opportunity {
  final String id;
  String title;
  String specialty;
  String description;
  int needed;
  DateTime date;
  Place place;
  double budget;
  OppStatus status;
  List<String> applicantIds;
  Opportunity(
    this.id,
    this.title,
    this.specialty,
    this.description,
    this.needed,
    this.date,
    this.place,
    this.budget,
    this.status,
    this.applicantIds,
  );
}

enum CStatus {
  awaitingArtist, // بانتظار موافقة الفنان
  changeRequested, // الفنان طلب تعديل
  rejected, // الفنان رفض
  signed, // موقّع — بانتظار الدفع
  paid, // مدفوع ومحتجز — مجدول
  awaitingDocs, // انتهى العمل — بانتظار التوثيق
  closed, // مقفل وصُرف المبلغ
  cancelled, // ملغى
  disputed, // بلاغ مفتوح لدى الأدمن
}

class ContractEdit {
  final DateTime date;
  final int hours;
  final double price;
  final String details;
  final Place place;
  ContractEdit(this.date, this.hours, this.price, this.details, this.place);
}

class Report {
  final String type;
  final String text;
  final int evidence;
  final DateTime at;
  Report(this.type, this.text, this.evidence, this.at);
}

class Contract {
  final String id;
  final Artist artist;
  final String? oppId;
  String title;
  DateTime date;
  int hours;
  double price;
  String details;
  Place place;
  CStatus status;
  String? artistNote; // ملاحظة الفنان عند طلب التعديل/الرفض
  int myDocs = 0;
  bool artistDocsDone = false;
  bool artistSharedLocation = false;
  bool wasPaid = false;
  ContractEdit? pendingEdit;
  Report? report;
  Review? review;
  String? cancelReason;

  Contract(
    this.id,
    this.artist,
    this.oppId,
    this.title,
    this.date,
    this.hours,
    this.price,
    this.details,
    this.place,
    this.status,
  );

  double get distance => distanceKm(artist.point, place.point);
  bool get otherCity => artist.city != place.city;
  bool get amountHeld =>
      wasPaid && (status == CStatus.paid || status == CStatus.awaitingDocs || status == CStatus.disputed);
}

class Msg {
  final bool me;
  final String text;
  Msg(this.me, this.text);
}

// ───────────────────────── حالة التطبيق ─────────────────────────

enum AuthStatus { guest, pending, rejected, approved }

class AppState extends ChangeNotifier {
  AuthStatus auth = AuthStatus.guest;
  bool isCompany = false;
  String name = '';
  String orgName = '';
  List<String> phones = [];

  /// موقع الإيفنت المرجعي لمقارنة أماكن الفنانين.
  Place? refPlace;

  final List<Artist> artists = _mockArtists();
  final List<Opportunity> opps = [];
  final List<Contract> contracts = [];
  final Map<String, List<Msg>> chats = {};

  /// الفنانون الذين يكتبون رداً الآن (لمؤشر الكتابة في المحادثة).
  final Set<String> typing = {};
  int _seq = 100;

  AppState() {
    _seed();
  }

  void touch() => notifyListeners();
  String nextId(String p) => '$p${_seq++}';

  Artist artistById(String id) => artists.firstWhere((a) => a.id == id);
  Opportunity? oppById(String? id) {
    for (final o in opps) {
      if (o.id == id) return o;
    }
    return null;
  }

  /// عدد العقود المدفوعة تحت الفرصة.
  int paidCount(Opportunity o) => contracts
      .where(
        (c) =>
            c.oppId == o.id &&
            (c.status == CStatus.paid || c.status == CStatus.awaitingDocs || c.status == CStatus.closed),
      )
      .length;

  List<Msg> thread(Artist a) => chats.putIfAbsent(a.id, () => []);

  void sendMessage(Artist a, String text) {
    thread(a).add(Msg(true, text));
    notifyListeners();
    Future.delayed(const Duration(milliseconds: 600), () {
      typing.add(a.id);
      notifyListeners();
    });
    Future.delayed(const Duration(milliseconds: 2200), () {
      typing.remove(a.id);
      thread(a).add(Msg(false, 'تمام، مناسب لي. أرسل لي العقد بالتفاصيل وأراجعه.'));
      notifyListeners();
    });
  }

  // ── الفرص ──
  void publishOpportunity(Opportunity o) {
    opps.insert(0, o);
    notifyListeners();
    // محاكاة مراجعة الأدمن للإعلان.
    Future.delayed(const Duration(seconds: 3), () {
      if (o.status == OppStatus.review) {
        o.status = OppStatus.open;
        o.applicantIds = artists.where((a) => a.specialty == o.specialty).map((a) => a.id).toList();
        notifyListeners();
      }
    });
  }

  // ── العقود ──
  void sendContract(Contract c) {
    if (!contracts.contains(c)) contracts.insert(0, c);
    c.status = CStatus.awaitingArtist;
    c.artistNote = null;
    notifyListeners();
    // محاكاة موافقة الفنان وتوقيعه.
    Future.delayed(const Duration(seconds: 3), () {
      if (c.status == CStatus.awaitingArtist) {
        c.status = CStatus.signed;
        notifyListeners();
      }
    });
  }

  void proposeEdit(Contract c, ContractEdit e) {
    c.pendingEdit = e;
    notifyListeners();
    // محاكاة موافقة الفنان على التعديل.
    Future.delayed(const Duration(seconds: 3), () {
      final p = c.pendingEdit;
      if (p == null) return;
      c.date = p.date;
      c.hours = p.hours;
      c.price = p.price;
      c.details = p.details;
      c.place = p.place;
      c.pendingEdit = null;
      notifyListeners();
    });
  }

  void pay(Contract c) {
    c.status = CStatus.paid;
    c.wasPaid = true;
    final o = oppById(c.oppId);
    if (o != null && paidCount(o) >= o.needed) o.status = OppStatus.closed; // إغلاق تلقائي
    notifyListeners();
  }

  void confirmWorkDone(Contract c) {
    c.status = CStatus.awaitingDocs;
    notifyListeners();
  }

  void submitDocs(Contract c, int count) {
    c.myDocs = count;
    notifyListeners();
    if (c.artistDocsDone) {
      _close(c);
    } else {
      // محاكاة رفع الفنان لتوثيقه.
      Future.delayed(const Duration(seconds: 3), () {
        c.artistDocsDone = true;
        if (c.status == CStatus.awaitingDocs && c.myDocs > 0) _close(c);
        notifyListeners();
      });
    }
  }

  void _close(Contract c) {
    c.status = CStatus.closed; // يُصرف المبلغ للفنان بعد اكتمال التوثيق
    notifyListeners();
  }

  void cancel(Contract c, String reason) {
    c.cancelReason = reason;
    c.status = CStatus.cancelled;
    notifyListeners();
  }

  void openReport(Contract c, Report r) {
    c.report = r;
    c.status = CStatus.disputed;
    notifyListeners();
  }

  void addReview(Contract c, Review r) {
    c.review = r;
    c.artist.reviews.insert(0, r);
    notifyListeners();
  }

  void logout() {
    auth = AuthStatus.guest;
    notifyListeners();
  }

  // ── بيانات تجريبية ──
  void _seed() {
    final now = DateTime.now();
    final riyadhVenue = Place(const LatLng(24.6947, 46.7240), 'واجهة الرياض، قاعة المعارض');
    final jeddahVenue = Place(const LatLng(21.4858, 39.1925), 'جدة التاريخية، بيت نصيف');

    opps.addAll([
      Opportunity(
        'o1',
        'رسم جداري حي في معرض الفنون',
        'رسام',
        'جدارية 3×2 م تُرسم مباشرة أمام الزوار خلال المعرض.',
        2,
        now.add(const Duration(days: 12)),
        riyadhVenue,
        4500,
        OppStatus.open,
        ['a1', 'a5', 'a2'],
      ),
      Opportunity(
        'o2',
        'تصوير فعالية افتتاح',
        'مصور',
        'تغطية فوتوغرافية كاملة لحفل الافتتاح.',
        1,
        now.add(const Duration(days: 2)),
        jeddahVenue,
        3000,
        OppStatus.closed,
        ['a3'],
      ),
    ]);

    Contract mk(
      String id,
      String aid,
      String? oid,
      String title,
      int inDays,
      int hours,
      double price,
      Place p,
      CStatus s,
    ) {
      return Contract(
        id,
        artistById(aid),
        oid,
        title,
        now.add(Duration(days: inDays)),
        hours,
        price,
        'تنفيذ العمل المتفق عليه في المحادثة مع توفير الأدوات اللازمة.',
        p,
        s,
      );
    }

    final c1 = mk('c1', 'a1', 'o1', 'جدارية حية — معرض الفنون', 12, 6, 4500, riyadhVenue, CStatus.paid);
    final c2 = mk('c2', 'a3', 'o2', 'تصوير حفل الافتتاح', 2, 4, 3000, jeddahVenue, CStatus.paid);
    final c3 = mk('c3', 'a4', null, 'عزف عود — أمسية ثقافية', 0, 2, 2500, riyadhVenue, CStatus.paid)
      ..artistSharedLocation = true;
    final c4 = mk('c4', 'a2', null, 'خط عربي على لوحات الضيوف', -1, 5, 3800, riyadhVenue, CStatus.awaitingDocs);
    final c5 = mk('c5', 'a6', null, 'منحوتة رملية للفعالية', -9, 8, 6000, jeddahVenue, CStatus.closed)
      ..myDocs = 4
      ..artistDocsDone = true;
    final c6 = mk('c6', 'a5', 'o1', 'جدارية حية — الفنان الثاني', 12, 6, 4200, riyadhVenue, CStatus.changeRequested)
      ..artistNote = 'أحتاج رفع المدة إلى 7 ساعات، وإضافة بند توفير السقالة من جهتكم.';
    contracts.addAll([c3, c4, c1, c2, c6, c5]);
    for (final c in contracts) {
      c.wasPaid = c.status == CStatus.paid || c.status == CStatus.awaitingDocs || c.status == CStatus.closed;
    }

    chats['a1'] = [
      Msg(false, 'أهلاً، شفت الفرصة وعندي أعمال جدارية مشابهة.'),
      Msg(true, 'ممتاز، هل يناسبك 6 ساعات بسعر 4,500؟'),
      Msg(false, 'مناسب، أرسل العقد.'),
    ];
    chats['a5'] = [Msg(false, 'راجعت العقد وأرسلت طلب تعديل بسيط على المدة.')];
  }
}

List<Artist> _mockArtists() {
  final d = DateTime.now();
  Review r(String who, int s, String t, int ago, {String? reason}) =>
      Review(who, s, t, d.subtract(Duration(days: ago)), reason: reason);
  return [
    Artist(
      'a1',
      'ريم العتيبي',
      'رسام',
      const LatLng(24.7741, 46.7386),
      3500,
      'رسامة جداريات ورسم حي في الفعاليات، خبرة 7 سنوات مع جهات ثقافية وتجارية.',
      [
        r('مؤسسة مدار', 5, 'التزام بالوقت وعمل نظيف جداً، الزوار تفاعلوا مع الرسم الحي.', 20),
        r('نوف الشهري', 4, 'تعامل راقي والنتيجة جميلة.', 64),
      ],
    ),
    Artist(
      'a2',
      'عبدالله الحربي',
      'خطاط',
      const LatLng(24.6500, 46.7100),
      2800,
      'خطاط ثلث وديواني، كتابة مباشرة على البطاقات واللوحات في المناسبات.',
      [r('شركة أفق', 5, 'خط مبهر وسرعة في التنفيذ.', 12)],
    ),
    Artist(
      'a3',
      'سارة باوزير',
      'مصور',
      const LatLng(21.5700, 39.1500),
      2500,
      'مصورة فعاليات وبورتريه، تسليم خلال 48 ساعة.',
      [r('مقهى ورد', 5, 'صور احترافية وتسليم سريع.', 30), r('خالد الغامدي', 4, 'ممتازة، بس تأخرت شوي في البداية.', 90)],
    ),
    Artist(
      'a4',
      'ماجد القحطاني',
      'موسيقي',
      const LatLng(24.8200, 46.6400),
      2000,
      'عازف عود، أمسيات ثقافية وافتتاحات.',
      [r('نادي الكتاب', 5, 'أمسية لا تُنسى.', 15)],
    ),
    Artist(
      'a5',
      'لمى الزهراني',
      'رسام',
      const LatLng(21.6200, 39.1300),
      3200,
      'فنانة تشكيلية، جداريات وأعمال أكريليك بمقاسات كبيرة.',
      [
        r('معرض لون', 5, 'ذوق عالي وتنفيذ متقن.', 41),
        r('جهة حكومية', 1, 'لم تحضر في الموعد المتفق عليه.', 200, reason: 'لم يلتزم بالوقت'),
      ],
    ),
    Artist(
      'a6',
      'فهد الدوسري',
      'نحات',
      const LatLng(26.3900, 50.1000),
      5000,
      'نحات رمل وخشب، مجسمات للفعاليات والمهرجانات.',
      [r('مهرجان الساحل', 4, 'عمل مميز جذب الزوار.', 25)],
    ),
    Artist(
      'a7',
      'جود المالكي',
      'فنان رقمي',
      const LatLng(24.7300, 46.6200),
      3000,
      'رسم رقمي مباشر على الشاشات وبورتريه كاريكاتير للضيوف.',
      [],
    ),
    Artist(
      'a8',
      'ياسر الشمري',
      'مصور',
      const LatLng(24.7000, 46.6900),
      2200,
      'مصور فيديو وفوتوغراف للفعاليات والمؤتمرات.',
      [r('ملتقى رواد', 5, 'تغطية كاملة وجودة عالية.', 8)],
    ),
  ];
}

const List<String> specialties = ['رسام', 'خطاط', 'مصور', 'موسيقي', 'نحات', 'فنان رقمي'];

/// حالة التطبيق المشتركة.
final AppState app = AppState();
