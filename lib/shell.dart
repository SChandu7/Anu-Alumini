// =============================================================================
//  ANU ALUMNI ASSOCIATION  -  shell.dart
//  The tabbed glass shell that owns navigation for the public side of the
//  app: Home, Events, Fees, Profile — plus a floating Register button and
//  the About / FAQ pages pushed on top of it.
// =============================================================================

import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import 'admin.dart';
import 'main.dart';
import 'registration.dart';

// =============================================================================
//  SHELL
// =============================================================================

class AppShell extends StatefulWidget {
  const AppShell({super.key});
  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  void _goTab(int i) => setState(() => _index = i);

  void _register() {
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const RegistrationFlow()));
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeTab(onGoTab: _goTab, onRegister: _register),
      const EventsTab(),
      const FeesTab(),
      const ProfileTab(),
    ];

    return Scaffold(
      extendBody: true,
      body: Stack(
        children: [
          const AppBackground(),
          SafeArea(
            bottom: false,
            child: IndexedStack(index: _index, children: pages),
          ),
          Positioned(
            left: 18,
            right: 18,
            bottom: 18,
            child: _GlassNavBar(index: _index, onSelect: _goTab),
          ),
          Positioned(
            bottom: 44,
            left: 0,
            right: 0,
            child: Center(child: _RegisterDock(onTap: _register)),
          ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
//  Floating glass nav bar with a centre gap for the Register dock
// -----------------------------------------------------------------------------

class _GlassNavBar extends StatelessWidget {
  final int index;
  final ValueChanged<int> onSelect;
  const _GlassNavBar({required this.index, required this.onSelect});

  static const _items = [
    (Icons.cottage_outlined, Icons.cottage, 'Home'),
    (Icons.event_outlined, Icons.event, 'Events'),
    (Icons.receipt_long_outlined, Icons.receipt_long, 'Fees'),
    (Icons.person_outline, Icons.person, 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    return GlassPanel(
      radius: 26,
      opacity: 0.68,
      blur: 22,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
      child: SizedBox(
        height: 56,
        child: Row(
          children: [
            _navItem(0),
            _navItem(1),
            const SizedBox(width: 66), // gap for the Register dock
            _navItem(2),
            _navItem(3),
          ],
        ),
      ),
    );
  }

  Widget _navItem(int i) {
    final sel = i == index;
    final (outline, filled, label) = _items[i];
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => onSelect(i),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(sel ? filled : outline,
                  size: 22,
                  color: sel ? AppColors.blue : AppColors.inkFaint),
              const SizedBox(height: 3),
              Text(label,
                  style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: sel ? FontWeight.w800 : FontWeight.w600,
                      color: sel ? AppColors.blue : AppColors.inkFaint)),
              const SizedBox(height: 2),
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: sel ? 14 : 0,
                height: 3,
                decoration: BoxDecoration(
                    color: AppColors.green,
                    borderRadius: BorderRadius.circular(2)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The centre-docked, hovering Register button.
class _RegisterDock extends StatelessWidget {
  final VoidCallback onTap;
  const _RegisterDock({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
              color: AppColors.blue.withOpacity(0.35),
              blurRadius: 26,
              offset: const Offset(0, 10)),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                colors: [AppColors.green, AppColors.blue],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              border: Border.all(color: Colors.white.withOpacity(0.8), width: 2),
            ),
            child: const Icon(Icons.edit_note, color: Colors.white, size: 28),
          ),
        ),
      ),
    );
  }
}

// =============================================================================
//  HOME TAB
// =============================================================================

class HomeTab extends StatelessWidget {
  final ValueChanged<int> onGoTab;
  final VoidCallback onRegister;
  const HomeTab({super.key, required this.onGoTab, required this.onRegister});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 150),
      children: [
        Row(children: [
          const Crest(size: 40),
          const Expanded(
            child: Text('ANU Alumni Association',
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.blueDeep)),
          ),
          IconButton(
            tooltip: 'Administrator',
            icon: const Icon(Icons.lock_outline,
                size: 19, color: AppColors.inkFaint),
            onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const AdminLoginPage())),
          ),
        ]),
        const SizedBox(height: 14),

        // --------------------------- hero ---------------------------
        GlassPanel(
          radius: 28,
          padding: const EdgeInsets.all(22),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.blue.withOpacity(0.86), AppColors.blueDeep.withOpacity(0.90)],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Once a student,\nalways part of the campus.',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 23,
                      height: 1.25,
                      fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              Text('$kUniversityName · Alumni Association',
                  style: TextStyle(
                      color: Colors.white.withOpacity(0.85), fontSize: 12.5)),
              const SizedBox(height: 14),
              Row(children: [
                _chip('Est. $kFoundingYear'),
                const SizedBox(width: 8),
                _chip('Golden Jubilee 2026'),
              ]),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: onRegister,
                  icon: const Icon(Icons.arrow_forward, size: 17),
                  label: const Text('Register now',
                      style: TextStyle(fontWeight: FontWeight.w800)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.blueDeep,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // ------------------------ live stats ------------------------
        AnimatedBuilder(
          animation: AppStore.instance,
          builder: (context, _) {
            final s = AppStore.instance;
            return Row(children: [
              Expanded(
                  child: GlassStat(
                      value: '${s.total}',
                      label: 'Members',
                      icon: Icons.people_alt_outlined)),
              const SizedBox(width: 10),
              Expanded(
                  child: GlassStat(
                      value: '${s.lifeMembers}',
                      label: 'Life members',
                      icon: Icons.workspace_premium_outlined,
                      color: AppColors.greenDeep)),
              const SizedBox(width: 10),
              Expanded(
                  child: GlassStat(
                      value: '${s.meetAttendees}',
                      label: 'Attending Meet',
                      icon: Icons.event_available_outlined,
                      color: AppColors.greenDeep)),
            ]);
          },
        ),

        const SizedBox(height: 20),
        const GlassEyebrow('Quick access'),
        const SizedBox(height: 12),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 2.5,
          children: [
            _quickTile(Icons.edit_note, 'Register', AppColors.blue,
                onRegister),
            _quickTile(Icons.event_outlined, 'Events', AppColors.greenDeep,
                () => onGoTab(1)),
            _quickTile(Icons.receipt_long_outlined, 'Fee matrix',
                AppColors.blue, () => onGoTab(2)),
            _quickTile(Icons.person_outline, 'My profile', AppColors.greenDeep,
                () => onGoTab(3)),
          ],
        ),

        const SizedBox(height: 24),

        // ------------------------- about brief -------------------------
        const GlassEyebrow('About'),
        const SizedBox(height: 12),
        GlassPanel(
          radius: 22,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Building lifelong bonds since 1976',
                  style: TextStyle(
                      fontSize: 16.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.blueDeep)),
              const SizedBox(height: 8),
              const Text(
                'Established in 1976 at Guntur, Acharya Nagarjuna University has grown into one of Andhra Pradesh\u2019s largest affiliating universities. The Alumni Association keeps its graduates connected across the world.',
                style: TextStyle(fontSize: 13, height: 1.6, color: AppColors.inkSoft),
              ),
              const SizedBox(height: 14),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const AboutPage())),
                  icon: const Icon(Icons.arrow_forward, size: 15),
                  label: const Text('Read more',
                      style: TextStyle(fontWeight: FontWeight.w800)),
                  style: TextButton.styleFrom(foregroundColor: AppColors.blue),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // ---------------------- jubilee teaser ----------------------
        GlassPanel(
          radius: 22,
          onTap: () => onGoTab(1),
          gradient: LinearGradient(
            colors: [AppColors.gold.withOpacity(0.22), AppColors.goldTint.withOpacity(0.85)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          child: Row(children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.7),
                border: Border.all(color: AppColors.gold, width: 1.4),
              ),
              alignment: Alignment.center,
              child: const Text('50',
                  style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: AppColors.gold)),
            ),
            const SizedBox(width: 13),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Golden Jubilee · 02 Sep 2026',
                      style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF7A5C0F))),
                  SizedBox(height: 3),
                  Text('See the full-day schedule in Events',
                      style: TextStyle(fontSize: 11.5, color: Color(0xFF8A6E20))),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward, size: 16, color: Color(0xFF7A5C0F)),
          ]),
        ),

        const SizedBox(height: 16),

        // -------------------------- faq teaser --------------------------
        GlassPanel(
          radius: 22,
          onTap: () => Navigator.of(context)
              .push(MaterialPageRoute(builder: (_) => const FaqPage())),
          child: Row(children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                  color: AppColors.blueTint.withOpacity(0.9),
                  borderRadius: BorderRadius.circular(12)),
              child: const Icon(Icons.help_outline, color: AppColors.blue),
            ),
            const SizedBox(width: 13),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Questions before you register?',
                      style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.blueDeep)),
                  SizedBox(height: 3),
                  Text('Read the FAQ',
                      style: TextStyle(fontSize: 11.5, color: AppColors.inkSoft)),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward, size: 16, color: AppColors.blue),
          ]),
        ),

        const SizedBox(height: 20),
        Center(
          child: Text('$kUniversityName · $kUniversityCity',
              style: TextStyle(fontSize: 11, color: AppColors.inkFaint.withOpacity(0.9))),
        ),
      ],
    );
  }

  Widget _chip(String t) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.16),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withOpacity(0.35)),
        ),
        child: Text(t,
            style: const TextStyle(
                color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
      );

  Widget _quickTile(IconData icon, String label, Color color, VoidCallback onTap) {
    return GlassPanel(
      radius: 16,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      onTap: onTap,
      child: Row(children: [
        Container(
          width: 32,
          height: 32,
          decoration:
              BoxDecoration(color: color.withOpacity(0.14), borderRadius: BorderRadius.circular(9)),
          child: Icon(icon, size: 16, color: color),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  fontSize: 12.5, fontWeight: FontWeight.w700, color: AppColors.blueDeep)),
        ),
      ]),
    );
  }
}

