// =============================================================================
//  ANU ALUMNI ASSOCIATION  -  admin.dart
//  Dummy-credential login + dashboard (Overview / Registrations / Meet / Money)
//
//  Office sign-in:  admin  /  alumni@2026
// =============================================================================

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'main.dart';

const String kAdminUser = 'admin';
const String kAdminPass = 'alumni@2026';

// =============================================================================
//  LOGIN
// =============================================================================

class AdminLoginPage extends StatefulWidget {
  const AdminLoginPage({super.key});
  @override
  State<AdminLoginPage> createState() => _AdminLoginPageState();
}

class _AdminLoginPageState extends State<AdminLoginPage> {
  final _u = TextEditingController();
  final _p = TextEditingController();
  bool _obscure = true, _busy = false;
  String? _error;

  @override
  void dispose() {
    _u.dispose();
    _p.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
    });
    await Future.delayed(const Duration(milliseconds: 650));
    if (!mounted) return;
    if (_u.text.trim() == kAdminUser && _p.text == kAdminPass) {
      Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const AdminDashboard()));
    } else {
      HapticFeedback.mediumImpact();
      setState(() {
        _busy = false;
        _error = 'That username and password do not match. Try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        foregroundColor: AppColors.blueDeep,
        title: const Text('Administrator',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 24),
            const Crest(size: 62),
            const SizedBox(height: 22),
            const Text('Association office sign-in',
                style: TextStyle(
                    fontSize: 23,
                    height: 1.25,
                    fontWeight: FontWeight.w800,
                    color: AppColors.blueDeep)),
            const SizedBox(height: 8),
            const Text(
              'Registration records and collections are restricted to office staff.',
              style:
                  TextStyle(fontSize: 13.5, height: 1.6, color: AppColors.inkSoft),
            ),
            const SizedBox(height: 30),
            TextField(
              controller: _u,
              autocorrect: false,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
              decoration: const InputDecoration(
                labelText: 'Username',
                prefixIcon:
                    Icon(Icons.person_outline, size: 19, color: AppColors.inkFaint),
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _p,
              obscureText: _obscure,
              onSubmitted: (_) => _signIn(),
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
              decoration: InputDecoration(
                labelText: 'Password',
                prefixIcon: const Icon(Icons.lock_outline,
                    size: 19, color: AppColors.inkFaint),
                suffixIcon: IconButton(
                  icon: Icon(
                      _obscure
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      size: 19,
                      color: AppColors.inkFaint),
                  onPressed: () => setState(() => _obscure = !_obscure),
                ),
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 14),
              Row(children: [
                const Icon(Icons.error_outline,
                    size: 16, color: AppColors.danger),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(_error!,
                      style: const TextStyle(
                          fontSize: 12.5,
                          height: 1.4,
                          fontWeight: FontWeight.w600,
                          color: AppColors.danger)),
                ),
              ]),
            ],
            const SizedBox(height: 24),
            PrimaryButton(
                label: 'Sign in',
                icon: Icons.arrow_forward,
                loading: _busy,
                onPressed: _signIn),
            const SizedBox(height: 20),
            SoftCard(
              background: AppColors.blueTint,
              border: AppColors.blueLine,
              padding: const EdgeInsets.all(14),
              child: Row(children: [
                const Icon(Icons.key_outlined, size: 17, color: AppColors.blue),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text('Office sign-in — tap Fill to enter saved credentials',
                      style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.blueDeep)),
                ),
                TextButton(
                  onPressed: () {
                    _u.text = kAdminUser;
                    _p.text = kAdminPass;
                    setState(() {});
                  },
                  child: const Text('Fill',
                      style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}

// =============================================================================
//  DASHBOARD
// =============================================================================

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});
  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 4, vsync: this);

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: AppColors.blueDeep,
        foregroundColor: Colors.white,
        elevation: 0,
        titleSpacing: 16,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Admin panel',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            Text('Alumni Association office',
                style: TextStyle(fontSize: 11, color: Colors.white70)),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Export CSV',
            icon: const Icon(Icons.file_download_outlined, size: 20),
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Export queued — CSV will download')),
            ),
          ),
          IconButton(
            tooltip: 'Sign out',
            icon: const Icon(Icons.logout, size: 20),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
        bottom: TabBar(
          controller: _tabs,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          indicatorColor: AppColors.green,
          indicatorWeight: 3,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          labelStyle:
              const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
          tabs: const [
            Tab(text: 'Overview'),
            Tab(text: 'Registrations'),
            Tab(text: 'Alumni Meet'),
            Tab(text: 'Collections'),
          ],
        ),
      ),
      body: AnimatedBuilder(
        animation: AppStore.instance,
        builder: (context, _) => TabBarView(
          controller: _tabs,
          children: const [
            _OverviewTab(),
            _RegistrationsTab(),
            _MeetTab(),
            _MoneyTab(),
          ],
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
//  Chart shell
// -----------------------------------------------------------------------------

class _ChartCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final double height;
  final Widget chart;
  final Widget? legend;
  const _ChartCard({
    required this.title,
    required this.chart,
    this.subtitle,
    this.legend,
    this.height = 200,
  });

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: AppColors.blueDeep)),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(subtitle!,
                style: const TextStyle(fontSize: 12, color: AppColors.inkFaint)),
          ],
          const SizedBox(height: 18),
          SizedBox(height: height, child: chart),
          if (legend != null) ...[const SizedBox(height: 16), legend!],
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;
  final String value;
  const _LegendDot(this.color, this.label, this.value);
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(children: [
        Container(
            width: 9,
            height: 9,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 9),
        Expanded(
          child: Text(label,
              style: const TextStyle(fontSize: 12.5, color: AppColors.inkSoft)),
        ),
        Text(value,
            style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
                color: AppColors.blueDeep)),
      ]),
    );
  }
}

