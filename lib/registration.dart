// =============================================================================
//  ANU ALUMNI ASSOCIATION  -  registration.dart
//  The multi-step registration form:
//    1. Identify yourself
//    2. Details            (student form OR alumni form)
//    3. Alumni Meet        (alumni; see kShowMeetStepToNewStudents in main.dart)
//    4. Payment & declaration  ->  Receipt
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';

import 'certificate.dart';
import 'main.dart';

// ---------------------------------------------------------------------------
//  Draft — everything the user has entered so far.
// ---------------------------------------------------------------------------

class _Draft {
  ApplicantType? type;

  // student
  FeeItem? studentCategory;
  final name = TextEditingController();
  final course = TextEditingController();
  final department = TextEditingController();
  final mobile = TextEditingController();
  final email = TextEditingController();

  // alumni
  final Set<FeeItem> services = {};
  bool meetRegistered = false;
  final yearOfPassing = TextEditingController();
  final degree = TextEditingController();
  final hallTicket = TextEditingController();

  // section 4
  bool? attendingMeet;
  bool? awardsInterest;

  bool declared = false;

  int get amount {
    if (type == ApplicantType.newStudent) {
      return studentCategory == null ? 0 : feeOf(studentCategory!);
    }
    return services.fold(0, (s, f) => s + feeOf(f));
  }

  List<FeeItem> get lines => type == ApplicantType.newStudent
      ? (studentCategory == null ? const [] : [studentCategory!])
      : services.toList();

  /// Whether the personal-detail fields are all currently empty.
  bool get detailsEmpty =>
      name.text.isEmpty &&
      mobile.text.isEmpty &&
      email.text.isEmpty &&
      course.text.isEmpty &&
      degree.text.isEmpty &&
      department.text.isEmpty &&
      yearOfPassing.text.isEmpty &&
      hallTicket.text.isEmpty;

  /// One-tap prefill with plausible values for a fast run-through.
  void autofill() {
    if (type == ApplicantType.newStudent) {
      final cat = studentCategory ?? FeeItem.ug;
      studentCategory = cat;
      final s = SampleDetails.forStudent(cat);
      name.text = s.name;
      course.text = s.course;
      department.text = s.department;
      mobile.text = s.mobile;
      email.text = s.email;
    } else {
      final s = SampleDetails.forAlumni();
      name.text = s.name;
      degree.text = s.degree;
      department.text = s.department;
      yearOfPassing.text = '${s.yearOfPassing}';
      hallTicket.text = s.hallTicket;
      mobile.text = s.mobile;
      email.text = s.email;
    }
  }

  /// Wipe just the personal-detail fields (keeps category/service choices).
  void clearDetails() {
    for (final c in [name, course, department, mobile, email, degree, yearOfPassing, hallTicket]) {
      c.clear();
    }
  }

  void dispose() {
    for (final c in [
      name, course, department, mobile, email, yearOfPassing, degree, hallTicket
    ]) {
      c.dispose();
    }
  }
}

// ---------------------------------------------------------------------------
//  Flow
// ---------------------------------------------------------------------------

class RegistrationFlow extends StatefulWidget {
  final ApplicantType? initialType;
  const RegistrationFlow({super.key, this.initialType});

  @override
  State<RegistrationFlow> createState() => _RegistrationFlowState();
}

