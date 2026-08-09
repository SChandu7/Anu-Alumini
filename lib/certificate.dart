// =============================================================================
//  ANU ALUMNI ASSOCIATION  -  certificate.dart
//  The Golden Jubilee commemorative certificate. Rendered as a real,
//  fixed-aspect artwork populated with the member's details, and saved to
//  the gallery as a high-resolution PNG by capturing the RepaintBoundary.
// =============================================================================

import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import 'main.dart';

// -----------------------------------------------------------------------------
//  Public entry — full-screen certificate preview with a Save button
// -----------------------------------------------------------------------------

class CertificatePage extends StatefulWidget {
  final Registration reg;
  const CertificatePage({super.key, required this.reg});

  @override
  State<CertificatePage> createState() => _CertificatePageState();
}

class _CertificatePageState extends State<CertificatePage> {
  final GlobalKey _boundary = GlobalKey();
  bool _saving = false;
  Uint8List? _captured;

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      final boundary = _boundary.currentContext!.findRenderObject()
          as RenderRepaintBoundary;
      // Render at 3x for a crisp, print-usable image.
      final image = await boundary.toImage(pixelRatio: 3.0);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      if (bytes == null) throw 'encode failed';
      if (!mounted) return;
      setState(() => _captured = bytes.buffer.asUint8List());
      await showDialog(
        context: context,
        barrierColor: Colors.black87,
        builder: (_) => _CapturedPreview(bytes: _captured!),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Could not render the certificate'),
      ));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0E1B2A),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.white,
        title: const Text('Golden Jubilee Certificate',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Center(
                // The capture target. A4-ish portrait ratio.
                child: RepaintBoundary(
                  key: _boundary,
                  child: JubileeCertificate(reg: widget.reg),
                ),
              ),
            ),
          ),
          Container(
            padding: EdgeInsets.fromLTRB(
                20, 14, 20, 14 + MediaQuery.of(context).padding.bottom),
            decoration: const BoxDecoration(color: Color(0xFF12212F)),
            child: Row(children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.arrow_back, size: 18),
                  label: const Text('Back'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: BorderSide(color: Colors.white.withOpacity(0.4)),
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: ElevatedButton.icon(
                  onPressed: _saving ? null : _save,
                  icon: _saving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white))
                      : const Icon(Icons.download, size: 18),
                  label: Text(_saving ? 'Rendering…' : 'View full image'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.gold,
                    foregroundColor: const Color(0xFF3B2E08),
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    textStyle: const TextStyle(fontWeight: FontWeight.w800),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ),
            ]),
          ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
//  The certificate artwork itself (fixed logical size; scales via pixelRatio)
// -----------------------------------------------------------------------------

class JubileeCertificate extends StatelessWidget {
  final Registration reg;
  const JubileeCertificate({super.key, required this.reg});

  static const _cream = Color(0xFFFCF8EE);
  static const _ink = Color(0xFF2C2410);
  static const _goldDeep = Color(0xFF9A7B1E);
  static const _navy = Color(0xFF102A4C);