const List<Color> kSeriesColors = [
  AppColors.blue,
  AppColors.greenDeep,
  Color(0xFF5B9BD5),
  AppColors.gold,
  Color(0xFF8E9AAF),
  Color(0xFF2F7D5D),
  Color(0xFF9CC5A1),
];

// =============================================================================
//  TAB 1 — Overview
// =============================================================================

class _OverviewTab extends StatelessWidget {
  const _OverviewTab();

  @override
  Widget build(BuildContext context) {
    final s = AppStore.instance;
    final trend = s.trend(days: 14);
    final maxY = trend.fold<int>(1, (m, e) => e.value > m ? e.value : m);

    final counts = s.countByItem;
    final mix = <String, int>{
      'UG': counts[FeeItem.ug] ?? 0,
      'PG': counts[FeeItem.pg] ?? 0,
      'Research': counts[FeeItem.research] ?? 0,
      'Executive': counts[FeeItem.execResearch] ?? 0,
      'Life': counts[FeeItem.alumniLife] ?? 0,
      'Annual': counts[FeeItem.alumniAnnual] ?? 0,
      'Jubilee': counts[FeeItem.goldenJubilee] ?? 0,
    };
    final mixTotal = mix.values.fold(0, (a, b) => a + b);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 32),
      children: [
        Row(children: [
          Expanded(
              child: StatTile(
                  value: '${s.total}',
                  label: 'Total registrations',
                  icon: Icons.how_to_reg_outlined)),
          const SizedBox(width: 12),
          Expanded(
              child: StatTile(
                  value: inr(s.revenueCollected),
                  label: 'Collected',
                  icon: Icons.payments_outlined,
                  color: AppColors.greenDeep)),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(
              child: StatTile(
                  value: '${s.studentCount}',
                  label: 'New students',
                  icon: Icons.school_outlined)),
          const SizedBox(width: 12),
          Expanded(
              child: StatTile(
                  value: '${s.alumniCount}',
                  label: 'Alumni',
                  icon: Icons.groups_2_outlined,
                  color: AppColors.greenDeep)),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(
              child: StatTile(
                  value: '${s.meetAttendees}',
                  label: 'Attending the Meet',
                  icon: Icons.event_available_outlined,
                  color: AppColors.greenDeep)),
          const SizedBox(width: 12),
          Expanded(
              child: StatTile(
                  value: inr(s.revenuePending),
                  label: 'Payment pending',
                  icon: Icons.hourglass_bottom,
                  color: AppColors.amber)),
        ]),

        const SizedBox(height: 20),

        _ChartCard(
          title: 'Registrations, last 14 days',
          subtitle: 'Daily count across both applicant types',
          height: 190,
          chart: LineChart(
            LineChartData(
              minY: 0,
              maxY: (maxY + 2).toDouble(),
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                horizontalInterval: ((maxY + 2) / 3).ceilToDouble(),
                getDrawingHorizontalLine: (v) =>
                    FlLine(color: AppColors.rule, strokeWidth: 1),
              ),
              borderData: FlBorderData(show: false),
              lineTouchData: LineTouchData(enabled: false),
              titlesData: FlTitlesData(
                topTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: false)),
                rightTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: false)),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 30,
                    interval: ((maxY + 2) / 3).ceilToDouble(),
                    getTitlesWidget: (v, meta) => Text(v.toInt().toString(),
                        style: const TextStyle(
                            fontSize: 10, color: AppColors.inkFaint)),
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 26,
                    interval: 3,
                    getTitlesWidget: (v, meta) {
                      final i = v.toInt();
                      if (i < 0 || i >= trend.length) {
                        return const SizedBox.shrink();
                      }
                      return Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(shortDay(trend[i].key),
                            style: const TextStyle(
                                fontSize: 9.5, color: AppColors.inkFaint)),
                      );
                    },
                  ),
                ),
              ),
              lineBarsData: [
                LineChartBarData(
                  spots: [
                    for (int i = 0; i < trend.length; i++)
                      FlSpot(i.toDouble(), trend[i].value.toDouble())
                  ],
                  isCurved: true,
                  curveSmoothness: 0.28,
                  color: AppColors.blue,
                  barWidth: 3,
                  dotData: FlDotData(show: false),
                  belowBarData: BarAreaData(
                    show: true,
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        AppColors.blue.withOpacity(0.22),
                        AppColors.blue.withOpacity(0.0),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 14),

        _ChartCard(
          title: 'Category mix',
          subtitle: 'Share of every fee line selected',
          height: 190,
          chart: Row(children: [
            Expanded(
              flex: 4,
              child: PieChart(
                PieChartData(
                  sectionsSpace: 3,
                  centerSpaceRadius: 40,
                  pieTouchData: PieTouchData(enabled: false),
                  sections: [
                    for (int i = 0; i < mix.length; i++)
                      PieChartSectionData(
                        value: mix.values.elementAt(i).toDouble(),
                        color: kSeriesColors[i % kSeriesColors.length],
                        radius: 42,
                        title: mixTotal == 0
                            ? ''
                            : '${(mix.values.elementAt(i) * 100 / mixTotal).round()}%',
                        titleStyle: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: Colors.white),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              flex: 5,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (int i = 0; i < mix.length; i++)
                    _LegendDot(kSeriesColors[i % kSeriesColors.length],
                        mix.keys.elementAt(i), '${mix.values.elementAt(i)}'),
                ],
              ),
            ),
          ]),
        ),

        const SizedBox(height: 14),
        const _DepartmentBreakdown(),
        const SizedBox(height: 14),
        const _RecentStrip(),
      ],
    );
  }
}

