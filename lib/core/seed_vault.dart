import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SeedVault {
  SeedVault._();

  static const FlutterSecureStorage _storage = FlutterSecureStorage();
  static const String _kSeed = 'magpie_seed_phrase_v1';
  static const String _kPass = 'magpie_seed_password_v1';

  static Future<List<String>?> load() async {
    try {
      final seed = await _storage.read(key: _kSeed) ?? '';
      final pass = await _storage.read(key: _kPass) ?? '';
      return [seed, pass];
    } catch (_) {
      return null;
    }
  }

  static Future<bool> save(String seed, String password) async {
    try {
      await _storage.write(key: _kSeed, value: seed);
      await _storage.write(key: _kPass, value: password);
      return true;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> clear() async {
    try {
      await _storage.delete(key: _kSeed);
      await _storage.delete(key: _kPass);
      return true;
    } catch (_) {
      return false;
    }
  }
}
