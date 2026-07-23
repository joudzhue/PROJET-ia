import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/weather_forecast_model.dart';
import '../repositories/weather_repository.dart';
import 'weather_provider.dart';

final StateNotifierProvider<WeatherForecastProvider, WeatherForecastState>
    weatherForecastProvider =
    StateNotifierProvider<WeatherForecastProvider, WeatherForecastState>(
  (Ref ref) => WeatherForecastProvider(ref.watch(weatherRepositoryProvider)),
);

class WeatherForecastState {
  const WeatherForecastState({
    this.isLoading = false,
    this.forecasts = const <WeatherForecastModel>[],
    this.errorMessage,
  });

  final bool isLoading;
  final List<WeatherForecastModel> forecasts;
  final String? errorMessage;

  WeatherForecastState copyWith({
    bool? isLoading,
    List<WeatherForecastModel>? forecasts,
    String? errorMessage,
    bool clearError = false,
  }) {
    return WeatherForecastState(
      isLoading: isLoading ?? this.isLoading,
      forecasts: forecasts ?? this.forecasts,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}

class WeatherForecastProvider extends StateNotifier<WeatherForecastState> {
  WeatherForecastProvider(this._weatherRepository)
      : super(const WeatherForecastState());

  final WeatherRepository _weatherRepository;

  Future<void> load(int farmId) async {
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final List<WeatherForecastModel> forecasts =
          await _weatherRepository.forecast(farmId);
      state = state.copyWith(isLoading: false, forecasts: forecasts);
    } on DioException catch (error) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: _messageFromDio(error),
      );
    } on Object catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Impossible de charger les previsions.',
      );
    }
  }

  String _messageFromDio(DioException error) {
    final int? statusCode = error.response?.statusCode;

    if (statusCode == 401 || statusCode == 403) {
      return 'Acces refuse aux previsions meteo.';
    }

    if (statusCode == 503) {
      return 'Previsions indisponibles. Verifiez la cle OpenWeatherMap et les coordonnees.';
    }

    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.connectionError) {
      return 'Impossible de joindre le serveur.';
    }

    return 'Une erreur meteo est survenue.';
  }
}
