import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../config/api_config.dart';
import '../models/farm_model.dart';
import '../utils/auth_token_storage.dart';

class FarmService {
  FarmService({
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

  Future<List<FarmModel>> findAll() async {
    final Response<dynamic> response = await _dio.get<dynamic>(
      '/api/farms',
      options: await _authOptions(),
    );

    final dynamic data = response.data;
    if (data is List) {
      return data
          .map((dynamic item) => FarmModel.fromJson(Map<String, dynamic>.from(item as Map)))
          .toList();
    }

    return <FarmModel>[];
  }

  Future<FarmModel> findById(int id) async {
    final Response<dynamic> response = await _dio.get<dynamic>(
      '/api/farms/$id',
      options: await _authOptions(),
    );

    return _parseFarm(response.data);
  }

  Future<FarmModel> create(FarmModel farm) async {
    final Response<dynamic> response = await _dio.post<dynamic>(
      '/api/farms',
      data: farm.toRequestJson(),
      options: await _authOptions(),
    );

    return _parseFarm(response.data);
  }

  Future<FarmModel> update(FarmModel farm) async {
    final Response<dynamic> response = await _dio.put<dynamic>(
      '/api/farms/${farm.id}',
      data: farm.toRequestJson(),
      options: await _authOptions(),
    );

    return _parseFarm(response.data);
  }

  Future<void> delete(int id) async {
    await _dio.delete<dynamic>(
      '/api/farms/$id',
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

  FarmModel _parseFarm(dynamic data) {
    if (data is Map<String, dynamic>) {
      return FarmModel.fromJson(data);
    }

    if (data is Map) {
      return FarmModel.fromJson(Map<String, dynamic>.from(data));
    }

    throw const FormatException('Invalid farm response');
  }
}
