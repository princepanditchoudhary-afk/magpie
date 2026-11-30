import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../core/app_text.dart';
import 'home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  late AnimationController _logoCtrl;
  late AnimationController _barCtrl;
  late Animation<double> _logoFade;
  late Animation<Offset> _logoSlide;
  late Animation<double> _barWidth;

  @override
  void initState() {
    super.initState();

    _logoCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
    _barCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600));

    _logoFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _logoCtrl, curve: Curves.easeOut),
    );
    _logoSlide = Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero).animate(
      CurvedAnimation(parent: _logoCtrl, curve: Curves.easeOut),
    );
    _barWidth = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _barCtrl, curve: Curves.easeInOut),
    );

    _startSequence();
  }

  Future<void> _startSequence() async {
    await Future.delayed(const Duration(milliseconds: 200));
    _logoCtrl.forward();
    await Future.delayed(const Duration(milliseconds: 400));
    _barCtrl.forward();
    await Future.delayed(const Duration(milliseconds: 2000));
    if (mounted) {
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (_, anim, __) => FadeTransition(
            opacity: anim,
            child: const HomeScreen(),
          ),
          transitionDuration: const Duration(milliseconds: 500),
        ),
      );
    }
  }

  @override
  void dispose() {
    _logoCtrl.dispose();
    _barCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Stack(
          children: [
            // Center Content
            Center(
              child: FadeTransition(
                opacity: _logoFade,
                child: SlideTransition(
                  position: _logoSlide,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // App Icon circle
                      Container(
                        width: 88,
                        height: 88,
                        decoration: BoxDecoration(
                          color: AppColors.purple,
                          borderRadius: BorderRadius.circular(26),
                          boxShadow: AppColors.purpleShadow,
                        ),
                        child: const Icon(Icons.account_balance_wallet_rounded, color: Colors.white, size: 44),
                      ),
                      const SizedBox(height: 28),
                      // "Magpie." title
                      RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: 'Magpie',
                              style: AppText.display(),
                            ),
                            TextSpan(
                              text: '.',
                              style: AppText.display(color: AppColors.purple),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      // Tagline
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 42),
                        child: Text(
                          'Send, spend and track every card —\nyour money life in one calm place.',
                          style: AppText.body(color: AppColors.textSecondary),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            // Loading Bar at Bottom
            Positioned(
              left: 40,
              right: 40,
              bottom: 48,
              child: Column(
                children: [
                  AnimatedBuilder(
                    animation: _barWidth,
                    builder: (context, _) {
                      return LayoutBuilder(
                        builder: (context, constraints) {
                          return Stack(
                            children: [
                              // Track
                              Container(
                                height: 3,
                                width: constraints.maxWidth,
                                decoration: BoxDecoration(
                                  color: AppColors.purple.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                              // Fill
                              Container(
                                height: 3,
                                width: constraints.maxWidth * _barWidth.value,
                                decoration: BoxDecoration(
                                  color: AppColors.purple,
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                            ],
                          );
                        },
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
