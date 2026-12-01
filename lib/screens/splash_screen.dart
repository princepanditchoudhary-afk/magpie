import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/app_colors.dart';
import '../core/app_settings.dart';
import '../widgets/app_icons.dart';
import 'home_screen.dart';

class _Bill {
  final double x;
  final double delay;
  final double span;
  final double size;
  final double rot0;
  final double rot1;
  const _Bill({
    required this.x,
    required this.delay,
    required this.span,
    required this.size,
    required this.rot0,
    required this.rot1,
  });
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final List<_Bill> _bills;

  @override
  void initState() {
    super.initState();
    final r = math.Random(11);
    _bills = List<_Bill>.generate(
      18,
      (i) => _Bill(
        x: 0.04 + r.nextDouble() * 0.88,
        delay: r.nextDouble() * 0.42,
        span: 0.34 + r.nextDouble() * 0.16,
        size: 26 + r.nextDouble() * 20,
        rot0: (r.nextDouble() - 0.5) * 1.2,
        rot1: (r.nextDouble() - 0.5) * 3.0,
      ),
    );
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    );
    _run();
  }

  Future<void> _run() async {
    await _ctrl.forward();
    await Future<void>.delayed(const Duration(milliseconds: 250));
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        pageBuilder: (_, anim, __) => FadeTransition(
          opacity: anim,
          child: const HomeScreen(),
        ),
        transitionDuration: const Duration(milliseconds: 650),
      ),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: LayoutBuilder(
          builder: (context, c) {
            return AnimatedBuilder(
              animation: _ctrl,
              builder: (context, _) {
                final t = _ctrl.value;
                final title = Curves.easeOutCubic
                    .transform(((t - 0.5) / 0.3).clamp(0.0, 1.0).toDouble());
                final tag = Curves.easeOutCubic
                    .transform(((t - 0.62) / 0.3).clamp(0.0, 1.0).toDouble());
                return Stack(
                  children: [
                    ..._bills.map((b) {
                      final local = ((t - b.delay) / b.span)
                          .clamp(0.0, 1.0)
                          .toDouble();
                      if (local <= 0) return const SizedBox.shrink();
                      final eased = Curves.easeIn.transform(local);
                      final y = -60 + eased * (c.maxHeight + 120);
                      final fade =
                          local > 0.85 ? (1 - local) / 0.15 : 1.0;
                      return Positioned(
                        left: b.x * c.maxWidth - b.size / 2,
                        top: y,
                        child: Opacity(
                          opacity: fade.clamp(0.0, 1.0).toDouble(),
                          child: Transform.rotate(
                            angle: b.rot0 + (b.rot1 - b.rot0) * local,
                            child: Text(
                              '\u{1F4B5}',
                              style: TextStyle(fontSize: b.size),
                            ),
                          ),
                        ),
                      );
                    }),
                    Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Opacity(
                            opacity: title,
                            child: ReverseDark(
                              child: ValueListenableBuilder<AppIconStyle>(
                                valueListenable: AppIconStore.style,
                                builder: (_, st, __) =>
                                    AppIconView(style: st, size: 92),
                              ),
                            ),
                          ),
                          const SizedBox(height: 22),
                          Opacity(
                            opacity: title,
                            child: Transform.translate(
                              offset: Offset(0, (1 - title) * 14),
                              child: Text.rich(
                                TextSpan(
                                  children: [
                                    TextSpan(
                                      text: 'Magpie',
                                      style: GoogleFonts.inter(
                                        fontSize: 40,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: -1.2,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    TextSpan(
                                      text: '.',
                                      style: GoogleFonts.inter(
                                        fontSize: 40,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.purple,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Opacity(
                            opacity: tag,
                            child: Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 44),
                              child: Text(
                                'Send, spend and track every card \u2014 your whole money life in one calm place.',
                                textAlign: TextAlign.center,
                                style: GoogleFonts.inter(
                                  fontSize: 13,
                                  height: 1.5,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      left: 70,
                      right: 70,
                      bottom: 56,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: t,
                          minHeight: 4,
                          backgroundColor: AppColors.purpleSoft,
                          color: AppColors.purple,
                        ),
                      ),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }
}
