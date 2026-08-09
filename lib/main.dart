// =============================================================================
//  ANU ALUMNI ASSOCIATION  -  main.dart
//  Design system (incl. glass primitives), fee matrix (single source of
//  truth), data models, and the in-memory store with dummy data.
//
//  Files: main.dart | shell.dart | registration.dart | admin.dart
//    main.dart          theme, models, store, shared + glass widgets
//    shell.dart         bottom-nav shell: Home / Events / Fees / Profile,
//                       plus the About and FAQ pages
//    registration.dart  the registration flow + receipt
//    admin.dart         admin login + dashboard
// =============================================================================

import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'shell.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));
  AppStore.instance.seed();
  runApp(const AlumniApp());
}

class AlumniApp extends StatelessWidget {
  const AlumniApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AU Alumni Association',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: const AppShell(),
    );
  }
}

// =============================================================================
//  DESIGN SYSTEM
// =============================================================================

class AppColors {
  static const Color blue = Color(0xFF0B4F9E); // primary — university blue
  static const Color blueDeep = Color(0xFF07306A); // headings, crest
  static const Color blueTint = Color(0xFFEDF4FC); // washed panels
  static const Color blueLine = Color(0xFFD3E3F5); // hairlines

  static const Color green = Color(0xFF7FC8A9); // secondary — sage
  static const Color greenDeep = Color(0xFF2F7D5D); // success text
  static const Color greenTint = Color(0xFFEAF6F0); // washed panels

  static const Color gold = Color(0xFFC79A2E); // reserved: Golden Jubilee only
  static const Color goldTint = Color(0xFFFBF4E4);

  static const Color ink = Color(0xFF12212F); // body text
  static const Color inkSoft = Color(0xFF5C6B7A); // secondary text
  static const Color inkFaint = Color(0xFF93A1AE); // captions
  static const Color rule = Color(0xFFE6EBF0); // dividers
  static const Color danger = Color(0xFFC0392B);
  static const Color amber = Color(0xFFE08C1E);

  // Glass shell background — soft wash the frosted panels sit on top of.
  static const Color bgTop = Color(0xFFEAF3FC);
  static const Color bgMid = Color(0xFFF3FAF6);
  static const Color bgBottom = Color(0xFFEFFBF3);
}

ThemeData buildTheme() {
  final base = ThemeData(useMaterial3: true, brightness: Brightness.light);
  return base.copyWith(
    scaffoldBackgroundColor: Colors.white,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.blue,
      primary: AppColors.blue,
      secondary: AppColors.green,
      surface: Colors.white,
    ),
    dividerColor: AppColors.rule,
    splashFactory: InkSparkle.splashFactory,
    textTheme: base.textTheme.apply(
      bodyColor: AppColors.ink,
      displayColor: AppColors.blueDeep,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: const Color(0xFFF8FAFC),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.blueLine),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.blueLine),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.blue, width: 1.6),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.danger),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.danger, width: 1.6),
      ),
      labelStyle: const TextStyle(color: AppColors.inkSoft),
      floatingLabelStyle: const TextStyle(color: AppColors.blue),
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: AppColors.blueDeep,
      contentTextStyle: TextStyle(color: Colors.white),
      behavior: SnackBarBehavior.floating,
    ),
  );
}

// ---------------------------------------------------------------------------
//  Formatting helpers
// ---------------------------------------------------------------------------

/// Indian-grouped rupee string. 200 -> ₹200, 12500 -> ₹12,500, 250000 -> ₹2,50,000
String inr(num value) {
  final s = value.round().abs().toString();
  final sign = value < 0 ? '-' : '';
  if (s.length <= 3) return '$sign₹$s';
  final last3 = s.substring(s.length - 3);
  String rest = s.substring(0, s.length - 3);
  final parts = <String>[];
  while (rest.length > 2) {
    parts.insert(0, rest.substring(rest.length - 2));
    rest = rest.substring(0, rest.length - 2);
  }
  if (rest.isNotEmpty) parts.insert(0, rest);
  return '$sign₹${parts.join(',')},$last3';
}

