import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../config/api_config.dart';
import '../models/dashboard_summary_model.dart';
import '../utils/auth_token_storage.dart';

class DashboardService {
  DashboardService({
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

  Future<DashboardSummaryModel> summary({int? farmId}) async {
    final Response<dynamic> response = await _dio.get<dynamic>(
      '/api/dashboard/summary',
      queryParameters: <String, dynamic>{
        if (farmId != null) 'farmId': farmId,
      },
      options: await _authOptions(),
    );

    if (response.data is Map<String, dynamic>) {
      return DashboardSummaryModel.fromJson(
        response.data as Map<String, dynamic>,
      );
    }

    if (response.data is Map) {
      return DashboardSummaryModel.fromJson(
        Map<String, dynamic>.from(response.data as Map),
      );
    }

    throw const FormatException('Invalid dashboard summary response');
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