class _DepartmentBreakdown extends StatelessWidget {
  const _DepartmentBreakdown();

  @override
  Widget build(BuildContext context) {
    final map = AppStore.instance.countByDepartment;
    final entries = map.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final top = entries.take(6).toList();
    final max = top.isEmpty ? 1 : top.first.value;

    return SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Top departments',
              style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: AppColors.blueDeep)),
          const SizedBox(height: 4),
          const Text('By number of registrations',
              style: TextStyle(fontSize: 12, color: AppColors.inkFaint)),
          const SizedBox(height: 16),
          for (final e in top) ...[
            Row(children: [
              Expanded(
                child: Text(e.key,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.ink)),
              ),
              const SizedBox(width: 10),
              Text('${e.value}',
                  style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.blueDeep)),
            ]),
            const SizedBox(height: 7),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: e.value / max,
                minHeight: 7,
                backgroundColor: AppColors.rule,
                valueColor:
                    const AlwaysStoppedAnimation<Color>(AppColors.green),
              ),
            ),
            const SizedBox(height: 14),
          ],
        ],
      ),
    );
  }
}

class _RecentStrip extends StatelessWidget {
  const _RecentStrip();
  @override
  Widget build(BuildContext context) {
    final recent = AppStore.instance.all.take(5).toList();
    return SoftCard(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Latest registrations',
              style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: AppColors.blueDeep)),
          const SizedBox(height: 10),
          for (final r in recent) _RegRow(r: r, dense: true),
        ],
      ),
    );
  }
}