class _RegistrationFlowState extends State<RegistrationFlow> {
  final _d = _Draft();
  int _step = 0;
  bool _submitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _d.type = widget.initialType;
  }

  @override
  void dispose() {
    _d.dispose();
    super.dispose();
  }

  bool get _showsMeetStep =>
      _d.type == ApplicantType.alumni || kShowMeetStepToNewStudents;

  List<String> get _stepNames => [
        'You',
        'Details',
        if (_showsMeetStep) 'Meet',
        'Pay',
      ];

  // ------------------------------ validation ------------------------------

  String? _validateCurrent() {
    switch (_stepNames[_step]) {
      case 'You':
        if (_d.type == null) return 'Choose one option to continue.';
        return null;

      case 'Details':
        if (_d.type == ApplicantType.newStudent) {
          if (_d.studentCategory == null) return 'Select your student category.';
          if (_d.name.text.trim().length < 3) return 'Enter your full name.';
          if (_d.course.text.trim().isEmpty) return 'Enter your course.';
          if (_d.department.text.trim().isEmpty) {
            return 'Enter your department or college.';
          }
        } else {
          if (_d.services.isEmpty && !_d.meetRegistered) {
            return 'Select at least one option above.';
          }
          if (_d.name.text.trim().length < 3) return 'Enter your full name.';
          final y = int.tryParse(_d.yearOfPassing.text.trim());
          if (y == null || y < 1930 || y > DateTime.now().year) {
            return 'Enter a valid year of passing.';
          }
          if (_d.degree.text.trim().isEmpty) return 'Enter your degree.';
          if (_d.department.text.trim().isEmpty) return 'Enter your department.';
        }
        if (!RegExp(r'^[6-9]\d{9}$').hasMatch(_d.mobile.text.trim())) {
          return 'Enter a 10-digit Indian mobile number.';
        }
        if (!RegExp(r'^[\w.\-+]+@[\w\-]+\.[\w.\-]+$')
            .hasMatch(_d.email.text.trim())) {
          return 'Enter a valid email address.';
        }
        return null;

      case 'Meet':
        if (_d.attendingMeet == null) {
          return 'Let us know if you will attend the Meet.';
        }
        if (_d.awardsInterest == null) {
          return 'Answer the Distinguished Alumni Awards question.';
        }
        return null;

      case 'Pay':
        if (!_d.declared) return 'Tick the declaration to submit.';
        return null;
    }
    return null;
  }

  void _next() {
    final err = _validateCurrent();
    if (err != null) {
      setState(() => _error = err);
      HapticFeedback.mediumImpact();
      return;
    }
    setState(() => _error = null);
    if (_step < _stepNames.length - 1) {
      setState(() => _step++);
    } else {
      _submit();
    }
  }

  void _back() {
    if (_step == 0) {
      Navigator.of(context).pop();
    } else {
      setState(() {
        _error = null;
        _step--;
      });
    }
  }

  Future<void> _submit() async {
    setState(() => _submitting = true);
    await Future.delayed(const Duration(milliseconds: 900)); // fake network
    final id = 'AUA${DateTime.now().millisecondsSinceEpoch % 100000}';
    final reg = Registration(
      id: id,
      type: _d.type!,
      name: _d.name.text.trim(),
      mobile: _d.mobile.text.trim(),
      email: _d.email.text.trim(),
      studentCategory: _d.studentCategory,
      course: _d.type == ApplicantType.newStudent
          ? _d.course.text.trim()
          : null,
      department: _d.department.text.trim(),
      services: _d.services.toList(),
      meetRegistered: _d.meetRegistered,
      yearOfPassing: int.tryParse(_d.yearOfPassing.text.trim()),
      degree: _d.type == ApplicantType.alumni ? _d.degree.text.trim() : null,
      hallTicket: _d.hallTicket.text.trim().isEmpty
          ? null
          : _d.hallTicket.text.trim(),
      attendingMeet: _d.attendingMeet ?? false,
      awardsInterest: _d.awardsInterest ?? false,
      amount: _d.amount,
      status: PayStatus.paid,
      createdAt: DateTime.now(),
    );
    AppStore.instance.add(reg);
    AppStore.instance.setMine(reg);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => ReceiptPage(reg: reg)));
  }

  // -------------------------------- build --------------------------------

  @override
  Widget build(BuildContext context) {
    final isLast = _step == _stepNames.length - 1;
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppColors.blueDeep),
            onPressed: _back),
        title: const Text('Registration',
            style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.blueDeep)),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(58),
          child: _StepBar(names: _stepNames, index: _step),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: KeyedSubtree(
                  key: ValueKey('${_stepNames[_step]}_${_d.type}'),
                  child: _buildStep(),
                ),
              ),
            ),
          ),
          _Footer(
            error: _error,
            amount: _d.amount,
            showAmount: _stepNames[_step] != 'You',
            label: isLast ? 'Pay and submit' : 'Continue',
            icon: isLast ? Icons.check_circle_outline : Icons.arrow_forward,
            loading: _submitting,
            onPressed: _next,
          ),
        ],
      ),
    );
  }

  Widget _buildStep() {
    switch (_stepNames[_step]) {
      case 'You':
        return _IdentifyStep(
          selected: _d.type,
          onSelect: (t) => setState(() {
            _d.type = t;
            _error = null;
          }),
        );
      case 'Details':
        return _d.type == ApplicantType.newStudent
            ? _StudentStep(d: _d, refresh: () => setState(() {}))
            : _AlumniStep(d: _d, refresh: () => setState(() {}));
      case 'Meet':
        return _MeetStep(d: _d, refresh: () => setState(() {}));
      default:
        return _PaymentStep(d: _d, refresh: () => setState(() {}));
    }
  }
}

// ---------------------------------------------------------------------------
//  Step bar
// ---------------------------------------------------------------------------

class _StepBar extends StatelessWidget {
  final List<String> names;
  final int index;
  const _StepBar({required this.names, required this.index});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
      color: Colors.white,
      child: Row(
        children: [
          for (int i = 0; i < names.length; i++) ...[
            _dot(i),
            if (i != names.length - 1)
              Expanded(
                child: Container(
                  height: 2,
                  margin: const EdgeInsets.symmetric(horizontal: 6),
                  color: i < index ? AppColors.green : AppColors.rule,
                ),
              ),
          ],
        ],
      ),
    );
  }

  Widget _dot(int i) {
    final done = i < index;
    final active = i == index;
    return Row(mainAxisSize: MainAxisSize.min, children: [
      AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: done
              ? AppColors.green
              : active
                  ? AppColors.blue
                  : Colors.white,
          border: Border.all(
              color: done || active ? Colors.transparent : AppColors.rule,
              width: 1.5),
        ),
        alignment: Alignment.center,
        child: done
            ? const Icon(Icons.check, size: 14, color: Colors.white)
            : Text('${i + 1}',
                style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: active ? Colors.white : AppColors.inkFaint)),
      ),
      if (active) ...[
        const SizedBox(width: 7),
        Text(names[i],
            style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
                color: AppColors.blueDeep)),
      ],
    ]);
  }
}

