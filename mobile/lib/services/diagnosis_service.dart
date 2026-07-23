import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../config/api_config.dart';
import '../models/diagnosis_model.dart';
import '../utils/auth_token_storage.dart';

class DiagnosisService {
  DiagnosisService({
    Dio? dio,
    FlutterSecureStorage? secureStorage,
  })  : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: ApiConfig.baseUrl,
                connectTimeout: const Duration(seconds: 30),
                receiveTimeout: const Duration(seconds: 30),
                headers: <String, dynamic>{
                  'Accept': 'application/json',
                },
              ),
            ),
        _tokenStorage = AuthTokenStorage(
          secureStorage: secureStorage ?? const FlutterSecureStorage(),
        );

  final Dio _dio;
  final AuthTokenStorage _tokenStorage;

  Future<List<DiagnosisModel>> findAll() async {
    final Response<dynamic> response = await _dio.get<dynamic>(
      '/api/diagnoses',
      options: await _authOptions(),
    );

    final dynamic data = response.data;
    if (data is! List) {
      return <DiagnosisModel>[];
    }

    return data
        .map(
          (dynamic item) => DiagnosisModel.fromJson(
            Map<String, dynamic>.from(item as Map),
          ),
        )
        .toList();
  }

  Future<DiagnosisModel> analyze({
    required int fieldId,
    required String imagePath,
    Uint8List? imageBytes,
    String? fileName,
  }) async {
    final MultipartFile imageFile = kIsWeb && imageBytes != null
        ? MultipartFile.fromBytes(
            imageBytes,
            filename: fileName ?? 'diagnosis-image.jpg',
          )
        : await MultipartFile.fromFile(imagePath);

    final FormData formData = FormData.fromMap(
      <String, dynamic>{
        'image': imageFile,
      },
    );

    final Response<dynamic> response = await _dio.post<dynamic>(
      '/api/fields/$fieldId/diagnoses/analyze',
      data: formData,
      options: await _authOptions(),
    );

    return _parseDiagnosis(response.data);
  }

  Future<Options> _authOptions() async {
    final String? token = await _tokenStorage.readToken();

    return Options(
      headers: <String, dynamic>{
        if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
      },
    );
  }

  DiagnosisModel _parseDiagnosis(dynamic data) {
    if (data is Map<String, dynamic>) {
      return DiagnosisModel.fromJson(data);
    }

    if (data is Map) {
      return DiagnosisModel.fromJson(Map<String, dynamic>.from(data));
    }

    throw const FormatException('Invalid diagnosis response');
  }
}
