import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';

class AppLock {
  AppLock._();

  static const int newPinLength = 6;
  static int pinLength = newPinLength;
  static const int _iters = 10000;
  static const int _itersV3 = 50000;
  static const FlutterSecureStorage _storage = FlutterSecureStorage();
  static const String _kPin = 'magpie_app_lock_pin_v1';
  static const String _kLen = 'magpie_app_lock_len_v1';
  static const String _kBio = 'magpie_app_lock_bio_v1';
  static const String _kFails = 'magpie_app_lock_fails_v1';
  static const String _kFace = 'magpie_face_id_v1';
  static const String _kLockUntil = 'magpie_app_lock_until_v1';
  static final LocalAuthentication _auth = LocalAuthentication();
  static String? _pin;
  static int _fails = 0;
  static int _lockUntil = 0;
  static final ValueNotifier<bool> enabled = ValueNotifier<bool>(false);
  static final ValueNotifier<bool> biometricEnabled =
      ValueNotifier<bool>(false);
  static final ValueNotifier<bool> faceIdEnabled = ValueNotifier<bool>(false);

  static bool get _legacy =>
      _pin != null && !_pin!.startsWith('v2\$') && !_pin!.startsWith('v3\$');

  static String _hash(String pin, String salt, [int iters = _iters]) {
    List<int> d = utf8.encode('$salt:$pin');
    for (var i = 0; i < iters; i++) {
      d = sha256.convert(d).bytes;
    }
    return base64Url.encode(d);
  }

  static String _make(String pin) {
    final r = Random.secure();
    final salt = base64Url.encode(List<int>.generate(16, (_) => r.nextInt(256)));
    return 'v3\$$salt\$${_hash(pin, salt, _itersV3)}';
  }

  static bool _same(String a, String b) {
    if (a.length != b.length) return false;
    var r = 0;
    for (var i = 0; i < a.length; i++) {
      r |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return r == 0;
  }

  static bool _check(String pin) {
    if (_pin == null) return false;
    if (_legacy) return _same(pin, _pin!);
    final p = _pin!.split('\$');
    if (p.length != 3) return false;
    return _same(_hash(pin, p[1], p[0] == 'v3' ? _itersV3 : _iters), p[2]);
  }

  static Future<String?> _readRetry(String key) async {
    for (var i = 0; i < 2; i++) {
      try {
        return await _storage.read(key: key);
      } catch (_) {
        await Future<void>.delayed(const Duration(milliseconds: 300));
      }
    }
    return _storage.read(key: key);
  }

  static Future<void> init() async {
    try {
      _pin = await _readRetry(_kPin);
      _fails = int.tryParse(await _readRetry(_kFails) ?? '') ?? 0;
      _lockUntil = int.tryParse(await _readRetry(_kLockUntil) ?? '') ?? 0;
      final has = _pin != null && _pin!.isNotEmpty;
      if (has) {
        pinLength = _legacy
            ? _pin!.length
            : (int.tryParse(await _readRetry(_kLen) ?? '') ?? newPinLength);
      }
      enabled.value = has;
      final bio = await _storage.read(key: _kBio);
      biometricEnabled.value = enabled.value && bio == '1';
      final face = await _storage.read(key: _kFace);
      faceIdEnabled.value = enabled.value && face == '1';
    } catch (_) {
      _pin = null;
      enabled.value = false;
      biometricEnabled.value = false;
    }
  }

  static int lockSecondsLeft() {
    var left = _lockUntil - DateTime.now().millisecondsSinceEpoch;
    if (left > 3600000) left = 3600000;
    return left <= 0 ? 0 : (left / 1000).ceil();
  }

  static String errorMessage() {
    final s = lockSecondsLeft();
    if (s <= 0) return 'Incorrect PIN. Try again.';
    if (s >= 60) {
      return 'Too many attempts. Try again in ${(s / 60).ceil()} min.';
    }
    return 'Too many attempts. Try again in ${s}s.';
  }

  static int _lockMillisFor(int fails) {
    if (fails < 5) return 0;
    if (fails == 5) return 30 * 1000;
    if (fails == 6) return 60 * 1000;
    if (fails == 7) return 5 * 60 * 1000;
    if (fails == 8) return 15 * 60 * 1000;
    return 60 * 60 * 1000;
  }

  static Future<void> _persistFails() async {
    try {
      await _storage.write(key: _kFails, value: '$_fails');
      await _storage.write(key: _kLockUntil, value: '$_lockUntil');
    } catch (_) {}
  }

  static bool verify(String pin) {
    if (_pin == null) return false;
    if (lockSecondsLeft() > 0) return false;
    if (_check(pin)) {
      if (_legacy || !_pin!.startsWith('v3\$')) {
        final made = _make(pin);
        _pin = made;
        pinLength = pin.length;
        _storage.write(key: _kPin, value: made).catchError((_) {});
        _storage.write(key: _kLen, value: '${pin.length}').catchError((_) {});
      }
      if (_fails != 0 || _lockUntil != 0) {
        _fails = 0;
        _lockUntil = 0;
        _persistFails();
      }
      return true;
    }
    _fails++;
    final ms = _lockMillisFor(_fails);
    _lockUntil = ms == 0 ? 0 : DateTime.now().millisecondsSinceEpoch + ms;
    _persistFails();
    return false;
  }

  static Future<bool> setPin(String pin) async {
    try {
      final made = _make(pin);
      await _storage.write(key: _kPin, value: made);
      await _storage.write(key: _kLen, value: '${pin.length}');
      _pin = made;
      pinLength = pin.length;
      _fails = 0;
      _lockUntil = 0;
      _persistFails();
      enabled.value = true;
      return true;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> disable() async {
    try {
      await _storage.delete(key: _kPin);
      await _storage.delete(key: _kLen);
      await _storage.delete(key: _kBio);
      await _storage.delete(key: _kFace);
      await _storage.delete(key: _kFails);
      await _storage.delete(key: _kLockUntil);
      _fails = 0;
      _lockUntil = 0;
      _pin = null;
      pinLength = newPinLength;
      enabled.value = false;
      biometricEnabled.value = false;
      faceIdEnabled.value = false;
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

  static String? lastBioError;

  static Future<bool> authenticateBiometric(String reason) async {
    lastBioError = null;
    try {
      final ok = await _auth.authenticate(
        localizedReason: reason,
        options: const AuthenticationOptions(
          biometricOnly: true,
          stickyAuth: true,
          useErrorDialogs: false,
        ),
      );
      if (!ok) lastBioError = 'cancelled';
      return ok;
    } on PlatformException catch (e) {
      lastBioError = e.code;
      return false;
    } catch (_) {
      lastBioError = 'error';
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

  static Future<void> setFaceId(bool on) async {
    try {
      if (on) {
        await _storage.write(key: _kFace, value: '1');
      } else {
        await _storage.delete(key: _kFace);
      }
      faceIdEnabled.value = on;
    } catch (_) {}
  }
}