const List<String> _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
];

String fmtDate(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')} ${_months[d.month - 1]} ${d.year}';

String fmtDateTime(DateTime d) {
  final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
  final ap = d.hour < 12 ? 'AM' : 'PM';
  return '${fmtDate(d)} · $h:${d.minute.toString().padLeft(2, '0')} $ap';
}

String shortDay(DateTime d) => '${d.day} ${_months[d.month - 1]}';

// =============================================================================
//  FEE MATRIX  -  the ONLY place amounts are declared
// =============================================================================

enum FeeItem {
  ug,
  pg,
  research,
  execResearch,
  alumniLife,
  alumniAnnual,
  goldenJubilee,
}

class FeeSpec {
  final String label;
  final String blurb;
  final int amount;
  final IconData icon;
  const FeeSpec(this.label, this.blurb, this.amount, this.icon);
}

const Map<FeeItem, FeeSpec> kFeeMatrix = {
  FeeItem.ug: FeeSpec('UG Student', 'Undergraduate programmes', 200,
      Icons.school_outlined),
  FeeItem.pg: FeeSpec('PG Student', 'Postgraduate programmes', 200,
      Icons.menu_book_outlined),
  FeeItem.research: FeeSpec('Research Scholar', 'Full-time Ph.D. / M.Phil.',
      500, Icons.science_outlined),
  FeeItem.execResearch: FeeSpec('Executive Research Scholar',
      'Part-time / working professionals', 2000, Icons.work_outline),
  FeeItem.alumniLife: FeeSpec('Life Membership', 'One-time, valid for life',
      500, Icons.workspace_premium_outlined),
  FeeItem.alumniAnnual: FeeSpec('Annual Membership Renewal',
      'Valid for one academic year', 200, Icons.autorenew),
  FeeItem.goldenJubilee: FeeSpec('Golden Jubilee Digital Certificate',
      'Commemorative certificate, 50 years', 1000, Icons.military_tech_outlined),
};

int feeOf(FeeItem i) => kFeeMatrix[i]!.amount;
String labelOf(FeeItem i) => kFeeMatrix[i]!.label;

/// Plausible pre-fill values so the form can be completed in one tap and the
/// flow demonstrated quickly. Every field remains fully editable and can be
/// cleared. These are generated fresh each time so repeated runs vary.
class SampleDetails {
  final String name, course, department, mobile, email, degree, hallTicket;
  final int yearOfPassing;
  const SampleDetails({
    required this.name,
    required this.course,
    required this.department,
    required this.mobile,
    required this.email,
    required this.degree,
    required this.hallTicket,
    required this.yearOfPassing,
  });

  static final _rng = Random();
  static const _first = [
    'Sai Kiran', 'Lakshmi Prasanna', 'Venkata Ramana', 'Divya Sri',
    'Naga Malleswari', 'Rajesh', 'Sravani', 'Harsha Vardhan', 'Bhavani',
    'Sandeep', 'Keerthana', 'Manikanta', 'Anjali', 'Pavan Kumar', 'Sushma',
  ];
  static const _last = [
    'Chowdary', 'Reddy', 'Naidu', 'Prasad', 'Varma', 'Gupta', 'Mekala',
    'Kolla', 'Bandaru', 'Yalamanchili', 'Gadde', 'Pothina',
  ];
  static const _ugCourses = ['B.Tech (CSE)', 'B.Tech (ECE)', 'B.Sc (Physics)', 'B.Com (Hons.)', 'B.Pharm', 'B.A. (English)'];
  static const _pgCourses = ['M.Tech (CSE)', 'M.B.A.', 'M.C.A.', 'M.Sc (Chemistry)', 'LL.M.'];
  static const _resCourses = ['Ph.D.', 'M.Phil.'];
  static const _degrees = ['B.Tech', 'B.Sc', 'B.Com', 'B.A.', 'M.Tech', 'M.B.A.', 'LL.B.', 'B.Pharm'];
  static const _depts = [
    'Computer Science & Engineering',
    'Electronics & Communication Engineering',
    'Pharmaceutical Sciences',
    'Commerce & Business Administration',
    'Law',
    'Chemistry',
    'English',
    'Biotechnology',
  ];

  static SampleDetails forStudent(FeeItem category) {
    final n = '${_first[_rng.nextInt(_first.length)]} ${_last[_rng.nextInt(_last.length)]}';
    final course = switch (category) {
      FeeItem.ug => _ugCourses[_rng.nextInt(_ugCourses.length)],
      FeeItem.pg => _pgCourses[_rng.nextInt(_pgCourses.length)],
      FeeItem.research => _resCourses[_rng.nextInt(_resCourses.length)],
      _ => 'Executive Ph.D.',
    };
    return SampleDetails(
      name: n,
      course: course,
      department: _depts[_rng.nextInt(_depts.length)],
      mobile: _mobile(),
      email: _email(n),
      degree: '',
      hallTicket: '',
      yearOfPassing: 0,
    );
  }

  static SampleDetails forAlumni() {
    final n = '${_first[_rng.nextInt(_first.length)]} ${_last[_rng.nextInt(_last.length)]}';
    return SampleDetails(
      name: n,
      course: '',
      department: _depts[_rng.nextInt(_depts.length)],
      mobile: _mobile(),
      email: _email(n),
      degree: _degrees[_rng.nextInt(_degrees.length)],
      hallTicket: 'Y${_rng.nextInt(9) + 1}${_rng.nextInt(9)}${_rng.nextInt(90000) + 10000}',
      yearOfPassing: 1985 + _rng.nextInt(38),
    );
  }

  static String _mobile() => '9${_rng.nextInt(4) + 4}${_rng.nextInt(90000000) + 10000000}';
  static String _email(String n) =>
      '${n.toLowerCase().replaceAll(' ', '.')}@gmail.com'.replaceAll('..', '.');
}

const List<FeeItem> kStudentCategories = [
  FeeItem.ug,
  FeeItem.pg,
  FeeItem.research,
  FeeItem.execResearch,
];

const List<FeeItem> kAlumniServices = [
  FeeItem.alumniLife,
  FeeItem.alumniAnnual,
  FeeItem.goldenJubilee,
];

/// Key dates & institutional constants.
final DateTime kMeetDate = DateTime(2026, 9, 2);
const String kMeetVenue = 'Dr. K.L. Rao Convocation Hall, ANU Campus';
const String kUpiId = 'anualumni@sbi';
const String kPayeeName = 'ANU Alumni Association';
const String kUniversityShort = 'ANU';
const String kUniversityName = 'Acharya Nagarjuna University';
const String kUniversityCity = 'Guntur, Andhra Pradesh';
const int kFoundingYear = 1976;
const String kAssociationEmail = 'alumni@anu.edu.in';
const String kAssociationPhone = '+91 863 234 5100';

/// Section 4 (Alumni Meet) is specified for alumni. Flip to `true` if you
/// later want newly admitted students to see the meet step as well.
const bool kShowMeetStepToNewStudents = false;

// =============================================================================
//  MODELS
// =============================================================================

enum ApplicantType { newStudent, alumni }

extension ApplicantTypeX on ApplicantType {
  String get label =>
      this == ApplicantType.newStudent ? 'Newly Admitted Student' : 'Existing Alumni';
  String get shortLabel =>
      this == ApplicantType.newStudent ? 'New Student' : 'Alumni';
}

enum PayStatus { paid, pending }

class Registration {
  final String id;
  final ApplicantType type;

  // Common
  final String name;
  final String mobile;
  final String email;

  // Newly admitted student
  final FeeItem? studentCategory;
  final String? course;
  final String? department;

  // Existing alumni
  final List<FeeItem> services;
  final bool meetRegistered; // ticked "Register for Alumni Meet"
  final int? yearOfPassing;
  final String? degree;
  final String? hallTicket;

  // Section 4
  final bool attendingMeet;
  final bool awardsInterest;

  final int amount;
  final PayStatus status;
  final DateTime createdAt;

  const Registration({
    required this.id,
    required this.type,
    required this.name,
    required this.mobile,
    required this.email,
    this.studentCategory,
    this.course,
    this.department,
    this.services = const [],
    this.meetRegistered = false,
    this.yearOfPassing,
    this.degree,
    this.hallTicket,
    this.attendingMeet = false,
    this.awardsInterest = false,
    required this.amount,
    required this.status,
    required this.createdAt,
  });

  /// Fee lines that make up [amount] — used by the receipt and the finance tab.
  List<FeeItem> get billedItems =>
      type == ApplicantType.newStudent ? [studentCategory!] : services;

  String get primaryLabel => type == ApplicantType.newStudent
      ? labelOf(studentCategory!)
      : (services.isEmpty ? 'Meet registration only' : labelOf(services.first));

  String get subtitle => type == ApplicantType.newStudent
      ? '${course ?? ''} · ${department ?? ''}'
      : '${degree ?? ''} · ${yearOfPassing ?? ''} · ${department ?? ''}';

  String get initials {
    final p = name.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
    if (p.isEmpty) return '?';
    if (p.length == 1) return p.first.substring(0, 1).toUpperCase();
    return (p.first.substring(0, 1) + p.last.substring(0, 1)).toUpperCase();
  }
}

// =============================================================================
//  STORE  (in-memory; swap for Django REST calls later)
// =============================================================================

class AppStore extends ChangeNotifier {
  AppStore._();
  static final AppStore instance = AppStore._();

  final List<Registration> _items = [];
  List<Registration> get all => List.unmodifiable(_items);

  bool _seeded = false;

  /// The registration made on *this device*, if any. Stands in for a real
  /// login/session until the Django backend issues actual auth.
  Registration? mine;
  bool get hasMine => mine != null;

  void setMine(Registration r) {
    mine = r;
    notifyListeners();
  }

  void add(Registration r) {
    _items.insert(0, r);
    notifyListeners();
  }

  void setStatus(String id, PayStatus s) {
    final i = _items.indexWhere((e) => e.id == id);
    if (i == -1) return;
    final o = _items[i];
    _items[i] = Registration(
      id: o.id,
      type: o.type,
      name: o.name,
      mobile: o.mobile,
      email: o.email,
      studentCategory: o.studentCategory,
      course: o.course,
      department: o.department,
      services: o.services,
      meetRegistered: o.meetRegistered,
      yearOfPassing: o.yearOfPassing,
      degree: o.degree,
      hallTicket: o.hallTicket,
      attendingMeet: o.attendingMeet,
      awardsInterest: o.awardsInterest,
      amount: o.amount,
      status: s,
      createdAt: o.createdAt,
    );
    if (mine?.id == id) mine = _items[i];
    notifyListeners();
  }

  // ------------------------- derived analytics -------------------------

  int get total => _items.length;
  int get studentCount =>
      _items.where((e) => e.type == ApplicantType.newStudent).length;
  int get alumniCount =>
      _items.where((e) => e.type == ApplicantType.alumni).length;

  int get revenueCollected => _items
      .where((e) => e.status == PayStatus.paid)
      .fold(0, (s, e) => s + e.amount);
  int get revenuePending => _items
      .where((e) => e.status == PayStatus.pending)
      .fold(0, (s, e) => s + e.amount);
  int get revenueTotal => _items.fold(0, (s, e) => s + e.amount);

  int get meetAttendees => _items.where((e) => e.attendingMeet).length;
  int get awardsInterested => _items.where((e) => e.awardsInterest).length;
  int get lifeMembers =>
      _items.where((e) => e.services.contains(FeeItem.alumniLife)).length;
  int get jubileeCertificates =>
      _items.where((e) => e.services.contains(FeeItem.goldenJubilee)).length;

  /// Head-count per fee item across every registration.
  Map<FeeItem, int> get countByItem {
    final m = {for (final f in FeeItem.values) f: 0};
    for (final r in _items) {
      for (final f in r.billedItems) {
        m[f] = m[f]! + 1;
      }
    }
    return m;
  }

  /// Rupees per fee item (paid + pending).
  Map<FeeItem, int> get revenueByItem {
    final c = countByItem;
    return {for (final e in c.entries) e.key: e.value * feeOf(e.key)};
  }

  Map<String, int> get countByDepartment {
    final m = <String, int>{};
    for (final r in _items) {
      final d = r.department;
      if (d == null || d.isEmpty) continue;
      m[d] = (m[d] ?? 0) + 1;
    }
    return m;
  }

  /// Registrations per day for the last [days] days, oldest first.
  List<MapEntry<DateTime, int>> trend({int days = 14}) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return List.generate(days, (i) {
      final d = today.subtract(Duration(days: days - 1 - i));
      final n = _items
          .where((e) =>
              e.createdAt.year == d.year &&
              e.createdAt.month == d.month &&
              e.createdAt.day == d.day)
          .length;
      return MapEntry(d, n);
    });
  }

  // ------------------------------ dummy data ------------------------------

  void seed() {
    if (_seeded) return;
    _seeded = true;
    final r = Random(2026);

    const first = [
      'Aarav', 'Sai', 'Lakshmi', 'Vikram', 'Divya', 'Rohit', 'Sneha', 'Anil',
      'Kavya', 'Naveen', 'Meghana', 'Ravi', 'Pooja', 'Srikanth', 'Harika',
      'Manoj', 'Swathi', 'Karthik', 'Bhavana', 'Suresh', 'Anusha', 'Prakash',
      'Deepika', 'Vamsi', 'Rekha', 'Girish', 'Nandini', 'Arjun', 'Padma', 'Tejaswi'
    ];
    const last = [
      'Reddy', 'Sharma', 'Rao', 'Naidu', 'Prasad', 'Varma', 'Kumar', 'Iyer',
      'Chowdary', 'Menon', 'Gupta', 'Patnaik', 'Sastry', 'Murthy', 'Das'
    ];
    const depts = [
      'Computer Science & Systems Engineering',
      'Electronics & Communication Engineering',
      'Mechanical Engineering',
      'Civil Engineering',
      'Chemical Engineering',
      'Pharmaceutical Sciences',
      'Commerce & Management Studies',
      'Law',
      'Physics',
      'Economics',
      'English',
      'Zoology',
    ];
    const ugCourses = [
      'B.Tech (CSE)', 'B.Tech (ECE)', 'B.Sc (Physics)', 'B.Com (Hons.)',
      'B.A. (English)', 'B.B.A.', 'B.Pharm', 'B.Tech (Civil)'
    ];
    const pgCourses = [
      'M.Tech (CSE)', 'M.Sc (Chemistry)', 'M.B.A.', 'M.C.A.',
      'M.A. (Economics)', 'LL.M.', 'M.Com'
    ];
    const resCourses = ['Ph.D.', 'M.Phil.'];
    const degrees = [
      'B.Tech', 'B.Sc', 'B.Com', 'B.A.', 'M.Tech', 'M.Sc', 'M.B.A.',
      'M.C.A.', 'LL.B.', 'Ph.D.', 'M.Com', 'B.Pharm'
    ];

    String name() =>
        '${first[r.nextInt(first.length)]} ${last[r.nextInt(last.length)]}';
    String mob() => '9${(r.nextInt(89999999) + 10000000).toString()}';
    String mail(String n) =>
        '${n.toLowerCase().replaceAll(' ', '.')}${r.nextInt(90) + 10}@gmail.com'
            .replaceAll('..', '.');

    final now = DateTime.now();

    for (int i = 0; i < 86; i++) {
      final daysAgo = r.nextInt(42);
      final created = now.subtract(
          Duration(days: daysAgo, hours: r.nextInt(12), minutes: r.nextInt(60)));
      final isStudent = r.nextDouble() < 0.52;
      final n = name();
      final dept = depts[r.nextInt(depts.length)];
      final status = r.nextDouble() < 0.88 ? PayStatus.paid : PayStatus.pending;

      if (isStudent) {
        final roll = r.nextDouble();
        final cat = roll < 0.48
            ? FeeItem.ug
            : roll < 0.80
                ? FeeItem.pg
                : roll < 0.93
                    ? FeeItem.research
                    : FeeItem.execResearch;
        final course = switch (cat) {
          FeeItem.ug => ugCourses[r.nextInt(ugCourses.length)],
          FeeItem.pg => pgCourses[r.nextInt(pgCourses.length)],
          FeeItem.research => resCourses[r.nextInt(resCourses.length)],
          _ => 'Executive Ph.D.',
        };
        _items.add(Registration(
          id: 'AUA${(1000 + i)}',
          type: ApplicantType.newStudent,
          name: n,
          mobile: mob(),
          email: mail(n),
          studentCategory: cat,
          course: course,
          department: dept,
          attendingMeet: kShowMeetStepToNewStudents && r.nextBool(),
          awardsInterest: false,
          amount: feeOf(cat),
          status: status,
          createdAt: created,
        ));
      } else {
        final services = <FeeItem>[];
        if (r.nextDouble() < 0.55) {
          services.add(FeeItem.alumniLife);
        } else if (r.nextDouble() < 0.75) {
          services.add(FeeItem.alumniAnnual);
        }
        if (r.nextDouble() < 0.30) services.add(FeeItem.goldenJubilee);
        final meetReg = r.nextDouble() < 0.62;
        final amount = services.fold(0, (s, f) => s + feeOf(f));
        _items.add(Registration(
          id: 'AUA${(1000 + i)}',
          type: ApplicantType.alumni,
          name: n,
          mobile: mob(),
          email: mail(n),
          services: services,
          meetRegistered: meetReg,
          yearOfPassing: 1972 + r.nextInt(53),
          degree: degrees[r.nextInt(degrees.length)],
          department: dept,
          hallTicket: r.nextBool() ? 'HT${r.nextInt(900000) + 100000}' : null,
          attendingMeet: meetReg || r.nextDouble() < 0.25,
          awardsInterest: r.nextDouble() < 0.28,
          amount: amount,
          status: amount == 0 ? PayStatus.paid : status,
          createdAt: created,
        ));
      }
    }
    _items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }
}

