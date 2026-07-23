import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/farm_map_marker.dart';
import '../models/weather_model.dart';
import '../repositories/field_repository.dart';
import '../repositories/map_repository.dart';
import '../repositories/weather_repository.dart';
import '../services/map_service.dart';
import 'field_provider.dart';
import 'weather_provider.dart';

final Provider<MapService> mapServiceProvider = Provider<MapService>(
  (Ref ref) => MapService(),
);

final Provider<MapRepository> mapRepositoryProvider =
    Provider<MapRepository>(
  (Ref ref) => MapRepository(ref.watch(mapServiceProvider)),
);

final StateNotifierProvider<MapProvider, MapState> mapProvider =
    StateNotifierProvider<MapProvider, MapState>(
  (Ref ref) => MapProvider(
    mapRepository: ref.watch(mapRepositoryProvider),
    fieldRepository: ref.watch(fieldRepositoryProvider),
    weatherRepository: ref.watch(weatherRepositoryProvider),
  ),
);

class MapState {
  const MapState({
    this.isLoading = false,
    this.isLoadingDetails = false,
    this.farms = const <FarmMapMarker>[],
    this.selectedFarm,
    this.selectedFarmWeather,
    this.selectedFarmFieldCount = 0,
    this.errorMessage,
    this.detailsErrorMessage,
  });

  final bool isLoading;
  final bool isLoadingDetails;
  final List<FarmMapMarker> farms;
  final FarmMapMarker? selectedFarm;
  final WeatherModel? selectedFarmWeather;
  final int selectedFarmFieldCount;
  final String? errorMessage;
  final String? detailsErrorMessage;

  MapState copyWith({
    bool? isLoading,
    bool? isLoadingDetails,
    List<FarmMapMarker>? farms,
    FarmMapMarker? selectedFarm,
    WeatherModel? selectedFarmWeather,
    int? selectedFarmFieldCount,
    String? errorMessage,
    String? detailsErrorMessage,
    bool clearError = false,
    bool clearDetails = false,
    bool clearWeather = false,
    bool clearDetailsError = false,
  }) {
    return MapState(
      isLoading: isLoading ?? this.isLoading,
      isLoadingDetails: isLoadingDetails ?? this.isLoadingDetails,
      farms: farms ?? this.farms,
      selectedFarm: clearDetails ? null : selectedFarm ?? this.selectedFarm,
      selectedFarmWeather: clearDetails || clearWeather
          ? null
          : selectedFarmWeather ?? this.selectedFarmWeather,
      selectedFarmFieldCount:
          clearDetails ? 0 : selectedFarmFieldCount ?? this.selectedFarmFieldCount,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      detailsErrorMessage: clearDetails || clearDetailsError
          ? null
          : detailsErrorMessage ?? this.detailsErrorMessage,
    );
  }
}

class MapProvider extends StateNotifier<MapState> {
  MapProvider({
    required MapRepository mapRepository,
    required FieldRepository fieldRepository,
    required WeatherRepository weatherRepository,
  })  : _mapRepository = mapRepository,
        _fieldRepository = fieldRepository,
        _weatherRepository = weatherRepository,
        super(const MapState());

  final MapRepository _mapRepository;
  final FieldRepository _fieldRepository;
  final WeatherRepository _weatherRepository;

  Future<void> loadMap() async {
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final List<FarmMapMarker> farms = await _mapRepository.findAll();
      state = state.copyWith(isLoading: false, farms: farms);
    } on DioException catch (error) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: _messageFromDio(error),
      );
    } on Object catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Impossible de charger la carte.',
      );
    }
  }

  Future<void> selectFarm(FarmMapMarker farm) async {
    state = state.copyWith(
      isLoadingDetails: true,
      selectedFarm: farm,
      selectedFarmFieldCount: 0,
      clearWeather: true,
      clearDetailsError: true,
    );

    WeatherModel? weather;
    int fieldCount = 0;
    final List<String> detailErrors = <String>[];

    try {
      fieldCount = (await _fieldRepository.findByFarmId(farm.id)).length;
    } on DioException catch (error) {
      detailErrors.add(_messageFromDio(error));
    } on Object catch (_) {
      detailErrors.add('Parcelles indisponibles.');
    }

    try {
      weather = await _weatherRepository.findByFarmId(farm.id);
    } on DioException catch (error) {
      detailErrors.add(_messageFromDio(error));
    } on Object catch (_) {
      detailErrors.add('Meteo indisponible.');
    }

    state = state.copyWith(
      isLoadingDetails: false,
      selectedFarmWeather: weather,
      selectedFarmFieldCount: fieldCount,
      detailsErrorMessage:
          detailErrors.isEmpty ? null : detailErrors.toSet().join(' '),
    );
  }

  String _messageFromDio(DioException error) {
    final int? statusCode = error.response?.statusCode;

    if (statusCode == 401 || statusCode == 403) {
      return 'Session expiree. Veuillez vous reconnecter.';
    }

    if (statusCode == 404) {
      return 'Donnees de carte introuvables.';
    }

    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.connectionError) {
      return 'Impossible de joindre le serveur.';
    }

    return 'Une erreur est survenue.';
  }
}
