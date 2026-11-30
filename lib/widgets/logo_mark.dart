import 'dart:math' as math;
import 'package:flutter/material.dart';

class LogoMark extends StatelessWidget {
  final double size;
  final Color color;

  const LogoMark({super.key, this.size = 108, this.color = Colors.white});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _LogoPainter(color)),
    );
  }
}

class _LogoPainter extends CustomPainter {
  final Color color;
  const _LogoPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 1024.0);
    canvas.translate(-13, 23);

    final white = Paint()..color = color;
    final dark = Paint()..color = const Color(0xFF050506);

    canvas.drawRRect(
      RRect.fromLTRBAndCorners(235, 164, 770, 300,
          topLeft: const Radius.circular(50),
          topRight: const Radius.circular(50)),
      Paint()..color = const Color(0xFF2A2D33),
    );

    final body = RRect.fromLTRBR(114, 269, 869, 799, const Radius.circular(150));
    canvas.drawRRect(body, dark);
    canvas.drawRRect(
      body,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 30,
    );

    canvas.drawRRect(
      RRect.fromLTRBR(674, 474, 951, 665, const Radius.circular(80)),
      white,
    );
    canvas.drawCircle(const Offset(781, 569), 31, dark);

    const c = Offset(388, 523);
    const r = 176.0;
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..color = const Color(0xFF5C5F66)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5,
    );

    Offset pt(int i) {
      final a = (-90 + 40 * i) * math.pi / 180;
      return Offset(c.dx + r * math.cos(a), c.dy + r * math.sin(a));
    }

    final tri = Path()
      ..moveTo(pt(0).dx, pt(0).dy)
      ..lineTo(pt(3).dx, pt(3).dy)
      ..lineTo(pt(6).dx, pt(6).dy)
      ..close();
    canvas.drawPath(
      tri,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 14
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );

    final purple = Paint()..color = const Color(0xFF7C5CFF);
    final gray = Paint()..color = const Color(0xFF6B6E75);
    for (var i = 0; i < 9; i++) {
      final p = pt(i);
      if (i % 3 == 0) {
        canvas.drawCircle(p, 30, purple);
        canvas.drawCircle(p, 11, white);
      } else {
        canvas.drawCircle(p, 11, gray);
      }
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _LogoPainter oldDelegate) =>
      oldDelegate.color != color;
}