// ---------------------------------------------------------------------------
//  Sticky footer: error line + amount + CTA
// ---------------------------------------------------------------------------

class _Footer extends StatelessWidget {
  final String? error;
  final int amount;
  final bool showAmount, loading;
  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  const _Footer({
    required this.error,
    required this.amount,
    required this.showAmount,
    required this.label,
    required this.icon,
    required this.loading,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.rule)),
      ),
      padding: EdgeInsets.fromLTRB(
          20, 14, 20, 14 + MediaQuery.of(context).padding.bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (error != null) ...[
            Row(children: [
              const Icon(Icons.error_outline, size: 16, color: AppColors.danger),
              const SizedBox(width: 8),
              Expanded(
                child: Text(error!,
                    style: const TextStyle(
                        fontSize: 12.5,
                        height: 1.4,
                        fontWeight: FontWeight.w600,
                        color: AppColors.danger)),
              ),
            ]),
            const SizedBox(height: 12),
          ],
          Row(children: [
            if (showAmount) ...[
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Payable',
                      style:
                          TextStyle(fontSize: 11, color: AppColors.inkFaint)),
                  const SizedBox(height: 2),
                  Text(inr(amount),
                      style: const TextStyle(
                          fontSize: 20,
                          height: 1,
                          fontWeight: FontWeight.w800,
                          color: AppColors.blueDeep)),
                ],
              ),
              const SizedBox(width: 18),
            ],
            Expanded(
              child: PrimaryButton(
                  label: label,
                  icon: icon,
                  loading: loading,
                  onPressed: onPressed),
            ),
          ]),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
//  Reusable form furniture
// ---------------------------------------------------------------------------

class _Field extends StatelessWidget {
  final TextEditingController c;
  final String label;
  final String? hint;
  final IconData icon;
  final TextInputType? keyboard;
  final int? maxLength;
  final bool optional;
  final List<TextInputFormatter>? formatters;

  const _Field({
    required this.c,
    required this.label,
    required this.icon,
    this.hint,
    this.keyboard,
    this.maxLength,
    this.optional = false,
    this.formatters,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextField(
        controller: c,
        keyboardType: keyboard,
        maxLength: maxLength,
        inputFormatters: formatters,
        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        decoration: InputDecoration(
          labelText: optional ? '$label (optional)' : label,
          hintText: hint,
          counterText: '',
          prefixIcon: Icon(icon, size: 19, color: AppColors.inkFaint),
        ),
      ),
    );
  }
}

/// Single-choice card used for identity and student category.
class _RadioCard extends StatelessWidget {
  final bool selected;
  final String title;
  final String? subtitle;
  final String? trailing;
  final IconData icon;
  final VoidCallback onTap;

  const _RadioCard({
    required this.selected,
    required this.title,
    required this.icon,
    required this.onTap,
    this.subtitle,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: SoftCard(
        onTap: onTap,
        padding: const EdgeInsets.all(15),
        background: selected ? AppColors.blueTint : Colors.white,
        border: selected ? AppColors.blue : AppColors.rule,
        child: Row(children: [
          Icon(icon,
              size: 20,
              color: selected ? AppColors.blue : AppColors.inkFaint),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color:
                            selected ? AppColors.blueDeep : AppColors.ink)),
                if (subtitle != null) ...[
                  const SizedBox(height: 3),
                  Text(subtitle!,
                      style: const TextStyle(
                          fontSize: 12, color: AppColors.inkSoft, height: 1.4)),
                ],
              ],
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: 10),
            Text(trailing!,
                style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: selected ? AppColors.blue : AppColors.inkSoft)),
          ],
          const SizedBox(width: 10),
          AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: selected ? AppColors.blue : Colors.white,
              border: Border.all(
                  color: selected ? AppColors.blue : AppColors.inkFaint,
                  width: 1.6),
            ),
            child: selected
                ? const Icon(Icons.check, size: 13, color: Colors.white)
                : null,
          ),
        ]),
      ),
    );
  }
}

/// Multi-choice card used for alumni services.
class _CheckCard extends StatelessWidget {
  final bool selected;
  final String title, subtitle;
  final String trailing;
  final IconData icon;
  final Color accent;
  final VoidCallback onTap;

  const _CheckCard({
    required this.selected,
    required this.title,
    required this.subtitle,
    required this.trailing,
    required this.icon,
    required this.onTap,
    this.accent = AppColors.blue,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: SoftCard(
        onTap: onTap,
        padding: const EdgeInsets.all(15),
        background: selected ? accent.withOpacity(0.06) : Colors.white,
        border: selected ? accent : AppColors.rule,
        child: Row(children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            width: 21,
            height: 21,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(6),
              color: selected ? accent : Colors.white,
              border: Border.all(
                  color: selected ? accent : AppColors.inkFaint, width: 1.6),
            ),
            child: selected
                ? const Icon(Icons.check, size: 14, color: Colors.white)
                : null,
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Icon(icon, size: 15, color: accent),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Text(title,
                        style: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.blueDeep)),
                  ),
                ]),
                const SizedBox(height: 4),
                Text(subtitle,
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.inkSoft, height: 1.4)),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(trailing,
              style: TextStyle(
                  fontSize: 14, fontWeight: FontWeight.w800, color: accent)),
        ]),
      ),
    );
  }
}

