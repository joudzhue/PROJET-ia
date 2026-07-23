import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/farm_model.dart';
import '../repositories/farm_repository.dart';
import '../services/farm_service.dart';

final Provider<FarmService> farmServiceProvider = Provider<FarmService>(
  (Ref ref) => FarmService(),
);

final Provider<FarmRepository> farmRepositoryProvider =
    Provider<FarmRepository>(
  (Ref ref) => FarmRepository(ref.watch(farmServiceProvider)),
);

final StateNotifierProvider<FarmProvider, FarmState> farmProvider =
    StateNotifierProvider<FarmProvider, FarmState>(
  (Ref ref) => FarmProvider(ref.watch(farmRepositoryProvider)),
);

class FarmState {
  const FarmState({
    this.isLoading = false,
    this.farms = const <FarmModel>[],
    this.errorMessage,
  });

  final bool isLoading;
  final List<FarmModel> farms;
  final String? errorMessage;

  FarmState copyWith({
    bool? isLoading,
    List<FarmModel>? farms,
    String? errorMessage,
    bool clearError = false,
  }) {
    return FarmState(
      isLoading: isLoading ?? this.isLoading,
      farms: farms ?? this.farms,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}

class FarmProvider extends StateNotifier<FarmState> {
  FarmProvider(this._farmRepository) : super(const FarmState());

  final FarmRepository _farmRepository;

  Future<void> loadFarms() async {
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final List<FarmModel> farms = await _farmRepository.findAll();
      state = state.copyWith(isLoading: false, farms: farms);
    } on DioException catch (error) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: _messageFromDio(error),
      );
    } on Object catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Impossible de charger les exploitations.',
      );
    }
  }

  Future<bool> createFarm(FarmModel farm) async {
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final FarmModel createdFarm = await _farmRepository.create(farm);
      state = state.copyWith(
        isLoading: false,
        farms: <FarmModel>[...state.farms, createdFarm],
      );
      return true;
    } on DioException catch (error) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: _messageFromDio(error),
      );
      return false;
    } on Object catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Impossible de creer l exploitation.',
      );
      return false;
    }
  }

  Future<FarmModel?> loadFarmById(int id) async {
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final FarmModel farm = await _farmRepository.findById(id);
      final bool exists =
          state.farms.any((FarmModel item) => item.id == farm.id);
      state = state.copyWith(
        isLoading: false,
        farms: exists
            ? state.farms
                .map((FarmModel item) => item.id == farm.id ? farm : item)
                .toList()
            : <FarmModel>[...state.farms, farm],
      );
      return farm;
    } on DioException catch (error) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: _messageFromDio(error),
      );
      return null;
    } on Object catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Impossible de charger l exploitation.',
      );
      return null;
    }
  }

  Future<bool> updateFarm(FarmModel farm) async {
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final FarmModel updatedFarm = await _farmRepository.update(farm);
      state = state.copyWith(
        isLoading: false,
        farms: state.farms
            .map((FarmModel item) => item.id == updatedFarm.id ? updatedFarm : item)
            .toList(),
      );
      return true;
    } on DioException catch (error) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: _messageFromDio(error),
      );
      return false;
    } on Object catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Impossible de modifier l exploitation.',
      );
      return false;
    }
  }

  Future<bool> deleteFarm(int id) async {
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      await _farmRepository.delete(id);
      state = state.copyWith(
        isLoading: false,
        farms: state.farms.where((FarmModel farm) => farm.id != id).toList(),
      );
      return true;
    } on DioException catch (error) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: _messageFromDio(error),
      );
      return false;
    } on Object catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Impossible de supprimer l exploitation.',
      );
      return false;
    }
  }

  FarmModel? findById(int id) {
    for (final FarmModel farm in state.farms) {
      if (farm.id == id) {
        return farm;
      }
    }

    return null;
  }

  String _messageFromDio(DioException error) {
    final int? statusCode = error.response?.statusCode;

    if (statusCode == 401 || statusCode == 403) {
      return 'Session expiree. Veuillez vous reconnecter.';
    }

    if (statusCode == 404) {
      return 'Exploitation introuvable.';
    }

    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.connectionError) {
      return 'Impossible de joindre le serveur.';
    }

    return 'Une erreur est survenue.';
  }
}