// =============================================================================
//  EVENTS TAB
// =============================================================================

class EventsTab extends StatelessWidget {
  const EventsTab({super.key});

  static const _schedule = [
    ['09:00 AM', 'Registration & campus walk', 'Main Portico'],
    ['10:30 AM', 'Inaugural session', kMeetVenue],
    ['12:00 PM', 'Distinguished Alumni Awards', 'Convocation Hall'],
    ['01:15 PM', 'Reunion lunch, batch-wise tables', 'North Lawns'],
    ['03:00 PM', 'Department meet-ups', 'Respective blocks'],
    ['06:00 PM', 'Cultural evening & dinner', 'Open Air Theatre'],
  ];

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final days = kMeetDate.difference(DateTime(now.year, now.month, now.day)).inDays;

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 150),
      children: [
        const Text('Events',
            style: TextStyle(
                fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.blueDeep)),
        const SizedBox(height: 2),
        const Text('Everything happening around the Golden Jubilee',
            style: TextStyle(fontSize: 12.5, color: AppColors.inkSoft)),
        const SizedBox(height: 18),

        GlassPanel(
          radius: 26,
          gradient: LinearGradient(
            colors: [AppColors.blue.withOpacity(0.85), AppColors.blueDeep.withOpacity(0.9)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          child: Row(children: [
            Container(
              width: 60,
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.16),
                  borderRadius: BorderRadius.circular(12)),
              child: const Column(children: [
                Text('SEP',
                    style: TextStyle(
                        fontSize: 10,
                        letterSpacing: 1.5,
                        fontWeight: FontWeight.w800,
                        color: Colors.white)),
                Text('02',
                    style: TextStyle(
                        fontSize: 24, height: 1.1, fontWeight: FontWeight.w800, color: Colors.white)),
                Text('2026', style: TextStyle(fontSize: 10, color: Colors.white70)),
              ]),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Grand Alumni Meet',
                      style: TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white)),
                  const SizedBox(height: 4),
                  const Text(kMeetVenue,
                      style: TextStyle(fontSize: 12, color: Colors.white70)),
                  const SizedBox(height: 8),
                  Text(days < 0 ? 'Concluded' : days == 0 ? 'Happening today' : '$days days to go',
                      style: const TextStyle(
                          fontSize: 12, fontWeight: FontWeight.w800, color: Colors.white)),
                ],
              ),
            ),
          ]),
        ),

        const SizedBox(height: 16),
        const _RsvpCard(),
        const SizedBox(height: 22),

        const GlassEyebrow('The day, hour by hour'),
        const SizedBox(height: 12),
        GlassPanel(
          radius: 22,
          child: Column(
            children: [
              for (int i = 0; i < _schedule.length; i++)
                _EventRow(
                  time: _schedule[i][0],
                  title: _schedule[i][1],
                  place: _schedule[i][2],
                  isLast: i == _schedule.length - 1,
                ),
            ],
          ),
        ),

        const SizedBox(height: 22),
        const GlassEyebrow('50 years'),
        const SizedBox(height: 12),
        GlassPanel(
          radius: 22,
          gradient: LinearGradient(
            colors: [AppColors.gold.withOpacity(0.20), AppColors.goldTint.withOpacity(0.85)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Golden Jubilee Commemoration',
                  style: TextStyle(
                      fontSize: 15.5, fontWeight: FontWeight.w800, color: Color(0xFF7A5C0F))),
              const SizedBox(height: 10),
              const Text(
                'Alumni completing fifty years since graduation can request a numbered digital certificate, signed by the Vice-Chancellor. It is an optional add-on to any alumni registration.',
                style: TextStyle(fontSize: 12.5, height: 1.6, color: Color(0xFF6B5410)),
              ),
              const SizedBox(height: 12),
              Row(children: [
                Pill(inr(feeOf(FeeItem.goldenJubilee)),
                    color: AppColors.gold, icon: Icons.verified_outlined),
                const SizedBox(width: 8),
                const Pill('Optional add-on', color: Color(0xFF7A5C0F)),
              ]),
            ],
          ),
        ),
      ],
    );
  }
}

