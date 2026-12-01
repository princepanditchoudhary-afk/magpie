import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../core/app_text.dart';

Future<void> showSuccessCheck(BuildContext context, String message) {
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: false,
    barrierLabel: 'success',
    barrierColor: const Color(0x2E000000),
    transitionDuration: const Duration(milliseconds: 260),
    pageBuilder: (_, __, ___) => _SuccessCheck(message: message),
    transitionBuilder: (_, anim, __, child) {
      final c = CurvedAnimation(
        parent: anim,
        curve: Curves.easeOutBack,
        reverseCurve: Curves.easeIn,
      );
      return FadeTransition(
        opacity: anim,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.85, end: 1.0).animate(c),
          child: child,
        ),
      );
    },
  );
}

class _SuccessCheck extends StatefulWidget {
  final String message;
  const _SuccessCheck({required this.message});

  @override
  State<_SuccessCheck> createState() => _SuccessCheckState();
}

class _SuccessCheckState extends State<_SuccessCheck>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 750),
    )..forward();
    Future<void>.delayed(const Duration(milliseconds: 1600), () {
      if (mounted) Navigator.of(context).pop();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 48),
        padding: const EdgeInsets.fromLTRB(32, 30, 32, 26),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(30),
          boxShadow: const [
            BoxShadow(
              color: Color(0x33000000),
              blurRadius: 40,
              offset: Offset(0, 16),
            ),
          ],
        ),
        child: Material(
          type: MaterialType.transparency,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 78,
                height: 78,
                child: AnimatedBuilder(
                  animation: _c,
                  builder: (_, __) => CustomPaint(painter: _CheckPainter(_c.value)),
                ),
              ),
              const SizedBox(height: 18),
              Text('Done', style: AppText.titleMedium()),
              const SizedBox(height: 6),
              Text(
                widget.message,
                textAlign: TextAlign.center,
                style: AppText.caption(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CheckPainter extends CustomPainter {
  final double t;
  _CheckPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.width / 2;
    final circleT = (t / 0.55).clamp(0.0, 1.0).toDouble();
    final scale = Curves.easeOutBack.transform(circleT);
    canvas.drawCircle(
      c,
      r * scale.clamp(0.0, 1.2).toDouble(),
      Paint()..color = AppColors.incomeGreen,
    );

    final checkT = ((t - 0.45) / 0.55).clamp(0.0, 1.0).toDouble();
    if (checkT <= 0) return;
    final p1 = Offset(size.width * 0.28, size.height * 0.52);
    final p2 = Offset(size.width * 0.44, size.height * 0.68);
    final p3 = Offset(size.width * 0.73, size.height * 0.36);
    final l1 = (p2 - p1).distance;
    final l2 = (p3 - p2).distance;
    final d = Curves.easeOut.transform(checkT) * (l1 + l2);
    final path = Path()..moveTo(p1.dx, p1.dy);
    if (d <= l1) {
      final q = p1 + (p2 - p1) * (d / l1);
      path.lineTo(q.dx, q.dy);
    } else {
      path.lineTo(p2.dx, p2.dy);
      final q = p2 + (p3 - p2) * ((d - l1) / l2);
      path.lineTo(q.dx, q.dy);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5.5
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_CheckPainter old) => old.t != t;
}
