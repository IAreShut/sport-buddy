import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/sport_buddy_theme.dart';

/// Bespoke minimalist single-stroke vector icon for Sport Buddy sports.
/// Renders identically on Android, iOS, and Web without OS emoji drift.
class SportIcon extends StatelessWidget {
  const SportIcon({
    super.key,
    required this.slug,
    this.size = 24,
    this.color,
    this.strokeWidth = 2.0,
  });

  final String? slug;
  final double size;
  final Color? color;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    final resolvedColor = color ?? SportBuddyColors.inkOf(context);
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _SportIconPainter(
          slug: (slug ?? '').trim().toLowerCase(),
          color: resolvedColor,
          strokeWidth: strokeWidth,
        ),
      ),
    );
  }
}

class _SportIconPainter extends CustomPainter {
  const _SportIconPainter({
    required this.slug,
    required this.color,
    required this.strokeWidth,
  });

  final String slug;
  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = (strokeWidth * (s / 24)).clamp(1.4, 3.2)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final fill = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    switch (slug) {
      case 'pickleball':
        _drawPickleball(canvas, s, paint, fill);
      case 'padel':
        _drawPadel(canvas, s, paint, fill);
      case 'tennis':
        _drawTennis(canvas, s, paint);
      case 'badminton':
        _drawBadminton(canvas, s, paint);
      case 'futsal':
      case 'football':
        _drawFutsal(canvas, s, paint);
      case 'running':
        _drawRunning(canvas, s, paint);
      default:
        _drawGenericMedal(canvas, s, paint, fill);
    }
  }

  void _drawPickleball(Canvas canvas, double s, Paint p, Paint fill) {
    // Rounded rectangular paddle head
    final head = RRect.fromRectAndRadius(
      Rect.fromLTWH(s * 0.24, s * 0.12, s * 0.52, s * 0.52),
      Radius.circular(s * 0.18),
    );
    canvas.drawRRect(head, p);
    // Perforation dots
    final dotR = s * 0.036;
    canvas.drawCircle(Offset(s * 0.42, s * 0.30), dotR, fill);
    canvas.drawCircle(Offset(s * 0.58, s * 0.30), dotR, fill);
    canvas.drawCircle(Offset(s * 0.50, s * 0.44), dotR, fill);
    // Handle
    final handle = RRect.fromRectAndRadius(
      Rect.fromLTWH(s * 0.43, s * 0.64, s * 0.14, s * 0.24),
      Radius.circular(s * 0.05),
    );
    canvas.drawRRect(handle, p);
  }

  void _drawPadel(Canvas canvas, double s, Paint p, Paint fill) {
    // Teardrop padel racket head
    final path = Path()
      ..moveTo(s * 0.50, s * 0.10)
      ..cubicTo(s * 0.80, s * 0.10, s * 0.82, s * 0.46, s * 0.58, s * 0.62)
      ..lineTo(s * 0.42, s * 0.62)
      ..cubicTo(s * 0.18, s * 0.46, s * 0.20, s * 0.10, s * 0.50, s * 0.10)
      ..close();
    canvas.drawPath(path, p);
    // Hole cluster
    final r = s * 0.03;
    for (final dx in [0.40, 0.50, 0.60]) {
      canvas.drawCircle(Offset(s * dx, s * 0.31), r, fill);
    }
    canvas.drawCircle(Offset(s * 0.45, s * 0.42), r, fill);
    canvas.drawCircle(Offset(s * 0.55, s * 0.42), r, fill);
    // Handle & wrist cord
    canvas.drawLine(Offset(s * 0.45, s * 0.62), Offset(s * 0.45, s * 0.86), p);
    canvas.drawLine(Offset(s * 0.55, s * 0.62), Offset(s * 0.55, s * 0.86), p);
    canvas.drawLine(Offset(s * 0.45, s * 0.86), Offset(s * 0.55, s * 0.86), p);
    canvas.drawArc(
      Rect.fromCircle(center: Offset(s * 0.60, s * 0.87), radius: s * 0.07),
      -math.pi / 2,
      math.pi,
      false,
      p,
    );
  }

  void _drawTennis(Canvas canvas, double s, Paint p) {
    final center = Offset(s * 0.5, s * 0.5);
    final radius = s * 0.36;
    canvas.drawCircle(center, radius, p);
    // Curved seam arcs
    canvas.drawArc(
      Rect.fromCircle(center: Offset(s * 0.14, s * 0.5), radius: s * 0.30),
      -math.pi * 0.38,
      math.pi * 0.76,
      false,
      p,
    );
    canvas.drawArc(
      Rect.fromCircle(center: Offset(s * 0.86, s * 0.5), radius: s * 0.30),
      math.pi * 0.62,
      math.pi * 0.76,
      false,
      p,
    );
  }

  void _drawBadminton(Canvas canvas, double s, Paint p) {
    // Tilted shuttlecock (top-right skirt, bottom-left cork)
    canvas.save();
    canvas.translate(s * 0.5, s * 0.5);
    canvas.rotate(math.pi / 4);
    // Cork dome at bottom
    canvas.drawArc(
      Rect.fromCenter(center: Offset(0, s * 0.24), width: s * 0.22, height: s * 0.22),
      0,
      math.pi,
      false,
      p,
    );
    canvas.drawLine(Offset(-s * 0.11, s * 0.24), Offset(s * 0.11, s * 0.24), p);
    // Feather skirt
    canvas.drawLine(Offset(-s * 0.10, s * 0.22), Offset(-s * 0.27, -s * 0.24), p);
    canvas.drawLine(Offset(s * 0.10, s * 0.22), Offset(s * 0.27, -s * 0.24), p);
    canvas.drawLine(Offset(0, s * 0.22), Offset(0, -s * 0.28), p);
    canvas.drawLine(Offset(-s * 0.27, -s * 0.24), Offset(s * 0.27, -s * 0.24), p);
    canvas.drawLine(Offset(-s * 0.17, 0.02 * s), Offset(s * 0.17, 0.02 * s), p);
    canvas.restore();
  }

  void _drawFutsal(Canvas canvas, double s, Paint p) {
    final c = Offset(s * 0.5, s * 0.5);
    final r = s * 0.36;
    canvas.drawCircle(c, r, p);
    // Center pentagon
    final pent = Path();
    final pr = s * 0.14;
    for (int i = 0; i < 5; i++) {
      final a = -math.pi / 2 + i * (2 * math.pi / 5);
      final pt = Offset(c.dx + pr * math.cos(a), c.dy + pr * math.sin(a));
      if (i == 0) {
        pent.moveTo(pt.dx, pt.dy);
      } else {
        pent.lineTo(pt.dx, pt.dy);
      }
      final outer = Offset(c.dx + r * math.cos(a), c.dy + r * math.sin(a));
      canvas.drawLine(pt, outer, p);
    }
    pent.close();
    canvas.drawPath(pent, p);
  }

  void _drawRunning(Canvas canvas, double s, Paint p) {
    // Minimal running track / motion shoe contour
    final shoe = Path()
      ..moveTo(s * 0.16, s * 0.64)
      ..lineTo(s * 0.84, s * 0.64)
      ..quadraticBezierTo(s * 0.90, s * 0.58, s * 0.78, s * 0.48)
      ..lineTo(s * 0.56, s * 0.36)
      ..quadraticBezierTo(s * 0.46, s * 0.46, s * 0.36, s * 0.32)
      ..lineTo(s * 0.20, s * 0.40)
      ..quadraticBezierTo(s * 0.12, s * 0.52, s * 0.16, s * 0.64)
      ..close();
    canvas.drawPath(shoe, p);
    // Speed lines underneath
    canvas.drawLine(Offset(s * 0.18, s * 0.78), Offset(s * 0.52, s * 0.78), p);
    canvas.drawLine(Offset(s * 0.36, s * 0.88), Offset(s * 0.74, s * 0.88), p);
  }

  void _drawGenericMedal(Canvas canvas, double s, Paint p, Paint fill) {
    canvas.drawLine(Offset(s * 0.32, s * 0.14), Offset(s * 0.46, s * 0.38), p);
    canvas.drawLine(Offset(s * 0.68, s * 0.14), Offset(s * 0.54, s * 0.38), p);
    canvas.drawCircle(Offset(s * 0.5, s * 0.60), s * 0.24, p);
    canvas.drawCircle(Offset(s * 0.5, s * 0.60), s * 0.06, fill);
  }

  @override
  bool shouldRepaint(covariant _SportIconPainter oldDelegate) =>
      oldDelegate.slug != slug ||
      oldDelegate.color != color ||
      oldDelegate.strokeWidth != strokeWidth;
}