class _RsvpCard extends StatelessWidget {
  const _RsvpCard();
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppStore.instance,
      builder: (context, _) {
        final mine = AppStore.instance.mine;
        if (mine == null) {
          return GlassPanel(
            radius: 20,
            child: Row(children: [
              const Icon(Icons.event_seat_outlined, size: 20, color: AppColors.blue),
              const SizedBox(width: 12),
              const Expanded(
                child: Text('Register to RSVP for the Meet and see your status here.',
                    style: TextStyle(fontSize: 12.5, height: 1.5, color: AppColors.inkSoft)),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const RegistrationFlow())),
                child: const Text('Register', style: TextStyle(fontWeight: FontWeight.w800)),
              ),
            ]),
          );
        }
        final attending = mine.attendingMeet;
        return GlassPanel(
          radius: 20,
          child: Row(children: [
            Icon(attending ? Icons.check_circle : Icons.remove_circle_outline,
                size: 20, color: attending ? AppColors.greenDeep : AppColors.inkFaint),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                attending
                    ? 'You are marked as attending, ${mine.name.split(' ').first}.'
                    : 'You marked that you will not attend.',
                style: const TextStyle(
                    fontSize: 12.5, fontWeight: FontWeight.w700, color: AppColors.blueDeep),
              ),
            ),
          ]),
        );
      },
    );
  }
}