/// Yes / No segmented question.
class _YesNo extends StatelessWidget {
  final String question;
  final String? help;
  final bool? value;
  final ValueChanged<bool> onChanged;
  const _YesNo(
      {required this.question,
      required this.value,
      required this.onChanged,
      this.help});

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(question,
              style: const TextStyle(
                  fontSize: 14.5,
                  height: 1.45,
                  fontWeight: FontWeight.w700,
                  color: AppColors.blueDeep)),
          if (help != null) ...[
            const SizedBox(height: 6),
            Text(help!,
                style: const TextStyle(
                    fontSize: 12.5, height: 1.5, color: AppColors.inkSoft)),
          ],
          const SizedBox(height: 14),
          Row(children: [
            Expanded(child: _opt('Yes', true)),
            const SizedBox(width: 10),
            Expanded(child: _opt('No', false)),
          ]),
        ],
      ),
    );
  }

  Widget _opt(String label, bool v) {
    final sel = value == v;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(11),
        onTap: () => onChanged(v),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: sel ? AppColors.blue : Colors.white,
            borderRadius: BorderRadius.circular(11),
            border:
                Border.all(color: sel ? AppColors.blue : AppColors.rule, width: 1.4),
          ),
          child: Text(label,
              style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: sel ? Colors.white : AppColors.inkSoft)),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
//  STEP 1 — Identify yourself
// ---------------------------------------------------------------------------

class _IdentifyStep extends StatelessWidget {
  final ApplicantType? selected;
  final ValueChanged<ApplicantType> onSelect;
  const _IdentifyStep({required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle(
          eyebrow: 'Section 1',
          title: 'Identify yourself',
          note: 'Everything after this changes based on your answer.',
        ),
        const SizedBox(height: 20),
        _RadioCard(
          selected: selected == ApplicantType.newStudent,
          title: 'Newly Admitted Student',
          subtitle: 'Admitted for AY 2026-27 onwards',
          icon: Icons.auto_stories_outlined,
          onTap: () => onSelect(ApplicantType.newStudent),
        ),
        _RadioCard(
          selected: selected == ApplicantType.alumni,
          title: 'Existing Alumni',
          subtitle: 'Already graduated from the university',
          icon: Icons.groups_2_outlined,
          onTap: () => onSelect(ApplicantType.alumni),
        ),
        const SizedBox(height: 8),
        SoftCard(
          background: AppColors.greenTint,
          border: AppColors.greenTint,
          padding: const EdgeInsets.all(14),
          child: Row(children: [
            const Icon(Icons.info_outline, size: 17, color: AppColors.greenDeep),
            const SizedBox(width: 10),
            const Expanded(
              child: Text(
                'You can go back and change this at any point before paying.',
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

// ---------------------------------------------------------------------------
//  STEP 2a — Newly admitted student
// ---------------------------------------------------------------------------

class _StudentStep extends StatelessWidget {
  final _Draft d;
  final VoidCallback refresh;
  const _StudentStep({required this.d, required this.refresh});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle(
          eyebrow: 'Section 2',
          title: 'Newly admitted students',
          note: 'Pick your category — the fee updates as you choose.',
        ),
        const SizedBox(height: 20),
        const _Label('Student category'),
        ...kStudentCategories.map((f) {
          final spec = kFeeMatrix[f]!;
          return _RadioCard(
            selected: d.studentCategory == f,
            title: spec.label,
            subtitle: spec.blurb,
            trailing: inr(spec.amount),
            icon: spec.icon,
            onTap: () {
              d.studentCategory = f;
              refresh();
            },
          );
        }),
        const SizedBox(height: 18),
        _AutofillBar(
          filled: !d.detailsEmpty,
          onFill: () {
            d.autofill();
            refresh();
          },
          onClear: () {
            d.clearDetails();
            refresh();
          },
        ),
        _Field(
            c: d.name,
            label: 'Full name',
            icon: Icons.person_outline,
            keyboard: TextInputType.name),
        _Field(
            c: d.course,
            label: 'Course',
            hint: 'e.g. B.Tech (CSE)',
            icon: Icons.menu_book_outlined),
        _Field(
            c: d.department,
            label: 'Department / College',
            icon: Icons.account_balance_outlined),
        _Field(
          c: d.mobile,
          label: 'Mobile number',
          icon: Icons.phone_outlined,
          keyboard: TextInputType.phone,
          maxLength: 10,
          formatters: [FilteringTextInputFormatter.digitsOnly],
        ),
        _Field(
            c: d.email,
            label: 'Email',
            icon: Icons.alternate_email,
            keyboard: TextInputType.emailAddress),
        if (d.studentCategory != null) _FeeCallout(item: d.studentCategory!),
      ],
    );
  }
}

class _Label extends StatelessWidget {
  final String t;
  const _Label(this.t);
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Text(t.toUpperCase(),
            style: const TextStyle(
                fontSize: 10.5,
                letterSpacing: 1.3,
                fontWeight: FontWeight.w800,
                color: AppColors.inkFaint)),
      );
}

/// Row above the personal-detail fields: a heading plus a quick-fill and a
/// clear control. Filling drops in plausible values; clearing wipes them so
/// the user can type their own.
class _AutofillBar extends StatelessWidget {
  final bool filled;
  final VoidCallback onFill;
  final VoidCallback onClear;
  const _AutofillBar(
      {required this.filled, required this.onFill, required this.onClear});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(children: [
        const Expanded(
          child: Text('YOUR DETAILS',
              style: TextStyle(
                  fontSize: 10.5,
                  letterSpacing: 1.3,
                  fontWeight: FontWeight.w800,
                  color: AppColors.inkFaint)),
        ),
        if (filled)
          _miniButton(
            icon: Icons.backspace_outlined,
            label: 'Clear',
            color: AppColors.inkSoft,
            onTap: onClear,
          )
        else
          _miniButton(
            icon: Icons.bolt_outlined,
            label: 'Quick fill',
            color: AppColors.blue,
            onTap: onFill,
          ),
      ]),
    );
  }

  Widget _miniButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
          decoration: BoxDecoration(
            color: color.withOpacity(0.08),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: color.withOpacity(0.25)),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 5),
            Text(label,
                style: TextStyle(
                    fontSize: 11.5, fontWeight: FontWeight.w700, color: color)),
          ]),
        ),
      ),
    );
  }
}

