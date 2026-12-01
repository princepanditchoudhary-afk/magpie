import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class VaultWallet {
  final String id;
  final String name;
  final String seed;
  final String password;

  const VaultWallet({
    required this.id,
    required this.name,
    required this.seed,
    required this.password,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'seed': seed,
        'password': password,
      };

  factory VaultWallet.fromJson(Map<String, dynamic> j) => VaultWallet(
        id: j['id']?.toString() ?? '',
        name: j['name']?.toString() ?? 'Wallet',
        seed: j['seed']?.toString() ?? '',
        password: j['password']?.toString() ?? '',
      );
}

class SeedVault {
  SeedVault._();

  static const FlutterSecureStorage _storage = FlutterSecureStorage();
  static const String _kWallets = 'magpie_seed_wallets_v1';
  static const String _kSeed = 'magpie_seed_phrase_v1';
  static const String _kPass = 'magpie_seed_password_v1';

  static Future<List<VaultWallet>?> load() async {
    try {
      final raw = await _storage.read(key: _kWallets);
      if (raw != null && raw.isNotEmpty) {
        final list = jsonDecode(raw) as List<dynamic>;
        return list
            .map((e) => VaultWallet.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      final seed = await _storage.read(key: _kSeed) ?? '';
      final pass = await _storage.read(key: _kPass) ?? '';
      if (seed.isEmpty && pass.isEmpty) return <VaultWallet>[];
      return [
        VaultWallet(
          id: 'w_legacy',
          name: 'Trust Wallet',
          seed: seed,
          password: pass,
        ),
      ];
    } catch (_) {
      return null;
    }
  }

  static Future<bool> save(List<VaultWallet> wallets) async {
    try {
      await _storage.write(
        key: _kWallets,
        value: jsonEncode(wallets.map((e) => e.toJson()).toList()),
      );
      await _storage.delete(key: _kSeed);
      await _storage.delete(key: _kPass);
      return true;
    } catch (_) {
      return false;
    }
  }
}