class _EventRow extends StatelessWidget {
  final String time, title, place;
  final bool isLast;
  const _EventRow(
      {required this.time, required this.title, required this.place, required this.isLast});

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 62,
            child: Text(time,
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.blue)),
          ),
          Column(children: [
            Container(
              width: 9,
              height: 9,
              margin: const EdgeInsets.only(top: 3),
              decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                  border: Border.all(color: AppColors.green, width: 2.2)),
            ),
            if (!isLast) Expanded(child: Container(width: 1.4, color: AppColors.blueLine)),
          ]),
          const SizedBox(width: 13),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.ink)),
                  const SizedBox(height: 3),
                  Text(place, style: const TextStyle(fontSize: 11.5, color: AppColors.inkFaint)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// =============================================================================
//  FEES TAB
// =============================================================================

class FeesTab extends StatelessWidget {
  const FeesTab({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 150),
      children: [
        const Text('Fee matrix',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.blueDeep)),
        const SizedBox(height: 2),
        const Text('One place for every amount in this app',
            style: TextStyle(fontSize: 12.5, color: AppColors.inkSoft)),
        const SizedBox(height: 18),
        GlassPanel(
          radius: 22,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _head('Newly admitted students'),
              ...kStudentCategories.map(_row),
              const SizedBox(height: 6),
              _head('Existing alumni'),
              ...kAlumniServices.map(_row),
              const SizedBox(height: 6),
              _head('Included'),
              Row(children: [
                const Icon(Icons.event_seat_outlined, size: 17, color: AppColors.greenDeep),
                const SizedBox(width: 11),
                const Expanded(
                  child: Text('Alumni Meet registration',
                      style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: AppColors.ink)),
                ),
                const Text('No charge',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.greenDeep)),
              ]),
            ],
          ),
        ),
        const SizedBox(height: 16),
        GlassPanel(
          radius: 20,
          child: Row(children: [
            const Icon(Icons.info_outline, size: 18, color: AppColors.blue),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'Alumni services add up — combine Life Membership or Annual Renewal with the Golden Jubilee certificate in one payment.',
                style: TextStyle(fontSize: 12.5, height: 1.55, color: AppColors.inkSoft),
              ),
            ),
          ]),
        ),
      ],
    );
  }

  Widget _head(String t) => Padding(
        padding: const EdgeInsets.only(bottom: 10, top: 4),
        child: Text(t.toUpperCase(),
            style: const TextStyle(
                fontSize: 10.5, letterSpacing: 1.3, fontWeight: FontWeight.w800, color: AppColors.inkFaint)),
      );

  Widget _row(FeeItem f) {
    final spec = kFeeMatrix[f]!;
    final isJubilee = f == FeeItem.goldenJubilee;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(children: [
        Icon(spec.icon, size: 18, color: isJubilee ? AppColors.gold : AppColors.blue),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(spec.label,
                  style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: AppColors.ink)),
              const SizedBox(height: 2),
              Text(spec.blurb, style: const TextStyle(fontSize: 11.5, color: AppColors.inkFaint)),
            ],
          ),
        ),
        Text(inr(spec.amount),
            style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: isJubilee ? AppColors.gold : AppColors.blueDeep)),
      ]),
    );
  }
}

