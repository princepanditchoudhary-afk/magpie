import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'logo_mark.dart';

enum AppIconStyle { original, pocket, vflap, ring }

String appIconLabel(AppIconStyle s) {
  switch (s) {
    case AppIconStyle.original:
      return 'Original';
    case AppIconStyle.pocket:
      return 'Pocket card';
    case AppIconStyle.vflap:
      return 'V flap';
    case AppIconStyle.ring:
      return 'Ring clasp';
  }
}

class AppIconStore {
  AppIconStore._();

  static const String _key = 'magpie_app_icon_v1';
  static final ValueNotifier<AppIconStyle> style =
      ValueNotifier<AppIconStyle>(AppIconStyle.original);

  static Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final i = prefs.getInt(_key) ?? 0;
      if (i >= 0 && i < AppIconStyle.values.length) {
        style.value = AppIconStyle.values[i];
      }
    } catch (_) {}
  }

  static Future<void> set(AppIconStyle s) async {
    style.value = s;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_key, s.index);
    } catch (_) {}
  }
}

class AppIconView extends StatelessWidget {
  final AppIconStyle style;
  final double size;

  const AppIconView({super.key, required this.style, this.size = 96});

  @override
  Widget build(BuildContext context) {
    if (style == AppIconStyle.original) {
      return SizedBox(
        width: size,
        height: size,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(size * 0.225),
          child: DecoratedBox(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF26272C), Color(0xFF050506)],
              ),
            ),
            child: Center(child: LogoMark(size: size * 0.9)),
          ),
        ),
      );
    }
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _NewIconPainter(style)),
    );
  }
}

class _NewIconPainter extends CustomPainter {
  final AppIconStyle style;
  const _NewIconPainter(this.style);

  static const Color _bg = Color(0xFF0A0A0A);
  static const Color _front = Color(0xFFFFFFFF);
  static const Color _back = Color(0xFFC9CBD6);
  static const Color _accent = Color(0xFF7C5CFF);

  void _dashed(Canvas canvas, RRect rr, Paint paint, double dash, double gap) {
    final path = Path()..addRRect(rr);
    for (final m in path.computeMetrics()) {
      double d = 0;
      while (d < m.length) {
        final end = math.min(d + dash, m.length);
        canvas.drawPath(m.extractPath(d, end), paint);
        d += dash + gap;
      }
    }
  }

  void _stitch(Canvas canvas, RRect rr) {
    final p = Paint()
      ..color = Colors.black.withValues(alpha: 0.25)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5;
    _dashed(canvas, rr, p, 16, 14);
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 1024.0);

    final tile = RRect.fromLTRBR(0, 0, 1024, 1024, const Radius.circular(230));
    canvas.drawRRect(tile, Paint()..color = _bg);

    canvas.save();
    canvas.clipRRect(tile);
    final gloss = Path()
      ..moveTo(0, 0)
      ..lineTo(1024, 0)
      ..lineTo(1024, 420)
      ..cubicTo(760, 500, 260, 500, 0, 420)
      ..close();
    canvas.drawPath(
        gloss, Paint()..color = Colors.white.withValues(alpha: 0.1));
    canvas.restore();

    double cx;
    double cy;
    switch (style) {
      case AppIconStyle.pocket:
        cx = 530;
        cy = 490;
        break;
      case AppIconStyle.vflap:
        cx = 512;
        cy = 515;
        break;
      default:
        cx = 512;
        cy = 525;
    }

    canvas.translate(512, 505);
    canvas.scale(0.95);
    canvas.translate(-cx, -cy);

    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, 800), width: 660, height: 64),
      Paint()..color = Colors.black.withValues(alpha: 0.28),
    );

    final front = Paint()..color = _front;
    final accent = Paint()..color = _accent;
    final white = Paint()..color = Colors.white;

    switch (style) {
      case AppIconStyle.pocket:
        canvas.drawRRect(
            RRect.fromLTRBR(250, 210, 774, 440, const Radius.circular(46)),
            accent);
        canvas.drawRect(
            const Rect.fromLTWH(250, 240, 524, 36),
            Paint()..color = Colors.white.withValues(alpha: 0.3));
        canvas.drawRRect(
            RRect.fromLTRBR(300, 296, 420, 308, const Radius.circular(6)),
            Paint()..color = Colors.white.withValues(alpha: 0.6));
        canvas.drawRRect(
            RRect.fromLTRBR(150, 330, 874, 770, const Radius.circular(120)),
            front);
        _stitch(canvas,
            RRect.fromLTRBR(195, 375, 829, 725, const Radius.circular(80)));
        canvas.drawRRect(
            RRect.fromLTRBR(620, 505, 910, 675, const Radius.circular(85)),
            accent);
        canvas.drawCircle(const Offset(762, 590), 36, white);
        canvas.drawCircle(const Offset(762, 590), 13, accent);
        break;
      case AppIconStyle.vflap:
        canvas.drawRRect(
            RRect.fromLTRBR(150, 260, 874, 770, const Radius.circular(130)),
            front);
        canvas.drawRRect(
            RRect.fromLTRBR(230, 700, 794, 710, const Radius.circular(5)),
            Paint()..color = Colors.black.withValues(alpha: 0.15));
        final flap = Path()
          ..moveTo(150, 380)
          ..quadraticBezierTo(150, 260, 270, 260)
          ..lineTo(754, 260)
          ..quadraticBezierTo(874, 260, 874, 380)
          ..quadraticBezierTo(874, 400, 856, 410)
          ..lineTo(548, 600)
          ..quadraticBezierTo(512, 622, 476, 600)
          ..lineTo(168, 410)
          ..quadraticBezierTo(150, 400, 150, 380)
          ..close();
        canvas.save();
        canvas.translate(0, 16);
        canvas.drawPath(
            flap, Paint()..color = Colors.black.withValues(alpha: 0.18));
        canvas.restore();
        canvas.drawPath(flap, accent);
        canvas.drawCircle(const Offset(512, 565), 32, white);
        canvas.drawCircle(const Offset(512, 565), 12, accent);
        break;
      case AppIconStyle.ring:
        canvas.drawRRect(
            RRect.fromLTRBR(150, 280, 874, 770, const Radius.circular(130)),
            front);
        final band = Path()
          ..moveTo(150, 410)
          ..quadraticBezierTo(150, 280, 280, 280)
          ..lineTo(744, 280)
          ..quadraticBezierTo(874, 280, 874, 410)
          ..close();
        canvas.drawPath(band, Paint()..color = _back);
        canvas.drawRect(
            const Rect.fromLTWH(150, 410, 724, 8),
            Paint()..color = Colors.black.withValues(alpha: 0.12));
        _stitch(canvas,
            RRect.fromLTRBR(200, 470, 824, 720, const Radius.circular(70)));
        canvas.drawArc(
          Rect.fromCircle(center: const Offset(700, 590), radius: 88),
          -math.pi / 3,
          380 / 88,
          false,
          Paint()
            ..color = _accent
            ..style = PaintingStyle.stroke
            ..strokeWidth = 30
            ..strokeCap = StrokeCap.round,
        );
        canvas.drawCircle(const Offset(700, 590), 26, accent);
        break;
      case AppIconStyle.original:
        break;
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _NewIconPainter oldDelegate) =>
      oldDelegate.style != style;
}
