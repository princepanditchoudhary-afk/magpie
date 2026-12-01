import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AppLock {
  AppLock._();

  static const int pinLength = 4;
  static const FlutterSecureStorage _storage = FlutterSecureStorage();
  static const String _kPin = 'magpie_app_lock_pin_v1';
  static String? _pin;
  static final ValueNotifier<bool> enabled = ValueNotifier<bool>(false);

  static Future<void> init() async {
    try {
      _pin = await _storage.read(key: _kPin);
      enabled.value = _pin != null && _pin!.length == pinLength;
    } catch (_) {
      _pin = null;
      enabled.value = false;
    }
  }

  static bool verify(String pin) => _pin != null && pin == _pin;

  static Future<bool> setPin(String pin) async {
    try {
      await _storage.write(key: _kPin, value: pin);
      _pin = pin;
      enabled.value = true;
      return true;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> disable() async {
    try {
      await _storage.delete(key: _kPin);
      _pin = null;
      enabled.value = false;
      return true;
    } catch (_) {
      return false;
    }
  }
}