// =============================================================================
//  PROFILE TAB
// =============================================================================

class ProfileTab extends StatefulWidget {
  const ProfileTab({super.key});
  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  bool _notifications = true;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppStore.instance,
      builder: (context, _) {
        final mine = AppStore.instance.mine;
        return ListView(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 150),
          children: [
            const Text('Profile',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.blueDeep)),
            const SizedBox(height: 2),
            const Text('Your membership, in one card',
                style: TextStyle(fontSize: 12.5, color: AppColors.inkSoft)),
            const SizedBox(height: 18),
            if (mine == null) _NoProfileCard() else _MembershipCard(reg: mine),
            const SizedBox(height: 22),
            const GlassEyebrow('Association'),
            const SizedBox(height: 12),
            GlassPanel(
              radius: 22,
              padding: EdgeInsets.zero,
              child: Column(children: [
                _menuRow(
                  icon: Icons.help_outline,
                  title: 'Help & FAQ',
                  subtitle: 'Answers before you register',
                  onTap: () => Navigator.of(context)
                      .push(MaterialPageRoute(builder: (_) => const FaqPage())),
                ),
                _divider(),
                _menuRow(
                  icon: Icons.account_balance_outlined,
                  title: 'About the Association',
                  subtitle: 'History, facts and membership benefits',
                  onTap: () => Navigator.of(context)
                      .push(MaterialPageRoute(builder: (_) => const AboutPage())),
                ),
                _divider(),
                _menuRow(
                  icon: Icons.lock_outline,
                  title: 'Admin panel',
                  subtitle: 'Office staff sign-in',
                  onTap: () => Navigator.of(context)
                      .push(MaterialPageRoute(builder: (_) => const AdminLoginPage())),
                ),
              ]),
            ),
            const SizedBox(height: 16),
            const GlassEyebrow('Preferences'),
            const SizedBox(height: 12),
            GlassPanel(
              radius: 22,
              padding: EdgeInsets.zero,
              child: Column(children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  child: Row(children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                          color: AppColors.blueTint.withOpacity(0.9),
                          borderRadius: BorderRadius.circular(11)),
                      child: const Icon(Icons.notifications_outlined, size: 19, color: AppColors.blue),
                    ),
                    const SizedBox(width: 13),
                    const Expanded(
                      child: Text('Notifications',
                          style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: AppColors.ink)),
                    ),
                    Switch.adaptive(
                      value: _notifications,
                      activeColor: AppColors.blue,
                      onChanged: (v) => setState(() => _notifications = v),
                    ),
                  ]),
                ),
              ]),
            ),
            const SizedBox(height: 20),
            Center(
              child: Text('$kUniversityName Alumni Association · v1.0.0',
                  style: TextStyle(fontSize: 11, color: AppColors.inkFaint.withOpacity(0.9))),
            ),
          ],
        );
      },
    );
  }

  Widget _divider() => const Divider(height: 1, indent: 16, endIndent: 16, color: AppColors.rule);

  Widget _menuRow({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          child: Row(children: [
            Container(
              width: 38,
              height: 38,
              decoration:
                  BoxDecoration(color: AppColors.greenTint.withOpacity(0.9), borderRadius: BorderRadius.circular(11)),
              child: Icon(icon, size: 19, color: AppColors.greenDeep),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: AppColors.ink)),
                  const SizedBox(height: 2),
                  Text(subtitle, style: const TextStyle(fontSize: 11.5, color: AppColors.inkFaint)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, size: 18, color: AppColors.inkFaint),
          ]),
        ),
      ),
    );
  }
}