// =============================================================================
//  SHARED WIDGETS
// =============================================================================

/// A quiet, hairline-bordered panel. The workhorse container of the app.
class SoftCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? background;
  final Color? border;
  final VoidCallback? onTap;
  final double radius;

  const SoftCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.background,
    this.border,
    this.onTap,
    this.radius = 16,
  });

  @override
  Widget build(BuildContext context) {
    final body = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: background ?? Colors.white,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: border ?? AppColors.rule),
      ),
      child: child,
    );
    if (onTap == null) return body;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(radius),
        child: body,
      ),
    );
  }
}

/// Eyebrow + title + optional trailing action. Used to open every section.
class SectionTitle extends StatelessWidget {
  final String eyebrow;
  final String title;
  final String? note;
  final Widget? trailing;
  const SectionTitle(
      {super.key,
      required this.eyebrow,
      required this.title,
      this.note,
      this.trailing});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Container(width: 18, height: 2, color: AppColors.green),
                const SizedBox(width: 8),
                Text(eyebrow.toUpperCase(),
                    style: const TextStyle(
                        fontSize: 11,
                        letterSpacing: 1.6,
                        fontWeight: FontWeight.w700,
                        color: AppColors.greenDeep)),
              ]),
              const SizedBox(height: 8),
              Text(title,
                  style: const TextStyle(
                      fontSize: 21,
                      height: 1.25,
                      fontWeight: FontWeight.w700,
                      color: AppColors.blueDeep)),
              if (note != null) ...[
                const SizedBox(height: 6),
                Text(note!,
                    style: const TextStyle(
                        fontSize: 13.5, height: 1.5, color: AppColors.inkSoft)),
              ],
            ],
          ),
        ),
        if (trailing != null) ...[const SizedBox(width: 12), trailing!],
      ],
    );
  }
}

