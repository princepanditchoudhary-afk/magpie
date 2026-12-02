import '../core/app_extras.dart';
import 'extras_screen.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../widgets/fade_route.dart';
import 'package:flutter/services.dart';
import '../core/app_colors.dart';
import '../core/app_lock.dart';
import '../core/app_settings.dart';
import '../core/app_text.dart';
import '../widgets/app_icons.dart';
import '../widgets/app_lock_ui.dart';
import '../widgets/press_scale.dart';
import '../widgets/vx_notifs.dart';
import '../core/app_update.dart';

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
          border: Border.all(color: const Color(0x0F000000), width: 0.5),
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
                    style: AppText.titleSmall().copyWith(fontSize: 34, fontWeight: FontWeight.w700),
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
                        CupertinoSwitch(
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
              _section('App logo'),
              _card(
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _AppIconPicker(),
                    const SizedBox(height: 12),
                    Text(
                      'Pick the logo shown inside the app. The home-screen icon stays the same.',
                      style: AppText.caption().copyWith(fontSize: 12),
                    ),
                  ],
                ),
              ),
              _section('Notifications'),
              _card(
                PressScale(
                  onTap: () => NotificationsScreen.open(context),
                  child: Row(
                    children: [
                      _iconCircle(Icons.notifications_rounded, AppColors.badgeRed),
                      const SizedBox(width: 12),
                      _label('Notifications', 'Payments, SIP, crypto and tips'),
                      const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
                    ],
                  ),
                ),
              ),
              _section('Updates'),
              _card(
                PressScale(
                  onTap: () => checkForUpdate(context),
                  child: Row(
                    children: [
                      _iconCircle(Icons.system_update_rounded, AppColors.purple),
                      const SizedBox(width: 12),
                      _label('Check for updates',
                          kBuildNum == 0 ? 'Development build' : 'Build $kBuildNum'),
                      const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
                    ],
                  ),
                ),
              ),
              _section('Extras'),
              _card(
                PressScale(
                  onTap: () => Navigator.of(context).push(
                      CupertinoPageRoute(builder: (_) => const ExtrasScreen())),
                  child: Row(
                    children: [
                      _iconCircle(Icons.auto_awesome_rounded, AppColors.purple),
                      const SizedBox(width: 12),
                      _label('Extras', 'Auto-lock timer, haptics'),
                      const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
                    ],
                  ),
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
                            _label('App Lock', 'Ask for a 6-digit PIN'),
                            CupertinoSwitch(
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
                                CupertinoSwitch(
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
      CupertinoSwitch(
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
                  'The lock asks for your PIN when you open the app, and when you come back after 15 seconds away.\n\nVORTX keeps your records on this phone only. No real money is moved.',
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


class _AppIconPicker extends StatelessWidget {
  const _AppIconPicker();

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AppIconStyle>(
      valueListenable: AppIconStore.style,
      builder: (context, current, _) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: AppIconStyle.values.map((s) {
            final selected = s == current;
            return Expanded(
              child: PressScale(
                onTap: () {
                  HapticFeedback.selectionClick();
                  AppIconStore.set(s);
                },
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color:
                              selected ? AppColors.purple : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: ReverseDark(
                        child: AppIconView(style: s, size: 56),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      appIconLabel(s),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: AppText.caption(
                        color: selected
                            ? AppColors.purple
                            : AppColors.textSecondary,
                      ).copyWith(fontSize: 11, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}