// =============================================================================
//  TAB 2 — Registrations
// =============================================================================

class _RegistrationsTab extends StatefulWidget {
  const _RegistrationsTab();
  @override
  State<_RegistrationsTab> createState() => _RegistrationsTabState();
}

class _RegistrationsTabState extends State<_RegistrationsTab> {
  final _q = TextEditingController();
  String _filter = 'All';

  static const _filters = [
    'All',
    'New students',
    'Alumni',
    'Life members',
    'Jubilee',
    'Pending'
  ];

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  List<Registration> get _rows {
    final q = _q.text.trim().toLowerCase();
    return AppStore.instance.all.where((r) {
      final matchQ = q.isEmpty ||
          r.name.toLowerCase().contains(q) ||
          r.id.toLowerCase().contains(q) ||
          r.email.toLowerCase().contains(q) ||
          (r.department ?? '').toLowerCase().contains(q) ||
          r.mobile.contains(q);
      final matchF = switch (_filter) {
        'New students' => r.type == ApplicantType.newStudent,
        'Alumni' => r.type == ApplicantType.alumni,
        'Life members' => r.services.contains(FeeItem.alumniLife),
        'Jubilee' => r.services.contains(FeeItem.goldenJubilee),
        'Pending' => r.status == PayStatus.pending,
        _ => true,
      };
      return matchQ && matchF;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final rows = _rows;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
          child: TextField(
            controller: _q,
            onChanged: (_) => setState(() {}),
            style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600),
            decoration: InputDecoration(
              hintText: 'Search name, number, email, department',
              hintStyle:
                  const TextStyle(fontSize: 13.5, color: AppColors.inkFaint),
              prefixIcon:
                  const Icon(Icons.search, size: 20, color: AppColors.inkFaint),
              suffixIcon: _q.text.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.close, size: 18),
                      onPressed: () {
                        _q.clear();
                        setState(() {});
                      },
                    ),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            ),
          ),
        ),
        SizedBox(
          height: 42,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _filters.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (c, i) {
              final f = _filters[i];
              final sel = f == _filter;
              return GestureDetector(
                onTap: () => setState(() => _filter = f),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: sel ? AppColors.blue : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                        color: sel ? AppColors.blue : AppColors.rule),
                  ),
                  child: Text(f,
                      style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: sel ? Colors.white : AppColors.inkSoft)),
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 4),
          child: Row(children: [
            Text('${rows.length} record${rows.length == 1 ? '' : 's'}',
                style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.inkFaint)),
            const Spacer(),
            Text(inr(rows.fold<int>(0, (s, r) => s + r.amount)),
                style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: AppColors.blueDeep)),
          ]),
        ),
        Expanded(
          child: rows.isEmpty
              ? const _Empty(
                  icon: Icons.search_off,
                  title: 'No records match',
                  body: 'Clear the search box or pick a different filter.')
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
                  itemCount: rows.length,
                  itemBuilder: (c, i) => _RegRow(r: rows[i]),
                ),
        ),
      ],
    );
  }
}

class _RegRow extends StatelessWidget {
  final Registration r;
  final bool dense;
  const _RegRow({required this.r, this.dense = false});