class Pill extends StatelessWidget {
  final String text;
  final Color color;
  final Color? bg;
  final IconData? icon;
  const Pill(this.text, {super.key, this.color = AppColors.blue, this.bg, this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg ?? color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.22)),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (icon != null) ...[
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 5)
        ],
        Text(text,
            style: TextStyle(
                fontSize: 11.5, fontWeight: FontWeight.w700, color: color)),
      ]),
    );
  }
}

class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool expand;
  final bool loading;
  const PrimaryButton(
      {super.key,
      required this.label,
      this.onPressed,
      this.icon,
      this.expand = true,
      this.loading = false});

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !loading;
    final btn = Opacity(
      opacity: enabled ? 1 : 0.5,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: enabled ? onPressed : null,
          borderRadius: BorderRadius.circular(14),
          child: Ink(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              gradient: const LinearGradient(
                colors: [AppColors.blue, AppColors.blueDeep],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Container(
              height: 52,
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 22),
              child: loading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                          strokeWidth: 2.2, color: Colors.white))
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(label,
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 15.5,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.2)),
                        if (icon != null) ...[
                          const SizedBox(width: 8),
                          Icon(icon, color: Colors.white, size: 19),
                        ]
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
    return expand ? SizedBox(width: double.infinity, child: btn) : btn;
  }
}

class GhostButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  const GhostButton(
      {super.key, required this.label, this.onPressed, this.icon});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: OutlinedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon ?? Icons.arrow_back, size: 18),
        label: Text(label,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.blue,
          side: const BorderSide(color: AppColors.blueLine),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
    );
  }
}

/// A labelled figure. Used on the home stats strip and the admin KPI grid.
class StatTile extends StatelessWidget {
  final String value;
  final String label;
  final IconData icon;
  final Color color;
  final String? delta;
  const StatTile({
    super.key,
    required this.value,
    required this.label,
    required this.icon,
    this.color = AppColors.blue,
    this.delta,
  });

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                  color: color.withOpacity(0.10),
                  borderRadius: BorderRadius.circular(10)),
              child: Icon(icon, size: 18, color: color),
            ),
            const Spacer(),
            if (delta != null)
              Text(delta!,
                  style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.greenDeep)),
          ]),
          const SizedBox(height: 14),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(value,
                maxLines: 1,
                style: const TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.w800,
                    height: 1,
                    color: AppColors.blueDeep)),
          ),
          const SizedBox(height: 5),
          Text(label,
              style: const TextStyle(
                  fontSize: 12, color: AppColors.inkSoft, height: 1.3)),
        ],
      ),
    );
  }
}

/// The association crest — a small piece of institutional furniture reused
/// in the hero, the admin login and the receipt.
class Crest extends StatelessWidget {
  final double size;
  final bool onDark;
  const Crest({super.key, this.size = 56, this.onDark = false});

