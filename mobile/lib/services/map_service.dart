import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../config/api_config.dart';
import '../models/farm_map_marker.dart';
import '../utils/auth_token_storage.dart';

class MapService {
  MapService({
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

  Future<List<FarmMapMarker>> findAll() async {
    final Response<dynamic> response = await _dio.get<dynamic>(
      '/api/farms/map',
      options: await _authOptions(),
    );

    final dynamic data = response.data;
    if (data is! List) {
      return <FarmMapMarker>[];
    }

    return data
        .map(
          (dynamic item) => FarmMapMarker.fromJson(
            Map<String, dynamic>.from(item as Map),
          ),
        )
        .toList();
  }

  Future<Options> _authOptions() async {
    final String? token = await _tokenStorage.readToken();

    return Options(
      headers: <String, dynamic>{
        if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
      },
    );
  }
}