class _FeeCallout extends StatelessWidget {
  final FeeItem item;
  const _FeeCallout({required this.item});
  @override
  Widget build(BuildContext context) {
    return SoftCard(
      background: AppColors.blueTint,
      border: AppColors.blueLine,
      padding: const EdgeInsets.all(15),
      child: Row(children: [
        const Icon(Icons.receipt_long_outlined,
            size: 19, color: AppColors.blue),
        const SizedBox(width: 12),
        Expanded(
          child: Text('Applicable fee — ${labelOf(item)}',
              style: const TextStyle(
                  fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.blueDeep)),
        ),
        Text(inr(feeOf(item)),
            style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppColors.blue)),
      ]),
    );
  }
}

// ---------------------------------------------------------------------------
//  STEP 2b — Existing alumni
// ---------------------------------------------------------------------------

class _AlumniStep extends StatelessWidget {
  final _Draft d;
  final VoidCallback refresh;
  const _AlumniStep({required this.d, required this.refresh});

  void _toggle(FeeItem f) {
    if (d.services.contains(f)) {
      d.services.remove(f);
    } else {
      // Life membership and annual renewal are mutually exclusive.
      if (f == FeeItem.alumniLife) d.services.remove(FeeItem.alumniAnnual);
      if (f == FeeItem.alumniAnnual) d.services.remove(FeeItem.alumniLife);
      d.services.add(f);
    }
    refresh();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle(
          eyebrow: 'Section 3',
          title: 'Existing alumni',
          note: 'Choose one or more. Amounts add up at the payment step.',
        ),
        const SizedBox(height: 20),
        const _Label('What would you like to do?'),
        _CheckCard(
          selected: d.services.contains(FeeItem.alumniLife),
          title: 'Become a Life Member',
          subtitle: 'One-time payment, membership never expires',
          trailing: inr(feeOf(FeeItem.alumniLife)),
          icon: Icons.workspace_premium_outlined,
          onTap: () => _toggle(FeeItem.alumniLife),
        ),
        _CheckCard(
          selected: d.services.contains(FeeItem.alumniAnnual),
          title: 'Renew Annual Membership',
          subtitle: 'Covers the current academic year',
          trailing: inr(feeOf(FeeItem.alumniAnnual)),
          icon: Icons.autorenew,
          onTap: () => _toggle(FeeItem.alumniAnnual),
        ),
        _CheckCard(
          selected: d.services.contains(FeeItem.goldenJubilee),
          title: 'Golden Jubilee Digital Certificate',
          subtitle: 'Commemorative certificate for fifty years',
          trailing: inr(feeOf(FeeItem.goldenJubilee)),
          icon: Icons.military_tech_outlined,
          accent: AppColors.gold,
          onTap: () => _toggle(FeeItem.goldenJubilee),
        ),
        _CheckCard(
          selected: d.meetRegistered,
          title: 'Register for the Alumni Meet',
          subtitle: '02 September 2026 · $kMeetVenue',
          trailing: 'Free',
          icon: Icons.event_seat_outlined,
          accent: AppColors.greenDeep,
          onTap: () {
            d.meetRegistered = !d.meetRegistered;
            if (d.meetRegistered) d.attendingMeet = true;
            refresh();
          },
        ),
        const SizedBox(height: 18),
        _AutofillBar(
          filled: !d.detailsEmpty,
          onFill: () {
            d.autofill();
            refresh();
          },
          onClear: () {
            d.clearDetails();
            refresh();
          },
        ),
        _Field(
            c: d.name,
            label: 'Full name',
            icon: Icons.person_outline,
            keyboard: TextInputType.name),
        Row(children: [
          Expanded(
            child: _Field(
              c: d.yearOfPassing,
              label: 'Year of passing',
              hint: '1998',
              icon: Icons.event_outlined,
              keyboard: TextInputType.number,
              maxLength: 4,
              formatters: [FilteringTextInputFormatter.digitsOnly],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _Field(
                c: d.degree,
                label: 'Degree',
                hint: 'B.Tech',
                icon: Icons.school_outlined),
          ),
        ]),
        _Field(
            c: d.department,
            label: 'Department',
            icon: Icons.account_balance_outlined),
        _Field(
            c: d.hallTicket,
            label: 'Hall ticket number',
            icon: Icons.confirmation_number_outlined,
            optional: true),
        _Field(
          c: d.mobile,
          label: 'Mobile number',
          icon: Icons.phone_outlined,
          keyboard: TextInputType.phone,
          maxLength: 10,
          formatters: [FilteringTextInputFormatter.digitsOnly],
        ),
        _Field(
            c: d.email,
            label: 'Email',
            icon: Icons.alternate_email,
            keyboard: TextInputType.emailAddress),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
//  STEP 3 — Alumni Meet
// ---------------------------------------------------------------------------

class _MeetStep extends StatelessWidget {
  final _Draft d;
  final VoidCallback refresh;
  const _MeetStep({required this.d, required this.refresh});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle(
          eyebrow: 'Section 4',
          title: 'Grand Alumni Meet',
          note: 'Attendance is free. Your answer helps us plan seating and meals.',
        ),
        const SizedBox(height: 18),
        SoftCard(
          background: AppColors.blueTint,
          border: AppColors.blueLine,
          padding: const EdgeInsets.all(15),
          child: Row(children: [
            const Icon(Icons.place_outlined, size: 19, color: AppColors.blue),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(fmtDate(kMeetDate),
                      style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: AppColors.blueDeep)),
                  const SizedBox(height: 3),
                  const Text(kMeetVenue,
                      style: TextStyle(
                          fontSize: 12.5, color: AppColors.inkSoft)),
                ],
              ),
            ),
          ]),
        ),
        const SizedBox(height: 14),
        _YesNo(
          question: 'Will you attend the Grand Alumni Meet on 02 September 2026?',
          value: d.attendingMeet,
          onChanged: (v) {
            d.attendingMeet = v;
            refresh();
          },
        ),
        const SizedBox(height: 12),
        _YesNo(
          question: 'Interested in the Distinguished Alumni Awards?',
          help:
              'Nominations recognise alumni for outstanding professional or public service.',
          value: d.awardsInterest,
          onChanged: (v) {
            d.awardsInterest = v;
            refresh();
          },
        ),
        if (d.awardsInterest == true) ...[
          const SizedBox(height: 12),
          SoftCard(
            background: AppColors.goldTint,
            border: AppColors.gold.withOpacity(0.35),
            padding: const EdgeInsets.all(15),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Icon(Icons.open_in_new,
                  size: 18, color: AppColors.gold),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Please visit the University website for the nomination form. Submit it separately to the awards committee.',
                  style: TextStyle(
                      fontSize: 13,
                      height: 1.55,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF7A5C0F)),
                ),
              ),
            ]),
          ),
        ],
      ],
    );
  }
}

