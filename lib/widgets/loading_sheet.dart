import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../core/app_text.dart';

/// Shows a "loading" bottom sheet for [minTime], closes it, then runs [task].
Future<void> runWithLoader(
  BuildContext context, {
  String message = 'Adding your card\u2026',
  Duration minTime = const Duration(milliseconds: 1400),
  required VoidCallback task,
}) async {
  final nav = Navigator.of(context);
  showModalBottomSheet<void>(
    context: context,
    isDismissible: false,
    enableDrag: false,
    backgroundColor: Colors.transparent,
    builder: (_) => PopScope(
      canPop: false,
      child: _LoaderSheet(message: message),
    ),
  );
  await Future<void>.delayed(minTime);
  if (nav.mounted) nav.pop();
  await Future<void>.delayed(const Duration(milliseconds: 260));
  task();
}

class _LoaderSheet extends StatelessWidget {
  final String message;
  const _LoaderSheet({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 250,
          child: Column(
            children: [
              const SizedBox(height: 12),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.divider,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const Spacer(),
              const _TwoDots(),
              const SizedBox(height: 18),
              Text(message, style: AppText.bodyMedium()),
              const Spacer(flex: 2),
            ],
          ),
        ),
      ),
    );
  }
}

class _TwoDots extends StatefulWidget {
  const _TwoDots();

  @override
  State<_TwoDots> createState() => _TwoDotsState();
}

class _TwoDotsState extends State<_TwoDots>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 750),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 76,
      height: 30,
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final e = Curves.easeInOutCubic.transform(_c.value);
          return Stack(
            children: [
              Positioned(
                left: 44 * e,
                top: 1,
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: const BoxDecoration(
                    color: AppColors.purple,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              Positioned(
                left: 44 * (1 - e) + 4,
                top: 7,
                child: Container(
                  width: 16,
                  height: 16,
                  decoration: const BoxDecoration(
                    color: Color(0x805B3FD9),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
