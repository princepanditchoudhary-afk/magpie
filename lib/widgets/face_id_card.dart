import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';

const Color _faceIdPurple = Color(0xFF6B4EFF);

class FaceIdOverlay extends StatefulWidget {
  final Future<bool> Function() task;
  final ValueChanged<bool> onDone;
  const FaceIdOverlay({super.key, required this.task, required this.onDone});

  @override
  State<FaceIdOverlay> createState() => _FaceIdOverlayState();
}

class _FaceIdOverlayState extends State<FaceIdOverlay>
    with TickerProviderStateMixin {
  late final AnimationController _in;
  late final AnimationController _pulse;
  late final AnimationController _ok;
  bool _success = false;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    _in = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 240),
    )..forward();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _ok = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _start();
  }

  void _finish(bool ok) {
    if (_finished) return;
    _finished = true;
    widget.onDone(ok);
  }

  Future<void> _start() async {
    bool ok = false;
    try {
      ok = await widget.task();
    } catch (_) {
      ok = false;
    }
    if (!mounted || _finished) return;
    if (ok) {
      _pulse.stop();
      setState(() => _success = true);
      await _ok.forward();
      await Future<void>.delayed(const Duration(milliseconds: 450));
      if (!mounted) return;
      _finish(true);
    } else {
      _finish(false);
    }
  }

  @override
  void dispose() {
    _in.dispose();
    _pulse.dispose();
    _ok.dispose();
    super.dispose();
  }

  Widget _card() {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(28),
      child: SizedBox(
        width: 190,
        height: 210,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedBuilder(
              animation: Listenable.merge([_pulse, _ok]),
              builder: (_, __) => CustomPaint(
                size: const Size(76, 76),
                painter: _FacePainter(pulse: _pulse.value, check: _ok.value),
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Face ID',
              style: TextStyle(
                color: Colors.black,
                fontSize: 15,
                fontWeight: FontWeight.w600,
                decoration: TextDecoration.none,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              _success ? 'Face recognised' : 'Looking for you...',
              style: TextStyle(
                color: _success ? _faceIdPurple : Colors.black54,
                fontSize: 12,
                fontWeight: FontWeight.w400,
                decoration: TextDecoration.none,
              ),
            ),
            if (!_success) ...[
              const SizedBox(height: 10),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _finish(false),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  child: Text(
                    'Cancel',
                    style: TextStyle(
                      color: Colors.black87,
                      fontSize: 12,
                      decoration: TextDecoration.none,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final card = _card();
    return AnimatedBuilder(
      animation: _in,
      child: card,
      builder: (_, child) {
        final t = Curves.easeOut.transform(_in.value);
        return Stack(
          children: [
            Positioned.fill(
              child: BackdropFilter(
                filter: ui.ImageFilter.blur(sigmaX: 8 * t, sigmaY: 8 * t),
                child: ColoredBox(
                  color: Colors.black.withValues(alpha: 0.18 * t),
                ),
              ),
            ),
            Center(
              child: Opacity(
                opacity: t,
                child: Transform.scale(scale: 0.92 + 0.08 * t, child: child),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _FacePainter extends CustomPainter {
  final double pulse;
  final double check;
  const _FacePainter({required this.pulse, required this.check});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final paint = Paint()
      ..color = _faceIdPurple
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    if (check > 0) {
      final sweep = 2 * math.pi * math.min(1.0, check * 1.6);
      canvas.drawArc(Rect.fromLTWH(0, 0, w, h), -math.pi / 2, sweep, false, paint);
      final t = ((check - 0.4) / 0.6).clamp(0.0, 1.0);
      if (t > 0) {
        final tick = Path()
          ..moveTo(w * 0.28, h * 0.52)
          ..lineTo(w * 0.44, h * 0.68)
          ..lineTo(w * 0.74, h * 0.34);
        for (final m in tick.computeMetrics()) {
          canvas.drawPath(m.extractPath(0, m.length * t), paint);
        }
      }
      return;
    }

    const r = 14.0;
    final l = w * 0.28;
    final corners = Path()
      ..moveTo(0, l)
      ..lineTo(0, r)
      ..arcToPoint(const Offset(r, 0), radius: const Radius.circular(r))
      ..lineTo(l, 0)
      ..moveTo(w - l, 0)
      ..lineTo(w - r, 0)
      ..arcToPoint(Offset(w, r), radius: const Radius.circular(r))
      ..lineTo(w, l)
      ..moveTo(w, h - l)
      ..lineTo(w, h - r)
      ..arcToPoint(Offset(w - r, h), radius: const Radius.circular(r))
      ..lineTo(w - l, h)
      ..moveTo(l, h)
      ..lineTo(r, h)
      ..arcToPoint(Offset(0, h - r), radius: const Radius.circular(r))
      ..lineTo(0, h - l);
    canvas.drawPath(corners, paint);

    paint.color = _faceIdPurple.withValues(alpha: 0.55 + 0.45 * pulse);
    canvas.drawLine(Offset(w * 0.36, h * 0.34), Offset(w * 0.36, h * 0.44), paint);
    canvas.drawLine(Offset(w * 0.64, h * 0.34), Offset(w * 0.64, h * 0.44), paint);
    final nose = Path()
      ..moveTo(w * 0.5, h * 0.38)
      ..lineTo(w * 0.5, h * 0.54)
      ..quadraticBezierTo(w * 0.5, h * 0.6, w * 0.44, h * 0.58);
    canvas.drawPath(nose, paint);
    canvas.drawArc(
      Rect.fromLTWH(w * 0.34, h * 0.5, w * 0.32, h * 0.24),
      0.45,
      2.25,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _FacePainter old) =>
      old.pulse != pulse || old.check != check;
}