  @override
  Widget build(BuildContext context) {
    final isStudent = r.type == ApplicantType.newStudent;
    final accent = isStudent ? AppColors.blue : AppColors.greenDeep;

    return Padding(
      padding: EdgeInsets.only(bottom: dense ? 8 : 10),
      child: SoftCard(
        padding: const EdgeInsets.all(13),
        border: dense ? Colors.transparent : AppColors.rule,
        background: dense ? const Color(0xFFFAFCFE) : Colors.white,
        onTap: () => showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.white,
          shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
          builder: (_) => _DetailSheet(r: r),
        ),
        child: Row(children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
                color: accent.withOpacity(0.10),
                borderRadius: BorderRadius.circular(11)),
            alignment: Alignment.center,
            child: Text(r.initials,
                style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: accent)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Expanded(
                    child: Text(r.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.blueDeep)),
                  ),
                  if (r.status == PayStatus.pending && !dense)
                    const Pill('Pending',
                        color: AppColors.amber, icon: Icons.schedule),
                ]),
                const SizedBox(height: 3),
                Text('${r.id} · ${r.primaryLabel}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 11.5, color: AppColors.inkFaint)),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text(inr(r.amount),
                style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppColors.blueDeep)),
            const SizedBox(height: 3),
            Text(shortDay(r.createdAt),
                style:
                    const TextStyle(fontSize: 11, color: AppColors.inkFaint)),
          ]),
        ]),
      ),
    );
  }
}

class _DetailSheet extends StatelessWidget {
  final Registration r;
  const _DetailSheet({required this.r});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                      color: AppColors.rule,
                      borderRadius: BorderRadius.circular(3)),
                ),
              ),
              const SizedBox(height: 20),
              Row(children: [
                Expanded(
                  child: Text(r.name,
                      style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: AppColors.blueDeep)),
                ),
                Pill(r.status == PayStatus.paid ? 'Paid' : 'Pending',
                    color: r.status == PayStatus.paid
                        ? AppColors.greenDeep
                        : AppColors.amber),
              ]),
              const SizedBox(height: 4),
              Text('${r.id} · ${r.type.label}',
                  style: const TextStyle(
                      fontSize: 12.5, color: AppColors.inkFaint)),
              const SizedBox(height: 18),
              SoftCard(
                background: AppColors.blueTint,
                border: AppColors.blueLine,
                child: Column(children: [
                  if (r.type == ApplicantType.newStudent) ...[
                    KeyValue('Category', labelOf(r.studentCategory!),
                        strong: true),
                    KeyValue('Course', r.course ?? '—'),
                  ] else ...[
                    KeyValue(
                        'Services',
                        r.services.isEmpty
                            ? 'Meet registration only'
                            : r.services.map(labelOf).join(', '),
                        strong: true),
                    KeyValue('Degree', '${r.degree} · ${r.yearOfPassing}'),
                    KeyValue('Hall ticket', r.hallTicket ?? 'Not provided'),
                  ],
                  KeyValue('Department', r.department ?? '—'),
                ]),
              ),
              const SizedBox(height: 14),
              SoftCard(
                child: Column(children: [
                  KeyValue('Mobile', r.mobile),
                  KeyValue('Email', r.email),
                  KeyValue('Attending Meet', r.attendingMeet ? 'Yes' : 'No'),
                  KeyValue('Awards interest', r.awardsInterest ? 'Yes' : 'No'),
                  KeyValue('Recorded on', fmtDateTime(r.createdAt)),
                  KeyValue('Amount', inr(r.amount), strong: true),
                ]),
              ),
              const SizedBox(height: 18),
              Row(children: [
                Expanded(
                  child: GhostButton(
                    label: 'Call',
                    icon: Icons.call_outlined,
                    onPressed: () =>
                        ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Dialling ${r.mobile}')),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: r.status == PayStatus.pending
                      ? PrimaryButton(
                          label: 'Mark as paid',
                          icon: Icons.check,
                          onPressed: () {
                            AppStore.instance.setStatus(r.id, PayStatus.paid);
                            Navigator.of(context).pop();
                          },
                        )
                      : GhostButton(
                          label: 'Resend receipt',
                          icon: Icons.mail_outline,
                          onPressed: () =>
                              ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Receipt sent to ${r.email}')),
                          ),
                        ),
                ),
              ]),
            ],
          ),
        ),
      ),
    );
  }
}

