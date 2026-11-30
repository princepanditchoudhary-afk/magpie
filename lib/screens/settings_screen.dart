import 'package:flutter/cupertino.dart' show CupertinoPageRoute;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/app_colors.dart';
import '../core/app_settings.dart';
import '../core/app_text.dart';
import '../widgets/press_scale.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static Future<void> open(BuildContext context) {
    return Navigator.of(context).push(
      CupertinoPageRoute<void>(builder: (_) => const SettingsScreen()),
    );
  }

  Widget _section(String title) => Padding(
        padding: const EdgeInsets.only(left: 4, bottom: 8, top: 20),
        child: Text(
          title.toUpperCase(),
          style: AppText.caption(color: AppColors.textSecondary)
              .copyWith(fontWeight: FontWeight.w600, letterSpacing: 0.8),
        ),
      );

  Widget _card(Widget child) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          boxShadow: AppColors.softShadow,
        ),
        child: child,
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(22, 20, 22, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  PressScale(
                    onTap: () => Navigator.of(context).maybePop(),
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        shape: BoxShape.circle,
                        boxShadow: AppColors.softShadow,
                      ),
                      child: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        size: 18,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Text(
                    'Settings',
                    style: AppText.titleSmall().copyWith(fontSize: 22),
                  ),
                ],
              ),
              _section('Appearance'),
              _card(
                ValueListenableBuilder<ThemeMode>(
                  valueListenable: themeModeNotifier,
                  builder: (context, mode, _) {
                    return Row(
                      children: [
                        const Icon(Icons.dark_mode_rounded,
                            color: AppColors.purple, size: 22),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text('Dark mode', style: AppText.bodyMedium()),
                        ),
                        Switch.adaptive(
                          value: mode == ThemeMode.dark,
                          activeColor: AppColors.purple,
                          onChanged: (v) {
                            HapticFeedback.selectionClick();
                            themeModeNotifier.value =
                                v ? ThemeMode.dark : ThemeMode.light;
                          },
                        ),
                      ],
                    );
                  },
                ),
              ),
              _section('Security'),
              _card(
                Row(
                  children: [
                    const Icon(Icons.lock_outline_rounded,
                        color: AppColors.purple, size: 22),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text('App Lock', style: AppText.bodyMedium()),
                    ),
                    Text('Coming next', style: AppText.caption()),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
