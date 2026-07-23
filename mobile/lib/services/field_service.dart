import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../config/api_config.dart';
import '../models/field_model.dart';
import '../utils/auth_token_storage.dart';

class FieldService {
  FieldService({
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

  Future<List<FieldModel>> findAll() async {
    final Response<dynamic> response = await _dio.get<dynamic>(
      '/api/fields',
      options: await _authOptions(),
    );

    return _parseFields(response.data);
  }

  Future<List<FieldModel>> findByFarmId(int farmId) async {
    final Response<dynamic> response = await _dio.get<dynamic>(
      '/api/farms/$farmId/fields',
      options: await _authOptions(),
    );

    return _parseFields(response.data);
  }

  Future<FieldModel> create({
    required int farmId,
    required FieldModel field,
  }) async {
    final Response<dynamic> response = await _dio.post<dynamic>(
      '/api/farms/$farmId/fields',
      data: field.toRequestJson(),
      options: await _authOptions(),
    );

    return _parseField(response.data);
  }

  Future<FieldModel> update(FieldModel field) async {
    final Response<dynamic> response = await _dio.put<dynamic>(
      '/api/fields/${field.id}',
      data: field.toRequestJson(),
      options: await _authOptions(),
    );

    return _parseField(response.data);
  }

  Future<void> delete(int id) async {
    await _dio.delete<dynamic>(
      '/api/fields/$id',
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

  List<FieldModel> _parseFields(dynamic data) {
    if (data is! List) {
      return <FieldModel>[];
    }

    return data
        .map(
          (dynamic item) => FieldModel.fromJson(
            Map<String, dynamic>.from(item as Map),
          ),
        )
        .toList();
  }

  FieldModel _parseField(dynamic data) {
    if (data is Map<String, dynamic>) {
      return FieldModel.fromJson(data);
    }

    if (data is Map) {
      return FieldModel.fromJson(Map<String, dynamic>.from(data));
    }

    throw const FormatException('Invalid field response');
  }
}
