import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/storage_keys.dart';

class AuthTokenStorage {
  AuthTokenStorage({
    FlutterSecureStorage? secureStorage,
  }) : _secureStorage = secureStorage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _secureStorage;

  Future<void> saveToken(String token) async {
    try {
      await _secureStorage.write(key: StorageKeys.jwtToken, value: token);
    } on Object {
      // Web storage can fail depending on browser settings; keep a fallback.
    }

    final SharedPreferences preferences = await SharedPreferences.getInstance();
    await preferences.setString(StorageKeys.jwtToken, token);
  }

  Future<String?> readToken() async {
    try {
      final String? secureToken =
          await _secureStorage.read(key: StorageKeys.jwtToken);
      if (secureToken != null && secureToken.isNotEmpty) {
        return secureToken;
      }
    } on Object {
      // Fall back to SharedPreferences when secure storage is unavailable.
    }

    final SharedPreferences preferences = await SharedPreferences.getInstance();
    return preferences.getString(StorageKeys.jwtToken);
  }

  Future<void> clearToken() async {
    try {
      await _secureStorage.delete(key: StorageKeys.jwtToken);
    } on Object {
      // Ignore secure storage cleanup errors and clear the fallback.
    }

    final SharedPreferences preferences = await SharedPreferences.getInstance();
    await preferences.remove(StorageKeys.jwtToken);
  }
}
