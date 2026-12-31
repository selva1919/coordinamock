import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

class CoordinaLogo extends StatelessWidget {
  const CoordinaLogo({
    super.key,
    this.size = 96,
    this.primaryColor = const Color(0xFF0D6E6E),
    this.accentColor = const Color(0xFFF4A259),
    this.centerColor = Colors.white,
  });

  final double size;
  final Color primaryColor;
  final Color accentColor;
  final Color centerColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _CoordinaLogoPainter(
          primaryColor: primaryColor,
          accentColor: accentColor,
          centerColor: centerColor,
        ),
      ),
    );
  }
}

class _CoordinaLogoPainter extends CustomPainter {
  _CoordinaLogoPainter({
    required this.primaryColor,
    required this.accentColor,
    required this.centerColor,
  });

  final Color primaryColor;
  final Color accentColor;
  final Color centerColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.shortestSide / 2;

    // Outer soft badge ring
    final ringPaint = Paint()
      ..color = centerColor.withValues(alpha: 0.16)
      ..style = PaintingStyle.stroke
      ..strokeWidth = radius * 0.08;
    canvas.drawCircle(center, radius * 0.9, ringPaint);

    // 4 interlocking festival petals representing neighbourhood people joining
    for (var i = 0; i < 4; i++) {
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(i * (math.pi / 2) + (math.pi / 4));

      final petalRect = Rect.fromCenter(
        center: Offset(0, -radius * 0.42),
        width: radius * 0.48,
        height: radius * 0.72,
      );
      final petalPaint = Paint()
        ..color = i.isEven
            ? accentColor.withValues(alpha: 0.95)
            : centerColor.withValues(alpha: 0.92)
        ..style = PaintingStyle.fill;
      canvas.drawRRect(
        RRect.fromRectAndRadius(petalRect, Radius.circular(radius * 0.24)),
        petalPaint,
      );
      canvas.restore();
    }

    // Center diamond spark uniting the petals
    final corePaint = Paint()
      ..color = primaryColor
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius * 0.26, corePaint);

    final sparkPaint = Paint()
      ..color = accentColor
      ..style = PaintingStyle.fill;
    final sparkPath = Path()
      ..moveTo(center.dx, center.dy - radius * 0.14)
      ..lineTo(center.dx + radius * 0.14, center.dy)
      ..lineTo(center.dx, center.dy + radius * 0.14)
      ..lineTo(center.dx - radius * 0.14, center.dy)
      ..close();
    canvas.drawPath(sparkPath, sparkPaint);
  }

  @override
  bool shouldRepaint(covariant _CoordinaLogoPainter oldDelegate) {
    return oldDelegate.primaryColor != primaryColor ||
        oldDelegate.accentColor != accentColor ||
        oldDelegate.centerColor != centerColor;
  }
}