class _NoProfileCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GlassPanel(
      radius: 26,
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Crest(size: 46),
          const SizedBox(height: 14),
          const Text('You are not registered yet',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.blueDeep)),
          const SizedBox(height: 8),
          const Text(
            'Complete the registration form to get your digital membership card, QR code and receipt right here.',
            style: TextStyle(fontSize: 12.5, height: 1.6, color: AppColors.inkSoft),
          ),
          const SizedBox(height: 16),
          PrimaryButton(
            label: 'Register now',
            icon: Icons.arrow_forward,
            onPressed: () => Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => const RegistrationFlow())),
          ),
        ],
      ),
    );
  }
}

class _MembershipCard extends StatelessWidget {
  final Registration reg;
  const _MembershipCard({required this.reg});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        GlassPanel(
          radius: 26,
          padding: const EdgeInsets.all(20),
          gradient: LinearGradient(
            colors: [AppColors.blueDeep.withOpacity(0.92), AppColors.greenDeep.withOpacity(0.85)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                const Crest(size: 40, onDark: true),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(reg.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: Colors.white)),
                      const SizedBox(height: 2),
                      Text(reg.type.label,
                          style: TextStyle(fontSize: 11.5, color: Colors.white.withOpacity(0.8))),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                  decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.18),
                      borderRadius: BorderRadius.circular(20)),
                  child: Text(reg.status == PayStatus.paid ? 'Paid' : 'Pending',
                      style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: Colors.white)),
                ),
              ]),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.94), borderRadius: BorderRadius.circular(14)),
                child: QrImageView(
                  data: reg.id,
                  version: QrVersions.auto,
                  size: 132,
                  backgroundColor: Colors.white,
                  eyeStyle: const QrEyeStyle(eyeShape: QrEyeShape.square, color: AppColors.blueDeep),
                  dataModuleStyle:
                      const QrDataModuleStyle(dataModuleShape: QrDataModuleShape.square, color: AppColors.ink),
                ),
              ),
              const SizedBox(height: 14),
              Row(children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('MEMBER ID',
                          style: TextStyle(fontSize: 9.5, letterSpacing: 1, color: Colors.white.withOpacity(0.7))),
                      const SizedBox(height: 3),
                      Text(reg.id,
                          style: const TextStyle(
                              fontSize: 15, fontWeight: FontWeight.w800, letterSpacing: 0.5, color: Colors.white)),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('CATEGORY',
                        style: TextStyle(fontSize: 9.5, letterSpacing: 1, color: Colors.white.withOpacity(0.7))),
                    const SizedBox(height: 3),
                    Text(reg.primaryLabel,
                        style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: Colors.white)),
                  ],
                ),
              ]),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(children: [
          Expanded(
            child: _actionTile(Icons.download_outlined, 'Download', () {
              ScaffoldMessenger.of(context)
                  .showSnackBar(const SnackBar(content: Text('Card saved to your gallery')));
            }),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _actionTile(Icons.ios_share, 'Share', () {
              ScaffoldMessenger.of(context)
                  .showSnackBar(const SnackBar(content: Text('Share sheet opened')));
            }),
          ),
        ]),
        const SizedBox(height: 16),
        GlassPanel(
          radius: 20,
          child: Column(children: [
            KeyValue('Department', reg.department ?? '—'),
            KeyValue('Mobile', reg.mobile),
            KeyValue('Email', reg.email),
            KeyValue('Attending Meet', reg.attendingMeet ? 'Yes · 02 Sep 2026' : 'No'),
            KeyValue('Registered on', fmtDateTime(reg.createdAt)),
            KeyValue('Amount paid', inr(reg.amount), strong: true),
          ]),
        ),
        if (reg.services.contains(FeeItem.goldenJubilee)) ...[
          const SizedBox(height: 16),
          CertificateCta(reg: reg),
        ],
      ],
    );
  }

  Widget _actionTile(IconData icon, String label, VoidCallback onTap) {
    return GlassPanel(
      radius: 16,
      padding: const EdgeInsets.symmetric(vertical: 13),
      onTap: onTap,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 17, color: AppColors.blue),
          const SizedBox(width: 8),
          Text(label, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: AppColors.blueDeep)),
        ],
      ),
    );
  }
}