 @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: onDark ? Colors.white.withOpacity(0.14) : AppColors.blueTint,
        border: Border.all(
            color: onDark ? Colors.white.withOpacity(0.55) : AppColors.blue,
            width: 1.4),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: EdgeInsets.all(size * 0.14),
        child: Image.asset(
          'assets/logo.png',
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}

/// Key–value line used in receipts and the admin detail sheet.
class KeyValue extends StatelessWidget {
  final String k;
  final String v;
  final bool strong;
  const KeyValue(this.k, this.v, {super.key, this.strong = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 132,
            child: Text(k,
                style: const TextStyle(
                    fontSize: 12.5, color: AppColors.inkSoft, height: 1.4)),
          ),
          Expanded(
            child: Text(v,
                style: TextStyle(
                    fontSize: 13.5,
                    height: 1.4,
                    fontWeight: strong ? FontWeight.w700 : FontWeight.w600,
                    color: strong ? AppColors.blueDeep : AppColors.ink)),
          ),
        ],
      ),
    );
  }
}

// =============================================================================
//  GLASS DESIGN PRIMITIVES
//  Frosted, translucent surfaces that float over the soft gradient
//  background painted by AppBackground. Used across the tabbed shell.
// =============================================================================

/// Soft blue-to-green gradient wash with a faint dot grid and two blurred
/// colour blobs for depth. Sits behind every glass panel so the frost has
/// something to actually refract.
class AppBackground extends StatelessWidget {
  const AppBackground({super.key});

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.bgTop, AppColors.bgMid, AppColors.bgBottom],
            stops: [0.0, 0.55, 1.0],
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              top: -60,
              right: -80,
              child: _blob(240, AppColors.blue.withOpacity(0.10)),
            ),
            Positioned(
              bottom: 40,
              left: -90,
              child: _blob(260, AppColors.green.withOpacity(0.14)),
            ),
            Positioned.fill(
              child: CustomPaint(painter: _DotGridPainter()),
            ),
          ],
        ),
      ),
    );
  }

  Widget _blob(double size, Color color) => ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 1, sigmaY: 1),
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
        ),
      );
}

