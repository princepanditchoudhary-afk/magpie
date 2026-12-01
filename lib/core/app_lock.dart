import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';

class AppLock {
  AppLock._();

  static const int pinLength = 4;
  static const FlutterSecureStorage _storage = FlutterSecureStorage();
  static const String _kPin = 'magpie_app_lock_pin_v1';
  static const String _kBio = 'magpie_app_lock_bio_v1';
  static final LocalAuthentication _auth = LocalAuthentication();
  static String? _pin;
  static final ValueNotifier<bool> enabled = ValueNotifier<bool>(false);
  static final ValueNotifier<bool> biometricEnabled =
      ValueNotifier<bool>(false);

  static Future<void> init() async {
    try {
      _pin = await _storage.read(key: _kPin);
      enabled.value = _pin != null && _pin!.length == pinLength;
      final bio = await _storage.read(key: _kBio);
      biometricEnabled.value = enabled.value && bio == '1';
    } catch (_) {
      _pin = null;
      enabled.value = false;
      biometricEnabled.value = false;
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
      await _storage.delete(key: _kBio);
      _pin = null;
      enabled.value = false;
      biometricEnabled.value = false;
      return true;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> biometricAvailable() async {
    try {
      final can = await _auth.canCheckBiometrics;
      if (!can) return false;
      final types = await _auth.getAvailableBiometrics();
      return types.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> authenticateBiometric(String reason) async {
    try {
      return await _auth.authenticate(
        localizedReason: reason,
        options: const AuthenticationOptions(
          biometricOnly: true,
          stickyAuth: true,
          useErrorDialogs: false,
        ),
      );
    } catch (_) {
      return false;
    }
  }

  static Future<void> setBiometric(bool on) async {
    try {
      if (on) {
        await _storage.write(key: _kBio, value: '1');
      } else {
        await _storage.delete(key: _kBio);
      }
      biometricEnabled.value = on;
    } catch (_) {}
  }
}
