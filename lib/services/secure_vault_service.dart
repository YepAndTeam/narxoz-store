import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureVaultService {
  static const String vipTokenKey = 'narxoz_vip_jwt_token';

  final FlutterSecureStorage _storage;

  const SecureVaultService({
    FlutterSecureStorage storage = const FlutterSecureStorage(),
  }) : _storage = storage;

  Future<String?> readVipToken() async {
    try {
      return await _storage.read(key: vipTokenKey);
    } catch (_) {
      return null;
    }
  }

  Future<void> writeVipToken(String token) async {
    await _storage.write(key: vipTokenKey, value: token);
  }

  Future<void> deleteVipToken() async {
    await _storage.delete(key: vipTokenKey);
  }
}
