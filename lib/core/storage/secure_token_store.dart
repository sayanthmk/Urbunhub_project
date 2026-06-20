import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:injectable/injectable.dart';

@lazySingleton
class SecureTokenStore {
  SecureTokenStore() : _storage = const FlutterSecureStorage();

  static const _tokenKey = 'auth_token';
  static const _demoToken = 'demo-bearer-token';

  final FlutterSecureStorage _storage;

  Future<String> read() async {
    var token = await _storage.read(key: _tokenKey);
    if (token == null) {
      token = _demoToken;
      await _storage.write(key: _tokenKey, value: token);
    }
    return token;
  }
}