class _DotGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = AppColors.blue.withOpacity(0.045);
    const gap = 26.0;
    for (double y = 0; y < size.height; y += gap) {
      for (double x = 0; x < size.width; x += gap) {
        canvas.drawCircle(Offset(x, y), 1.1, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// The workhorse frosted container: blurred backdrop, translucent white
/// fill, hairline highlight border and a soft tinted shadow. This is the
/// glass equivalent of [SoftCard] and is used for hero panels, the bottom
/// nav, the membership card and every floating tile in the tabbed shell.
class GlassPanel extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final double opacity;
  final double blur;
  final Gradient? gradient;
  final VoidCallback? onTap;
  final Color shadowColor;

  const GlassPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.radius = 24,
    this.opacity = 0.62,
    this.blur = 18,
    this.gradient,
    this.onTap,
    this.shadowColor = AppColors.blue,
  });

  @override
  Widget build(BuildContext context) {
    final frosted = ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          decoration: BoxDecoration(
            gradient: gradient ??
                LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.white.withOpacity(opacity),
                    Colors.white.withOpacity(opacity * 0.82),
                  ],
                ),
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: Colors.white.withOpacity(0.75), width: 1.2),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(radius),
              child: Padding(padding: padding, child: child),
            ),
          ),
        ),
      ),
    );

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [
          BoxShadow(
            color: shadowColor.withOpacity(0.12),
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: frosted,
    );
  }
}

