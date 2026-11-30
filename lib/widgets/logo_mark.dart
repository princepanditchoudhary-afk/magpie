import 'dart:math' as math;
import 'package:flutter/material.dart';

class LogoMark extends StatelessWidget {
  final double size;
  final Color color;

  const LogoMark({
    super.key,
    this.size = 108,
    this.color = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _LogoMarkPainter(color: color),
      ),
    );
  }
}

class _LogoMarkPainter extends CustomPainter {
  final Color color;

  const _LogoMarkPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final s = math.min(size.width, size.height);
    final center = Offset(size.width / 2, size.height / 2);
    final radius = s * (150.0 / 512.0);
    final strokeWidth = s * (14.0 / 512.0);
    final dotRadius = s * (12.0 / 512.0);

    final strokePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, strokePaint);

    Offset pointAt(double degrees) {
      final rad = degrees * math.pi / 180.0;
      return Offset(
        center.dx + radius * math.cos(rad),
        center.dy + radius * math.sin(rad),
      );
    }

    final p1 = pointAt(-90);
    final p2 = pointAt(30);
    final p3 = pointAt(150);

    final triangle = Path()
      ..moveTo(p1.dx, p1.dy)
      ..lineTo(p2.dx, p2.dy)
      ..lineTo(p3.dx, p3.dy)
      ..close();
    canvas.drawPath(triangle, strokePaint);

    final dotPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, dotRadius, dotPaint);
  }

  @override
  bool shouldRepaint(covariant _LogoMarkPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