// ---------------------------------------------------------------------------
//  STEP 4 — Payment & declaration
// ---------------------------------------------------------------------------

class _PaymentStep extends StatelessWidget {
  final _Draft d;
  final VoidCallback refresh;
  const _PaymentStep({required this.d, required this.refresh});

  String get _upi =>
      'upi://pay?pa=$kUpiId&pn=${Uri.encodeComponent(kPayeeName)}'
      '&am=${d.amount}&cu=INR&tn=${Uri.encodeComponent('Alumni registration')}';

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle(
          eyebrow: 'Section 5',
          title: 'Payment & declaration',
          note: 'Check the summary, pay by UPI, then submit.',
        ),
        const SizedBox(height: 20),

        // ------- amount payable -------
        SoftCard(
          padding: EdgeInsets.zero,
          child: Column(children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
              color: const Color(0xFFF7FAFD),
              child: const Text('AMOUNT PAYABLE',
                  style: TextStyle(
                      fontSize: 10.5,
                      letterSpacing: 1.3,
                      fontWeight: FontWeight.w800,
                      color: AppColors.inkFaint)),
            ),
            if (d.lines.isEmpty)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text('No paid items selected.',
                    style: TextStyle(fontSize: 13, color: AppColors.inkSoft)),
              ),
            ...d.lines.map((f) => Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                  decoration: const BoxDecoration(
                      border: Border(top: BorderSide(color: AppColors.rule))),
                  child: Row(children: [
                    Icon(kFeeMatrix[f]!.icon,
                        size: 17,
                        color: f == FeeItem.goldenJubilee
                            ? AppColors.gold
                            : AppColors.blue),
                    const SizedBox(width: 11),
                    Expanded(
                      child: Text(labelOf(f),
                          style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.ink)),
                    ),
                    Text(inr(feeOf(f)),
                        style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.ink)),
                  ]),
                )),
            if (d.meetRegistered || d.attendingMeet == true)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                decoration: const BoxDecoration(
                    border: Border(top: BorderSide(color: AppColors.rule))),
                child: Row(children: [
                  const Icon(Icons.event_seat_outlined,
                      size: 17, color: AppColors.greenDeep),
                  const SizedBox(width: 11),
                  const Expanded(
                    child: Text('Alumni Meet · 02 Sep 2026',
                        style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.ink)),
                  ),
                  const Text('₹0',
                      style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.greenDeep)),
                ]),
              ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
              decoration: const BoxDecoration(
                color: AppColors.blueTint,
                borderRadius:
                    BorderRadius.vertical(bottom: Radius.circular(15)),
              ),
              child: Row(children: [
                const Expanded(
                  child: Text('Total',
                      style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: AppColors.blueDeep)),
                ),
                Text(inr(d.amount),
                    style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: AppColors.blueDeep)),
              ]),
            ),
          ]),
        ),

        const SizedBox(height: 22),

        // ------- QR -------
        if (d.amount > 0) ...[
          const _Label('Scan to pay'),
          SoftCard(
            child: Column(children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.blueLine),
                ),
                child: QrImageView(
                  data: _upi,
                  version: QrVersions.auto,
                  size: 188,
                  backgroundColor: Colors.white,
                  eyeStyle: const QrEyeStyle(
                      eyeShape: QrEyeShape.square, color: AppColors.blueDeep),
                  dataModuleStyle: const QrDataModuleStyle(
                      dataModuleShape: QrDataModuleShape.square,
                      color: AppColors.ink),
                ),
              ),
              const SizedBox(height: 14),
              Text('$kPayeeName · $kUpiId',
                  style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.blueDeep)),
              const SizedBox(height: 4),
              Text('Any UPI app · ${inr(d.amount)}',
                  style: const TextStyle(
                      fontSize: 11.5, color: AppColors.inkFaint)),
              const SizedBox(height: 14),
              Row(children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Clipboard.setData(const ClipboardData(text: kUpiId));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('UPI ID copied')),
                      );
                    },
                    icon: const Icon(Icons.copy, size: 16),
                    label: const Text('Copy UPI ID'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.blue,
                      side: const BorderSide(color: AppColors.blueLine),
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(11)),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text('QR saved to your gallery')),
                      );
                    },
                    icon: const Icon(Icons.download_outlined, size: 16),
                    label: const Text('Save QR'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.blue,
                      side: const BorderSide(color: AppColors.blueLine),
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(11)),
                    ),
                  ),
                ),
              ]),
            ]),
          ),
          const SizedBox(height: 12),
          SoftCard(
            background: AppColors.greenTint,
            border: AppColors.greenTint,
            padding: const EdgeInsets.all(14),
            child: Row(children: [
              const Icon(Icons.photo_camera_outlined,
                  size: 17, color: AppColors.greenDeep),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Keep a screenshot of the payment confirmation. The association verifies it against the bank statement.',
                  style: TextStyle(
                      fontSize: 12.5, height: 1.5, color: AppColors.greenDeep),
                ),
              ),
            ]),
          ),
          const SizedBox(height: 22),
        ],

        // ------- summary -------
        const _Label('You are registering as'),
        SoftCard(
          child: Column(children: [
            KeyValue('Applicant', d.type!.label, strong: true),
            KeyValue('Name', d.name.text.trim()),
            if (d.type == ApplicantType.newStudent) ...[
              KeyValue('Category', labelOf(d.studentCategory!)),
              KeyValue('Course', d.course.text.trim()),
            ] else ...[
              KeyValue('Degree',
                  '${d.degree.text.trim()} · ${d.yearOfPassing.text.trim()}'),
              if (d.hallTicket.text.trim().isNotEmpty)
                KeyValue('Hall ticket', d.hallTicket.text.trim()),
            ],
            KeyValue('Department', d.department.text.trim()),
            KeyValue('Mobile', d.mobile.text.trim()),
            KeyValue('Email', d.email.text.trim()),
            if (d.attendingMeet != null)
              KeyValue('Attending Meet', d.attendingMeet! ? 'Yes' : 'No'),
            if (d.awardsInterest != null)
              KeyValue('Awards interest', d.awardsInterest! ? 'Yes' : 'No'),
          ]),
        ),

        const SizedBox(height: 22),

        // ------- declaration -------
        SoftCard(
          onTap: () {
            d.declared = !d.declared;
            refresh();
          },
          background: d.declared ? AppColors.greenTint : Colors.white,
          border: d.declared ? AppColors.green : AppColors.rule,
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6),
                color: d.declared ? AppColors.greenDeep : Colors.white,
                border: Border.all(
                    color:
                        d.declared ? AppColors.greenDeep : AppColors.inkFaint,
                    width: 1.6),
              ),
              child: d.declared
                  ? const Icon(Icons.check, size: 15, color: Colors.white)
                  : null,
            ),
            const SizedBox(width: 13),
            const Expanded(
              child: Text(
                'I certify that the information furnished above is true and correct.',
                style: TextStyle(
                    fontSize: 13.5, height: 1.55, fontWeight: FontWeight.w600),
              ),
            ),
          ]),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
