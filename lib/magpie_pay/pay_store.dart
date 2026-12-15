import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class PayStore {
  PayStore._();

  static const FlutterSecureStorage _s = FlutterSecureStorage();
  static const String _kPer = 'magpie_pay_per_v1';
  static const String _kDay = 'magpie_pay_day_v1';
  static const String _kSpent = 'magpie_pay_spent_v1';
  static const String _kPreset = 'magpie_pay_preset_v1';

  static double perLimit = 500;
  static double dayLimit = 2000;
  static double autoPreset = 100;
  static double _spent = 0;
  static String _spentDay = '';

  static final ValueNotifier<bool> autoOn = ValueNotifier<bool>(false);
  static DateTime? _autoUntil;

  static String _today() {
    final n = DateTime.now();
    return '${n.year}-${n.month}-${n.day}';
  }

  static Future<void> load() async {
    try {
      perLimit = double.tryParse(await _s.read(key: _kPer) ?? '') ?? 500;
      dayLimit = double.tryParse(await _s.read(key: _kDay) ?? '') ?? 2000;
      autoPreset = double.tryParse(await _s.read(key: _kPreset) ?? '') ?? 100;
      final raw = await _s.read(key: _kSpent) ?? '';
      final parts = raw.split('|');
      if (parts.length == 2 && parts[0] == _today()) {
        _spent = double.tryParse(parts[1]) ?? 0;
        _spentDay = parts[0];
      }
    } catch (_) {}
  }

  static Future<void> saveLimits(double per, double day, double preset) async {
    perLimit = per;
    dayLimit = day;
    autoPreset = preset;
    try {
      await _s.write(key: _kPer, value: per.toString());
      await _s.write(key: _kDay, value: day.toString());
      await _s.write(key: _kPreset, value: preset.toString());
    } catch (_) {}
  }

  static double spentToday() => _spentDay == _today() ? _spent : 0;

  static Future<void> addSpent(double a) async {
    final t = _today();
    if (_spentDay != t) {
      _spentDay = t;
      _spent = 0;
    }
    _spent += a;
    try {
      await _s.write(key: _kSpent, value: '$t|$_spent');
    } catch (_) {}
  }

  static void startAuto() {
    _autoUntil = DateTime.now().add(const Duration(minutes: 5));
    autoOn.value = true;
  }

  static void stopAuto() {
    _autoUntil = null;
    autoOn.value = false;
  }

  static bool autoActive() {
    final u = _autoUntil;
    if (u == null) return false;
    if (DateTime.now().isAfter(u)) {
      stopAuto();
      return false;
    }
    return true;
  }

  static int autoSecondsLeft() {
    final u = _autoUntil;
    if (u == null) return 0;
    return max(0, u.difference(DateTime.now()).inSeconds);
  }

  static String? checkLimits(double amount, double cardBalance) {
    if (amount <= 0) return 'Enter a valid amount';
    if (amount > perLimit) {
      return 'Above per-payment limit (${perLimit.toStringAsFixed(0)})';
    }
    if (spentToday() + amount > dayLimit) {
      return 'Above daily limit (${dayLimit.toStringAsFixed(0)})';
    }
    if (amount > cardBalance) return 'Not enough balance on this card';
    return null;
  }

  static String newReceiptId() {
    const c = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final r = Random.secure();
    return 'MP-${List.generate(8, (_) => c[r.nextInt(c.length)]).join()}';
  }
}