// =============================================================================
//  ABOUT PAGE
// =============================================================================

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  static const _benefits = [
    [Icons.badge_outlined, 'Digital membership card', 'A verifiable card with your batch, department and membership number.'],
    [Icons.local_library_outlined, 'Library & campus access', 'Reading-room privileges and guest entry on production of the card.'],
    [Icons.handshake_outlined, 'Mentorship & referrals', 'Opt in to guide current students or post openings from your workplace.'],
    [Icons.mail_outline, 'Association mailer', 'Convocation notices, chapter meet-ups and the annual report.'],
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const AppBackground(),
          SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 40),
              children: [
                Row(children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.arrow_back, color: AppColors.blueDeep),
                  ),
                  const Text('About',
                      style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.blueDeep)),
                ]),
                const SizedBox(height: 8),
                GlassPanel(
                  radius: 26,
                  gradient: LinearGradient(
                    colors: [AppColors.blue.withOpacity(0.85), AppColors.blueDeep.withOpacity(0.9)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Crest(size: 46, onDark: true),
                      const SizedBox(height: 14),
                      const Text('Building lifelong bonds since 1976',
                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Colors.white)),
                      const SizedBox(height: 8),
                      Text(
                        'Established in 1976 at Guntur, $kUniversityName is one of Andhra Pradesh\u2019s largest affiliating universities, spanning engineering, sciences, pharmacy, law, commerce and the humanities. The Alumni Association keeps its graduates connected across the world.',
                        style: TextStyle(fontSize: 12.5, height: 1.6, color: Colors.white.withOpacity(0.88)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Row(children: [
                  Expanded(child: GlassStat(value: '$kFoundingYear', label: 'Founded', icon: Icons.flag_outlined)),
                  const SizedBox(width: 10),
                  Expanded(child: GlassStat(value: '3 L+', label: 'Alumni', icon: Icons.groups_outlined)),
                  const SizedBox(width: 10),
                  Expanded(child: GlassStat(value: '450+', label: 'Colleges', icon: Icons.apartment_outlined)),
                ]),
                const SizedBox(height: 22),
                const GlassEyebrow('Membership'),
                const SizedBox(height: 12),
                ..._benefits.map((e) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: GlassPanel(
                        radius: 18,
                        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                                color: AppColors.greenTint.withOpacity(0.9), borderRadius: BorderRadius.circular(11)),
                            child: Icon(e[0] as IconData, size: 19, color: AppColors.greenDeep),
                          ),
                          const SizedBox(width: 13),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(e[1] as String,
                                    style: const TextStyle(
                                        fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.blueDeep)),
                                const SizedBox(height: 4),
                                Text(e[2] as String,
                                    style: const TextStyle(fontSize: 12.5, height: 1.5, color: AppColors.inkSoft)),
                              ],
                            ),
                          ),
                        ]),
                      ),
                    )),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// =============================================================================