// =============================================================================
//  TAB 3 — Alumni Meet
// =============================================================================

class _MeetTab extends StatelessWidget {
  const _MeetTab();

  @override
  Widget build(BuildContext context) {
    final s = AppStore.instance;
    final attendees = s.all.where((e) => e.attendingMeet).toList();

    // Attendance grouped by decade of passing — useful for batch tables.
    final byDecade = <int, int>{};
    for (final a in attendees) {
      final y = a.yearOfPassing;
      if (y == null) continue;
      final d = (y ~/ 10) * 10;
      byDecade[d] = (byDecade[d] ?? 0) + 1;
    }
    final decades = byDecade.keys.toList()..sort();
    final maxD =
        byDecade.values.isEmpty ? 1 : byDecade.values.reduce((a, b) => a > b ? a : b);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 32),
      children: [
        SoftCard(
          background: AppColors.blueTint,
          border: AppColors.blueLine,
          child: Row(children: [
            const Crest(size: 44),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Grand Alumni Meet',
                      style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: AppColors.blueDeep)),
                  const SizedBox(height: 3),
                  Text('${fmtDate(kMeetDate)} · $kMeetVenue',
                      style: const TextStyle(
                          fontSize: 12, height: 1.4, color: AppColors.inkSoft)),
                ],
              ),
            ),
          ]),
        ),
        const SizedBox(height: 14),
        Row(children: [
          Expanded(
              child: StatTile(
                  value: '${s.meetAttendees}',
                  label: 'Confirmed attendees',
                  icon: Icons.event_available_outlined,
                  color: AppColors.greenDeep)),
          const SizedBox(width: 12),
          Expanded(
              child: StatTile(
                  value: '${s.awardsInterested}',
                  label: 'Awards interest',
                  icon: Icons.military_tech_outlined,
                  color: AppColors.gold)),
        ]),
        const SizedBox(height: 14),
        if (decades.isNotEmpty)
          _ChartCard(
            title: 'Attendance by batch decade',
            subtitle: 'Plan reunion tables and lunch counts',
            height: 190,
            chart: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: (maxD + 2).toDouble(),
                barTouchData: BarTouchData(enabled: false),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (v) =>
                      FlLine(color: AppColors.rule, strokeWidth: 1),
                ),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  topTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  rightTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 28,
                      getTitlesWidget: (v, meta) => Text(v.toInt().toString(),
                          style: const TextStyle(
                              fontSize: 10, color: AppColors.inkFaint)),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 26,
                      getTitlesWidget: (v, meta) {
                        final i = v.toInt();
                        if (i < 0 || i >= decades.length) {
                          return const SizedBox.shrink();
                        }
                        return Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text("'${decades[i] % 100}s",
                              style: const TextStyle(
                                  fontSize: 10, color: AppColors.inkFaint)),
                        );
                      },
                    ),
                  ),
                ),
                barGroups: [
                  for (int i = 0; i < decades.length; i++)
                    BarChartGroupData(x: i, barRods: [
                      BarChartRodData(
                        toY: byDecade[decades[i]]!.toDouble(),
                        width: 18,
                        color: AppColors.green,
                        borderRadius: BorderRadius.circular(5),
                      )
                    ]),
                ],
              ),
            ),
          ),
        const SizedBox(height: 14),
        Text('Attendee list · ${attendees.length}',
            style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: AppColors.inkFaint)),
        const SizedBox(height: 10),
        if (attendees.isEmpty)
          const _Empty(
              icon: Icons.event_busy,
              title: 'No confirmations yet',
              body: 'Attendees appear here as alumni complete the form.')
        else
          ...attendees.map((r) => _RegRow(r: r)),
      ],
    );
  }
}

// =============================================================================
//  TAB 4 — Collections
// =============================================================================

class _MoneyTab extends StatelessWidget {
  const _MoneyTab();

