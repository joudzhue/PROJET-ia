import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../config/api_config.dart';
import '../models/weather_forecast_model.dart';
import '../models/weather_model.dart';
import '../utils/auth_token_storage.dart';

class WeatherService {
  WeatherService({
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

  Future<WeatherModel> findByFarmId(int farmId) async {
    final Response<dynamic> response = await _dio.get<dynamic>(
      '/api/farms/$farmId/weather',
      options: await _authOptions(),
    );

    return _parseWeather(response.data);
  }

  Future<WeatherModel> refresh(int farmId) async {
    final Response<dynamic> response = await _dio.post<dynamic>(
      '/api/farms/$farmId/weather/refresh',
      data: <String, dynamic>{},
      options: await _authOptions(),
    );

    return _parseWeather(response.data);
  }

  Future<List<WeatherForecastModel>> forecast(int farmId) async {
    final Response<dynamic> response = await _dio.get<dynamic>(
      '/api/farms/$farmId/weather/forecast',
      options: await _authOptions(),
    );

    return _parseForecast(response.data);
  }

  Future<Options> _authOptions() async {
    final String? token = await _tokenStorage.readToken();

    return Options(
      headers: <String, dynamic>{
        if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
      },
    );
  }

  WeatherModel _parseWeather(dynamic data) {
    if (data is Map<String, dynamic>) {
      return WeatherModel.fromJson(data);
    }

    if (data is Map) {
      return WeatherModel.fromJson(Map<String, dynamic>.from(data));
    }

    throw const FormatException('Invalid weather response');
  }

  List<WeatherForecastModel> _parseForecast(dynamic data) {
    if (data is List) {
      return data.map((dynamic item) {
        if (item is Map<String, dynamic>) {
          return WeatherForecastModel.fromJson(item);
        }

        if (item is Map) {
          return WeatherForecastModel.fromJson(Map<String, dynamic>.from(item));
        }

        throw const FormatException('Invalid weather forecast item');
      }).toList();
    }

    throw const FormatException('Invalid weather forecast response');
  }
}