//  FAQ PAGE
// =============================================================================

class FaqPage extends StatelessWidget {
  const FaqPage({super.key});

  static const _faqs = [
    ['Can I pick more than one alumni service?',
      'Yes. Life membership, annual renewal and the Jubilee certificate can be combined — the payable amount adds them up before you pay.'],
    ['I do not remember my hall ticket number.',
      'Leave it blank. It only speeds up verification against the university register; your year, degree and department are enough.'],
    ['How do I nominate someone for a Distinguished Alumni Award?',
      'Tick the interest box in the form. The nomination form itself lives on the university website and is handled by the awards committee.'],
    ['What happens after I pay?',
      'You get a registration number on screen. Save the receipt — the association verifies the payment and emails your membership card.'],
    ['Can I change my details after submitting?',
      'Not yet in this demo — write to the association office and they can amend it on your behalf.'],
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const AppBackground(),
          SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 40),
              children: [
                Row(children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.arrow_back, color: AppColors.blueDeep),
                  ),
                  const Text('Help & FAQ',
                      style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.blueDeep)),
                ]),
                const SizedBox(height: 8),
                GlassPanel(
                  radius: 22,
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                  child: Theme(
                    data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                    child: Column(
                      children: [
                        for (int i = 0; i < _faqs.length; i++)
                          Column(children: [
                            if (i != 0) const Divider(height: 1, indent: 16, endIndent: 16, color: AppColors.rule),
                            ExpansionTile(
                              tilePadding: const EdgeInsets.symmetric(horizontal: 14),
                              childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                              iconColor: AppColors.blue,
                              collapsedIconColor: AppColors.inkFaint,
                              title: Text(_faqs[i][0],
                                  style: const TextStyle(
                                      fontSize: 13.5, fontWeight: FontWeight.w700, color: AppColors.blueDeep)),
                              children: [
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text(_faqs[i][1],
                                      style: const TextStyle(fontSize: 13, height: 1.6, color: AppColors.inkSoft)),
                                ),
                              ],
                            ),
                          ]),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                GlassPanel(
                  radius: 20,
                  child: Row(children: [
                    const Icon(Icons.mail_outline, size: 18, color: AppColors.blue),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text('Still stuck? $kAssociationEmail · $kAssociationPhone',
                          style: TextStyle(fontSize: 12.5, color: AppColors.inkSoft)),
                    ),
                  ]),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
