import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../config/api_config.dart';
import '../utils/auth_token_storage.dart';

class ReportService {
  ReportService({
    Dio? dio,
    FlutterSecureStorage? secureStorage,
  })  : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: ApiConfig.baseUrl,
                connectTimeout: const Duration(seconds: 20),
                receiveTimeout: const Duration(seconds: 30),
              ),
            ),
        _tokenStorage = AuthTokenStorage(
          secureStorage: secureStorage ?? const FlutterSecureStorage(),
        );

  final Dio _dio;
  final AuthTokenStorage _tokenStorage;

  Future<Uint8List> diagnosisReport(int diagnosisId) {
    return _download('/api/diagnoses/$diagnosisId/report.pdf');
  }

  Future<Uint8List> fieldReport(int fieldId) {
    return _download('/api/fields/$fieldId/report.pdf');
  }

  Future<Uint8List> _download(String path) async {
    final String? token = await _tokenStorage.readToken();
    final Response<List<int>> response = await _dio.get<List<int>>(
      path,
      options: Options(
        responseType: ResponseType.bytes,
        headers: <String, dynamic>{
          if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
          'Accept': 'application/pdf',
        },
      ),
    );

    return Uint8List.fromList(response.data ?? <int>[]);
  }
}
