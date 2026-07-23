import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../config/api_config.dart';
import '../models/alert_model.dart';
import '../utils/auth_token_storage.dart';

class AlertService {
  AlertService({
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

  Future<List<AlertModel>> findAll() async {
    final Response<dynamic> response = await _dio.get<dynamic>(
      '/api/alerts',
      options: await _authOptions(),
    );

    return _parseAlerts(response.data);
  }

  Future<List<AlertModel>> findUnread() async {
    final Response<dynamic> response = await _dio.get<dynamic>(
      '/api/alerts/unread',
      options: await _authOptions(),
    );

    return _parseAlerts(response.data);
  }

  Future<AlertModel> markAsRead(int id) async {
    final Response<dynamic> response = await _dio.patch<dynamic>(
      '/api/alerts/$id/read',
      options: await _authOptions(),
    );

    return _parseAlert(response.data);
  }

  Future<void> markAllAsRead() async {
    await _dio.patch<dynamic>(
      '/api/alerts/read-all',
      options: await _authOptions(),
    );
  }

  Future<void> delete(int id) async {
    await _dio.delete<dynamic>(
      '/api/alerts/$id',
      options: await _authOptions(),
    );
  }

  Future<Options> _authOptions() async {
    final String? token = await _tokenStorage.readToken();

    return Options(
      headers: <String, dynamic>{
        if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
      },
    );
  }

  List<AlertModel> _parseAlerts(dynamic data) {
    if (data is! List) {
      return <AlertModel>[];
    }

    return data.map((dynamic item) {
      return AlertModel.fromJson(Map<String, dynamic>.from(item as Map));
    }).toList();
  }

  AlertModel _parseAlert(dynamic data) {
    if (data is Map<String, dynamic>) {
      return AlertModel.fromJson(data);
    }

    if (data is Map) {
      return AlertModel.fromJson(Map<String, dynamic>.from(data));
    }

    throw const FormatException('Invalid alert response');
  }
}
