import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../config/api_config.dart';
import '../models/auth_request.dart';
import '../models/auth_response.dart';
import '../models/register_request.dart';
import '../models/user_model.dart';
import '../utils/auth_token_storage.dart';

class AuthService {
  AuthService({
    Dio? dio,
    FlutterSecureStorage? secureStorage,
  })  : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: ApiConfig.baseUrl,
                connectTimeout: const Duration(seconds: 15),
                receiveTimeout: const Duration(seconds: 15),
                headers: <String, dynamic>{
                  'Content-Type': 'application/json',
                  'Accept': 'application/json',
                },
              ),
            ),
        _tokenStorage = AuthTokenStorage(
          secureStorage: secureStorage ?? const FlutterSecureStorage(),
        );

  final Dio _dio;
  final AuthTokenStorage _tokenStorage;

  Future<AuthResponse> login(AuthRequest request) async {
    final Response<dynamic> response = await _dio.post<dynamic>(
      '/api/auth/login',
      data: request.toJson(),
    );
    final AuthResponse authResponse = _parseAuthResponse(response.data);
    await saveToken(authResponse.token);
    return authResponse;
  }

  Future<AuthResponse> register(RegisterRequest request) async {
    final Response<dynamic> response = await _dio.post<dynamic>(
      '/api/auth/register',
      data: request.toJson(),
    );
    final AuthResponse authResponse = _parseAuthResponse(response.data);
    await saveToken(authResponse.token);
    return authResponse;
  }

  Future<void> saveToken(String token) async {
    await _tokenStorage.saveToken(token);
  }

  Future<String?> getToken() {
    return _tokenStorage.readToken();
  }

  Future<UserModel> me() async {
    final String? token = await getToken();
    final Response<dynamic> response = await _dio.get<dynamic>(
      '/api/users/me',
      options: Options(
        headers: <String, dynamic>{
          if (token != null && token.isNotEmpty)
            'Authorization': 'Bearer $token',
        },
      ),
    );

    final dynamic data = response.data;
    if (data is Map<String, dynamic>) {
      return UserModel.fromJson(data);
    }

    if (data is Map) {
      return UserModel.fromJson(Map<String, dynamic>.from(data));
    }

    throw const FormatException('Invalid user response');
  }

  Future<UserModel> updateMe(UserModel user) async {
    final String? token = await getToken();
    final Response<dynamic> response = await _dio.put<dynamic>(
      '/api/users/me',
      data: user.toProfileJson(),
      options: Options(
        headers: <String, dynamic>{
          if (token != null && token.isNotEmpty)
            'Authorization': 'Bearer $token',
        },
      ),
    );

    final dynamic data = response.data;
    if (data is Map<String, dynamic>) {
      return UserModel.fromJson(data);
    }

    if (data is Map) {
      return UserModel.fromJson(Map<String, dynamic>.from(data));
    }

    throw const FormatException('Invalid user response');
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final String? token = await getToken();
    await _dio.put<dynamic>(
      '/api/users/me/password',
      data: <String, dynamic>{
        'currentPassword': currentPassword,
        'newPassword': newPassword,
      },
      options: Options(
        headers: <String, dynamic>{
          if (token != null && token.isNotEmpty)
            'Authorization': 'Bearer $token',
        },
      ),
    );
  }

  Future<void> clearToken() async {
    await _tokenStorage.clearToken();
  }

  AuthResponse _parseAuthResponse(dynamic data) {
    if (data is Map<String, dynamic>) {
      return AuthResponse.fromJson(data);
    }

    if (data is Map) {
      return AuthResponse.fromJson(Map<String, dynamic>.from(data));
    }

    throw const FormatException('Invalid authentication response');
  }
}