  String get _serial {
    final y = reg.yearOfPassing ?? DateTime.now().year;
    return 'GJ-$y-${reg.id.replaceAll(RegExp(r'[^0-9]'), '').padLeft(4, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 0.707, // A4 portrait
      child: Container(
        constraints: const BoxConstraints(maxWidth: 420),
        decoration: BoxDecoration(
          color: _cream,
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.4),
                blurRadius: 30,
                offset: const Offset(0, 12)),
          ],
        ),
        child: CustomPaint(
          painter: _BorderPainter(),
          child: Padding(
            padding: const EdgeInsets.all(26),
            child: Column(
              children: [
                const SizedBox(height: 6),
                // ---- crest ----
                Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _navy,
                    border: Border.all(color: _goldDeep, width: 2),
                  ),
                  alignment: Alignment.center,
                  child: const Text('ANU',
                      style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 17,
                          letterSpacing: 1)),
                ),
                const SizedBox(height: 12),
                Text(kUniversityName.toUpperCase(),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                        color: _navy,
                        height: 1.3)),
                const SizedBox(height: 2),
                Text(kUniversityCity,
                    style: TextStyle(
                        fontSize: 8.5,
                        letterSpacing: 1.5,
                        color: _ink.withOpacity(0.6))),
                const SizedBox(height: 16),

                // ---- gold divider with seal ----
                _goldRule(),
                const SizedBox(height: 16),

                Text('GOLDEN JUBILEE COMMEMORATION',
                    style: TextStyle(
                        fontSize: 11,
                        letterSpacing: 2.5,
                        fontWeight: FontWeight.w700,
                        color: _goldDeep)),
                const SizedBox(height: 4),
                const Text('Certificate of Distinguished Alumnus',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        fontStyle: FontStyle.italic,
                        color: _ink)),
                const SizedBox(height: 20),

                Text('This is to certify that',
                    style: TextStyle(
                        fontSize: 10.5, color: _ink.withOpacity(0.7))),
                const SizedBox(height: 10),

                // ---- name ----
                Text(reg.name,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: _navy,
                        height: 1.15)),
                const SizedBox(height: 6),
                Container(width: 150, height: 1.4, color: _goldDeep),
                const SizedBox(height: 16),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Text(
                    _citation(),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 10.5, height: 1.7, color: _ink.withOpacity(0.85)),
                  ),
                ),
                const Spacer(),

                _goldRule(),
                const SizedBox(height: 14),

                // ---- signatures & serial ----
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    _sigBlock('Registrar'),
                    Expanded(
                      child: Column(children: [
                        Text('Serial',
                            style: TextStyle(
                                fontSize: 7.5,
                                letterSpacing: 1,
                                color: _ink.withOpacity(0.55))),
                        const SizedBox(height: 2),
                        Text(_serial,
                            style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: _ink)),
                        const SizedBox(height: 4),
                        Text('Issued ${fmtDate(reg.createdAt)}',
                            style: TextStyle(
                                fontSize: 7.5, color: _ink.withOpacity(0.55))),
                      ]),
                    ),
                    _sigBlock('Vice-Chancellor'),
                  ],
                ),
                const SizedBox(height: 4),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _citation() {
    final degree = reg.degree ?? 'graduation';
    final dept = reg.department ?? 'the University';
    final year = reg.yearOfPassing;
    final yearText = year != null ? ' in the year $year' : '';
    return 'having completed fifty years since $degree from the Department of '
        '$dept$yearText, is hereby honoured in commemoration of the Golden '
        'Jubilee, in recognition of enduring association with and service to '
        'the University and its alumni community.';
  }

  Widget _goldRule() {
    return Row(children: [
      Expanded(
        child: Container(
          height: 1.2,
          decoration: BoxDecoration(
            gradient: LinearGradient(
                colors: [_goldDeep.withOpacity(0), _goldDeep]),
          ),
        ),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: _goldDeep,
            shape: BoxShape.circle,
            border: Border.all(color: _goldDeep.withOpacity(0.4), width: 3),
          ),
        ),
      ),
      Expanded(
        child: Container(
          height: 1.2,
          decoration: BoxDecoration(
              gradient: LinearGradient(
                  colors: [_goldDeep, _goldDeep.withOpacity(0)])),
        ),
      ),
    ]);
  }

  Widget _sigBlock(String role) {
    return SizedBox(
      width: 92,
      child: Column(children: [
        Container(width: 78, height: 1, color: _ink.withOpacity(0.5)),
        const SizedBox(height: 4),
        Text(role,
            style: TextStyle(
                fontSize: 8.5,
                fontWeight: FontWeight.w700,
                color: _ink.withOpacity(0.75))),
      ]),
    );
  }
}

/// Double gold rule framing the certificate.
class _BorderPainter extends CustomPainter {
  static const _gold = Color(0xFF9A7B1E);
  static const _goldLight = Color(0xFFC9A94A);

  @override
  void paint(Canvas canvas, Size size) {
    final outer = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..color = _gold;
    final inner = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = _goldLight;

    canvas.drawRect(
        Rect.fromLTWH(9, 9, size.width - 18, size.height - 18), outer);
    canvas.drawRect(
        Rect.fromLTWH(15, 15, size.width - 30, size.height - 30), inner);

    // Corner flourishes.
    final corner = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..color = _gold;
    const c = 22.0;
    for (final o in [
      const Offset(15, 15),
      Offset(size.width - 15, 15),
      Offset(15, size.height - 15),
      Offset(size.width - 15, size.height - 15),
    ]) {
      final sx = o.dx < size.width / 2 ? 1 : -1;
      final sy = o.dy < size.height / 2 ? 1 : -1;
      canvas.drawLine(o, Offset(o.dx + sx * c, o.dy), corner);
      canvas.drawLine(o, Offset(o.dx, o.dy + sy * c), corner);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// -----------------------------------------------------------------------------
//  Full-resolution preview of the captured certificate.
//  Shown after "View full image". The user can zoom and take a screenshot to
//  keep it — no gallery plugin or storage permission required.
// -----------------------------------------------------------------------------

class _CapturedPreview extends StatelessWidget {
  final Uint8List bytes;
  const _CapturedPreview({required this.bytes});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: InteractiveViewer(
              maxScale: 4,
              child: Image.memory(bytes, fit: BoxFit.contain),
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              'Take a screenshot to keep your certificate',
              style: TextStyle(color: Colors.white, fontSize: 12.5),
            ),
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}