  @override
  Widget build(BuildContext context) {
    final s = AppStore.instance;
    final revenue = s.revenueByItem;
    final counts = s.countByItem;
    final items = FeeItem.values.where((f) => (counts[f] ?? 0) > 0).toList()
      ..sort((a, b) => (revenue[b] ?? 0).compareTo(revenue[a] ?? 0));
    final maxR = items.isEmpty ? 1 : (revenue[items.first] ?? 1);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 32),
      children: [
        SoftCard(
          padding: EdgeInsets.zero,
          child: Column(children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                    colors: [AppColors.blueDeep, AppColors.blue],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight),
                borderRadius: BorderRadius.vertical(top: Radius.circular(15)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Total collected',
                      style: TextStyle(fontSize: 12, color: Colors.white70)),
                  const SizedBox(height: 6),
                  Text(inr(s.revenueCollected),
                      style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w800,
                          color: Colors.white)),
                  const SizedBox(height: 12),
                  Row(children: [
                    _MiniStat('Pending', inr(s.revenuePending)),
                    const SizedBox(width: 24),
                    _MiniStat('Expected total', inr(s.revenueTotal)),
                  ]),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(children: [
                for (final f in items) ...[
                  Row(children: [
                    Icon(kFeeMatrix[f]!.icon,
                        size: 16,
                        color: f == FeeItem.goldenJubilee
                            ? AppColors.gold
                            : AppColors.blue),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(labelOf(f),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.ink)),
                    ),
                    Text('${counts[f]} × ${inr(feeOf(f))}',
                        style: const TextStyle(
                            fontSize: 11.5, color: AppColors.inkFaint)),
                    const SizedBox(width: 10),
                    SizedBox(
                      width: 72,
                      child: Text(inr(revenue[f] ?? 0),
                          textAlign: TextAlign.right,
                          style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                              color: AppColors.blueDeep)),
                    ),
                  ]),
                  const SizedBox(height: 7),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: (revenue[f] ?? 0) / maxR,
                      minHeight: 6,
                      backgroundColor: AppColors.rule,
                      valueColor: AlwaysStoppedAnimation<Color>(
                          f == FeeItem.goldenJubilee
                              ? AppColors.gold
                              : AppColors.blue),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                const Divider(height: 1),
                const SizedBox(height: 14),
                Row(children: [
                  const Expanded(
                    child: Text('Grand total',
                        style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: AppColors.blueDeep)),
                  ),
                  Text(inr(s.revenueTotal),
                      style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppColors.blueDeep)),
                ]),
              ]),
            ),
          ]),
        ),
        const SizedBox(height: 14),
        SoftCard(
          background: AppColors.greenTint,
          border: AppColors.greenTint,
          child: Row(children: [
            const Icon(Icons.info_outline, size: 18, color: AppColors.greenDeep),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'Figures are computed from the fee matrix in main.dart. Change an amount there and every screen updates.',
                style: TextStyle(
                    fontSize: 12.5, height: 1.5, color: AppColors.greenDeep),
              ),
            ),
          ]),
        ),
      ],
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label, value;
  const _MiniStat(this.label, this.value);
  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: const TextStyle(fontSize: 11, color: Colors.white70)),
      const SizedBox(height: 3),
      Text(value,
          style: const TextStyle(
              fontSize: 15, fontWeight: FontWeight.w800, color: Colors.white)),
    ]);
  }
}

// =============================================================================
//  Empty state
// =============================================================================

class _Empty extends StatelessWidget {
  final IconData icon;
  final String title, body;
  const _Empty({required this.icon, required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 58,
              height: 58,
              decoration: const BoxDecoration(
                  color: AppColors.blueTint, shape: BoxShape.circle),
              child: Icon(icon, size: 26, color: AppColors.blue),
            ),
            const SizedBox(height: 16),
            Text(title,
                style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.blueDeep)),
            const SizedBox(height: 6),
            Text(body,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 13, height: 1.55, color: AppColors.inkSoft)),
          ],
        ),
      ),
    );
  }
}
