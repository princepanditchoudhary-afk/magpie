import 'package:flutter/cupertino.dart' show CupertinoPageRoute;
import 'package:flutter/material.dart';
import '../widgets/fade_route.dart';
import 'package:flutter/services.dart';
import '../core/app_colors.dart';
import '../core/app_lock.dart';
import '../core/app_settings.dart';
import '../core/app_text.dart';
import '../widgets/app_lock_ui.dart';
import '../widgets/press_scale.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static Future<void> open(BuildContext context) {
    return Navigator.of(context).push(
      FadePageRoute<void>(builder: (_) => const SettingsScreen()),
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

  Widget _iconCircle(IconData icon, Color color) => Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        child: Icon(icon, color: Colors.white, size: 19),
      );

  Widget _label(String title, String? sub) => Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: AppText.bodyMedium()),
            if (sub != null)
              Text(sub, style: AppText.caption().copyWith(fontSize: 12)),
          ],
        ),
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
                        _iconCircle(Icons.dark_mode_rounded, AppColors.purple),
                        const SizedBox(width: 12),
                        _label('Dark mode', 'Easier on the eyes at night'),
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
                ValueListenableBuilder<bool>(
                  valueListenable: AppLock.enabled,
                  builder: (context, on, _) {
                    return Column(
                      children: [
                        Row(
                          children: [
                            _iconCircle(Icons.lock_rounded, AppColors.teal),
                            const SizedBox(width: 12),
                            _label('App Lock', 'Ask for a 4-digit PIN'),
                            Switch.adaptive(
                              value: on,
                              activeColor: AppColors.purple,
                              onChanged: (v) async {
                                HapticFeedback.selectionClick();
                                if (v) {
                                  await PinSetupScreen.open(context);
                                } else {
                                  final ok = await PinVerifyScreen.open(
                                    context,
                                    title: 'Enter PIN to turn off',
                                  );
                                  if (ok) await AppLock.disable();
                                }
                              },
                            ),
                          ],
                        ),
                        if (on) ...[
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 12),
                            child: Divider(height: 1, color: AppColors.divider),
                          ),
                          ValueListenableBuilder<bool>(
                            valueListenable: AppLock.biometricEnabled,
                            builder: (context, bio, _) => Row(
                              children: [
                                _iconCircle(Icons.fingerprint_rounded,
                                    AppColors.incomeGreen),
                                const SizedBox(width: 12),
                                _label('Fingerprint',
                                    'Unlock without typing the PIN'),
                                Switch.adaptive(
                                  value: bio,
                                  activeColor: AppColors.purple,
                                  onChanged: (v) async {
                                    HapticFeedback.selectionClick();
                                    if (!v) {
                                      await AppLock.setBiometric(false);
                                      return;
                                    }
                                    final avail =
                                        await AppLock.biometricAvailable();
                                    if (!avail) {
                                      if (!context.mounted) return;
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                              'Set up a fingerprint in your phone settings first.'),
                                        ),
                                      );
                                      return;
                                    }
                                    final ok =
                                        await AppLock.authenticateBiometric(
                                            'Confirm your fingerprint');
                                    if (ok) await AppLock.setBiometric(true);
                                  },
                                ),
                              ],
                            ),
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 12),
                            child: Divider(height: 1, color: AppColors.divider),
                          ),
                          ValueListenableBuilder<bool>(
  valueListenable: AppLock.faceIdEnabled,
  builder: (context, face, _) => Row(
    children: [
      _iconCircle(Icons.face_rounded, AppColors.purple),
      const SizedBox(width: 12),
      _label('Face ID', 'Unlock with the Face ID animation'),
      Switch.adaptive(
        value: face,
        activeColor: AppColors.purple,
        onChanged: (v) async {
          HapticFeedback.selectionClick();
          if (!v) {
            await AppLock.setFaceId(false);
            return;
          }
          final avail = await AppLock.biometricAvailable();
          if (!avail) {
            if (!context.mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                    'Set up face or fingerprint unlock in your phone settings first.'),
              ),
            );
            return;
          }
          final ok = await AppLock.authenticateBiometric(
              'Confirm to turn on Face ID');
          if (ok) await AppLock.setFaceId(true);
        },
      ),
    ],
  ),
),
const Padding(
                            padding: EdgeInsets.symmetric(vertical: 12),
                            child: Divider(height: 1, color: AppColors.divider),
                          ),
                          PressScale(
                            onTap: () async {
                              final ok = await PinVerifyScreen.open(context);
                              if (!context.mounted) return;
                              if (ok) {
                                await PinSetupScreen.open(context,
                                    changing: true);
                              }
                            },
                            child: Row(
                              children: [
                                _iconCircle(
                                    Icons.key_rounded, AppColors.pendingAmber),
                                const SizedBox(width: 12),
                                _label('Change PIN', null),
                                const Icon(Icons.chevron_right_rounded,
                                    color: AppColors.textMuted),
                              ],
                            ),
                          ),
                        ],
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  'The lock asks for your PIN when you open the app, and when you come back after 15 seconds away.',
                  style: AppText.caption().copyWith(fontSize: 12),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