/// A glass-styled stat tile for the shell's dashboards.
class GlassStat extends StatelessWidget {
  final String value;
  final String label;
  final IconData icon;
  final Color color;
  const GlassStat({
    super.key,
    required this.value,
    required this.label,
    required this.icon,
    this.color = AppColors.blue,
  });

  @override
  Widget build(BuildContext context) {
    return GlassPanel(
      radius: 18,
      padding: const EdgeInsets.all(15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
                color: color.withOpacity(0.14),
                borderRadius: BorderRadius.circular(9)),
            child: Icon(icon, size: 16, color: color),
          ),
          const SizedBox(height: 12),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(value,
                maxLines: 1,
                style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    height: 1,
                    color: AppColors.blueDeep)),
          ),
          const SizedBox(height: 4),
          Text(label,
              style: const TextStyle(
                  fontSize: 11.5, color: AppColors.inkSoft, height: 1.3)),
        ],
      ),
    );
  }
}

/// Small glass eyebrow chip — used to label sections inside the shell.
class GlassEyebrow extends StatelessWidget {
  final String text;
  final IconData? icon;
  const GlassEyebrow(this.text, {super.key, this.icon});

  @override
  Widget build(BuildContext context) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Container(width: 16, height: 2, color: AppColors.green),
      const SizedBox(width: 8),
      if (icon != null) ...[
        Icon(icon, size: 13, color: AppColors.greenDeep),
        const SizedBox(width: 5),
      ],
      Text(text.toUpperCase(),
          style: const TextStyle(
              fontSize: 11,
              letterSpacing: 1.6,
              fontWeight: FontWeight.w700,
              color: AppColors.greenDeep)),
    ]);
  }
}
