import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/weather_model.dart';
import '../repositories/weather_repository.dart';
import '../services/weather_service.dart';

final Provider<WeatherService> weatherServiceProvider =
    Provider<WeatherService>(
  (Ref ref) => WeatherService(),
);

final Provider<WeatherRepository> weatherRepositoryProvider =
    Provider<WeatherRepository>(
  (Ref ref) => WeatherRepository(ref.watch(weatherServiceProvider)),
);

final StateNotifierProvider<WeatherProvider, WeatherState> weatherProvider =
    StateNotifierProvider<WeatherProvider, WeatherState>(
  (Ref ref) => WeatherProvider(ref.watch(weatherRepositoryProvider)),
);

class WeatherState {
  const WeatherState({
    this.isLoading = false,
    this.activeFarmId,
    this.weather,
    this.errorMessage,
  });

  final bool isLoading;
  final int? activeFarmId;
  final WeatherModel? weather;
  final String? errorMessage;

  WeatherState copyWith({
    bool? isLoading,
    int? activeFarmId,
    WeatherModel? weather,
    String? errorMessage,
    bool clearError = false,
    bool clearWeather = false,
  }) {
    return WeatherState(
      isLoading: isLoading ?? this.isLoading,
      activeFarmId: activeFarmId ?? this.activeFarmId,
      weather: clearWeather ? null : weather ?? this.weather,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}

class WeatherProvider extends StateNotifier<WeatherState> {
  WeatherProvider(this._weatherRepository) : super(const WeatherState());

  final WeatherRepository _weatherRepository;

  Future<void> loadForFarm(int farmId) async {
    state = state.copyWith(
      isLoading: true,
      activeFarmId: farmId,
      clearError: true,
      clearWeather: state.activeFarmId != farmId,
    );

    try {
      final WeatherModel weather =
          await _weatherRepository.findByFarmId(farmId);
      state = state.copyWith(isLoading: false, weather: weather);
    } on DioException catch (error) {
      if (error.response?.statusCode == 404) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: 'Aucune meteo enregistree. Cliquez sur Actualiser.',
        );
        return;
      }

      state = state.copyWith(
        isLoading: false,
        errorMessage: _messageFromDio(error),
      );
    } on Object catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Impossible de charger la meteo.',
      );
    }
  }

  Future<void> refresh(int farmId) async {
    state = state.copyWith(
      isLoading: true,
      activeFarmId: farmId,
      clearError: true,
      clearWeather: state.activeFarmId != farmId,
    );

    try {
      final WeatherModel weather = await _weatherRepository.refresh(farmId);
      state = state.copyWith(isLoading: false, weather: weather);
    } on DioException catch (error) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: _messageFromDio(error),
      );
    } on Object catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Impossible d actualiser la meteo.',
      );
    }
  }

  String _messageFromDio(DioException error) {
    final int? statusCode = error.response?.statusCode;

    if (statusCode == 401 || statusCode == 403) {
      return 'Acces meteo refuse par le backend. Relancez le backend puis actualisez.';
    }

    if (statusCode == 404) {
      return 'Aucune meteo enregistree pour cette exploitation.';
    }

    if (statusCode == 503) {
      return 'Service meteo indisponible. Verifiez la cle OpenWeatherMap et les coordonnees de l exploitation.';
    }

    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.connectionError) {
      return 'Impossible de joindre le serveur.';
    }

    return 'Une erreur meteo est survenue.';
  }
}