//  Receipt
// ---------------------------------------------------------------------------

/// A gold call-to-action that opens the Golden Jubilee certificate. Shown
/// wherever a member has purchased the certificate (receipt, profile card).
class CertificateCta extends StatelessWidget {
  final Registration reg;
  const CertificateCta({required this.reg});

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      background: AppColors.goldTint,
      border: AppColors.gold.withOpacity(0.4),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
                border: Border.all(color: AppColors.gold, width: 1.6),
              ),
              alignment: Alignment.center,
              child: const Text('50',
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColors.gold)),
            ),
            const SizedBox(width: 13),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Golden Jubilee certificate',
                      style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF7A5C0F))),
                  SizedBox(height: 3),
                  Text('Your commemorative certificate is ready to download.',
                      style: TextStyle(
                          fontSize: 12, height: 1.4, color: Color(0xFF8A6E20))),
                ],
              ),
            ),
          ]),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => CertificatePage(reg: reg))),
              icon: const Icon(Icons.workspace_premium_outlined, size: 18),
              label: const Text('View & download certificate'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.gold,
                foregroundColor: const Color(0xFF3B2E08),
                padding: const EdgeInsets.symmetric(vertical: 13),
                textStyle: const TextStyle(fontWeight: FontWeight.w800),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ReceiptPage extends StatelessWidget {
  final Registration reg;
  const ReceiptPage({super.key, required this.reg});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 30, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Column(children: [
                      Container(
                        width: 68,
                        height: 68,
                        decoration: const BoxDecoration(
                            color: AppColors.greenTint, shape: BoxShape.circle),
                        child: const Icon(Icons.check_rounded,
                            size: 36, color: AppColors.greenDeep),
                      ),
                      const SizedBox(height: 18),
                      const Text('Registration recorded',
                          style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: AppColors.blueDeep)),
                      const SizedBox(height: 8),
                      Text(
                        'Save this receipt. Your membership card will be emailed to ${reg.email} after verification.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: 13, height: 1.6, color: AppColors.inkSoft),
                      ),
                    ]),
                  ),
                  const SizedBox(height: 26),
                  SoftCard(
                    padding: EdgeInsets.zero,
                    child: Column(children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(18),
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            colors: [AppColors.blueDeep, AppColors.blue],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius:
                              BorderRadius.vertical(top: Radius.circular(15)),
                        ),
                        child: Row(children: [
                          const Crest(size: 42, onDark: true),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Registration number',
                                    style: TextStyle(
                                        fontSize: 11, color: Colors.white70)),
                                const SizedBox(height: 3),
                                Text(reg.id,
                                    style: const TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 1,
                                        color: Colors.white)),
                              ],
                            ),
                          ),
                          Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                const Text('Paid',
                                    style: TextStyle(
                                        fontSize: 11, color: Colors.white70)),
                                const SizedBox(height: 3),
                                Text(inr(reg.amount),
                                    style: const TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.w800,
                                        color: Colors.white)),
                              ]),
                        ]),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(children: [
                          KeyValue('Name', reg.name, strong: true),
                          KeyValue('Applicant', reg.type.label),
                          if (reg.type == ApplicantType.newStudent) ...[
                            KeyValue('Category', labelOf(reg.studentCategory!)),
                            KeyValue('Course', reg.course ?? '—'),
                          ] else ...[
                            KeyValue('Services',
                                reg.services.map(labelOf).join(', ').isEmpty
                                    ? 'Meet registration only'
                                    : reg.services.map(labelOf).join(', ')),
                            KeyValue('Degree',
                                '${reg.degree} · ${reg.yearOfPassing}'),
                          ],
                          KeyValue('Department', reg.department ?? '—'),
                          KeyValue('Mobile', reg.mobile),
                          KeyValue('Email', reg.email),
                          KeyValue('Attending Meet',
                              reg.attendingMeet ? 'Yes · 02 Sep 2026' : 'No'),
                          KeyValue('Recorded on', fmtDateTime(reg.createdAt)),
                        ]),
                      ),
                    ]),
                  ),
                  if (reg.services.contains(FeeItem.goldenJubilee)) ...[
                    const SizedBox(height: 14),
                    CertificateCta(reg: reg),
                  ],
                  if (reg.awardsInterest) ...[
                    const SizedBox(height: 14),
                    SoftCard(
                      background: AppColors.goldTint,
                      border: AppColors.gold.withOpacity(0.35),
                      padding: const EdgeInsets.all(15),
                      child: Row(children: [
                        const Icon(Icons.military_tech_outlined,
                            size: 18, color: AppColors.gold),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Text(
                            'Next step: download the Distinguished Alumni Award nomination form from the University website.',
                            style: TextStyle(
                                fontSize: 12.5,
                                height: 1.55,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF7A5C0F)),
                          ),
                        ),
                      ]),
                    ),
                  ],
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            child: Row(children: [
              Expanded(
                child: GhostButton(
                  label: 'Share',
                  icon: Icons.ios_share,
                  onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Receipt saved as PDF')),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: PrimaryButton(
                  label: 'Back to home',
                  icon: Icons.home_outlined,
                  onPressed: () =>
                      Navigator.of(context).popUntil((r) => r.isFirst),
                ),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}
