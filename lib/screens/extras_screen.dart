import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../core/app_extras.dart';
import '../core/app_text.dart';

class ExtrasScreen extends StatefulWidget {
  const ExtrasScreen({super.key});
  @override
  State<ExtrasScreen> createState() => _ExtrasScreenState();
}

class _ExtrasScreenState extends State<ExtrasScreen> {
  static const _opts = <int, String>{
    -1: 'Default',
    0: 'Immediately',
    60: 'After 1 minute',
    300: 'After 5 minutes',
  };

  @override
  void initState() {
    super.initState();
    AppExtras.load().then((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: Text('Extras', style: AppText.titleSmall()),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text('Auto-lock', style: AppText.caption(color: AppColors.textSecondary)),
            const SizedBox(height: 8),
            for (final e in _opts.entries)
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () async {
                  await AppExtras.setAutoLock(e.key);
                  AppExtras.tap();
                  if (mounted) setState(() {});
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Row(
                    children: [
                      Expanded(child: Text(e.value, style: AppText.bodyMedium())),
                      if (AppExtras.autoLockSecs == e.key)
                        const Icon(CupertinoIcons.check_mark,
                            color: AppColors.purple, size: 20),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(child: Text('Demo alerts', style: AppText.bodyMedium())),
                CupertinoSwitch(
                  value: AppExtras.alerts,
                  onChanged: (v) async {
                    await AppExtras.setAlerts(v);
                    AppExtras.tap();
                    if (mounted) setState(() {});
                  },
                ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(child: Text('Haptics', style: AppText.bodyMedium())),
                CupertinoSwitch(
                  value: AppExtras.haptics,
                  onChanged: (v) async {
                    await AppExtras.setHaptics(v);
                    AppExtras.tap();
                    if (mounted) setState(() {});
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
