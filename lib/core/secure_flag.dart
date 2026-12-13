import 'package:flutter/services.dart';

class SecureFlag {
  static const MethodChannel _c = MethodChannel('vortx/secure');

  static Future<void> set(bool on) async {
    try {
      await _c.invokeMethod<void>('setSecure', {'on': on});
    } catch (_) {}
  }
}
