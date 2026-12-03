import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppExtras {
  static int autoLockSecs = -1;
  static bool haptics = false;
  static bool alerts = true;

  static Future<void> load() async {
    try {
      final p = await SharedPreferences.getInstance();
      autoLockSecs = p.getInt('vx_autolock_secs') ?? -1;
      haptics = p.getBool('vx_haptics') ?? false;
      alerts = p.getBool('vx_alerts') ?? true;
    } catch (_) {}
  }

  static Future<void> setAutoLock(int v) async {
    autoLockSecs = v;
    try {
      final p = await SharedPreferences.getInstance();
      await p.setInt('vx_autolock_secs', v);
    } catch (_) {}
  }

  static Future<void> setHaptics(bool v) async {
    haptics = v;
    try {
      final p = await SharedPreferences.getInstance();
      await p.setBool('vx_haptics', v);
    } catch (_) {}
  }

  static Future<void> setAlerts(bool v) async {
    alerts = v;
    try {
      final p = await SharedPreferences.getInstance();
      await p.setBool('vx_alerts', v);
    } catch (_) {}
  }

  static void tap() {
    if (!haptics) return;
    try {
      HapticFeedback.lightImpact();
    } catch (_) {}
  }

  static Duration grace(Duration d) =>
      autoLockSecs < 0 ? d : Duration(seconds: autoLockSecs);
}
