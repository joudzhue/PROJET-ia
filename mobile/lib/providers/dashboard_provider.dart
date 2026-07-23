import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/dashboard_summary_model.dart';
import '../models/farm_model.dart';
import '../repositories/dashboard_repository.dart';
import '../services/dashboard_service.dart';

final Provider<DashboardService> dashboardServiceProvider =
    Provider<DashboardService>(
  (Ref ref) => DashboardService(),
);

final Provider<DashboardRepository> dashboardRepositoryProvider =
    Provider<DashboardRepository>(
  (Ref ref) => DashboardRepository(ref.watch(dashboardServiceProvider)),
);

final StateNotifierProvider<DashboardProvider, DashboardState>
    dashboardProvider =
    StateNotifierProvider<DashboardProvider, DashboardState>(
  (Ref ref) => DashboardProvider(ref.watch(dashboardRepositoryProvider)),
);

class DashboardState {
  const DashboardState({
    this.isLoading = false,
    this.summary,
    this.errorMessage,
  });

  final bool isLoading;
  final DashboardSummaryModel? summary;
  final String? errorMessage;

  int get farmCount => summary?.farmCount ?? 0;
  int get fieldCount => summary?.fieldCount ?? 0;
  int get diagnosisCount => summary?.diagnosisCount ?? 0;
  double get totalSurfaceHectares => summary?.totalSurfaceHectares ?? 0;
  int get healthyDiagnosisCount => summary?.healthyDiagnosisCount ?? 0;
  int get sickDiagnosisCount => summary?.sickDiagnosisCount ?? 0;
  int get unreadAlertCount => summary?.unreadAlertCount ?? 0;
  List<FarmModel> get farms => summary?.farms ?? const <FarmModel>[];
  int? get selectedWeatherFarmId => summary?.selectedFarmId;

  DashboardState copyWith({
    bool? isLoading,
    DashboardSummaryModel? summary,
    String? errorMessage,
    bool clearError = false,
  }) {
    return DashboardState(
      isLoading: isLoading ?? this.isLoading,
      summary: summary ?? this.summary,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}

class DashboardProvider extends StateNotifier<DashboardState> {
  DashboardProvider(this._dashboardRepository) : super(const DashboardState());

  final DashboardRepository _dashboardRepository;

  Future<void> loadDashboard({int? farmId}) async {
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final DashboardSummaryModel summary =
          await _dashboardRepository.summary(farmId: farmId);
      state = state.copyWith(isLoading: false, summary: summary);
    } on DioException catch (error) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: _messageFromDio(error),
      );
    } on Object catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Impossible de charger le dashboard.',
      );
    }
  }

  Future<void> selectWeatherFarm(int farmId) {
    return loadDashboard(farmId: farmId);
  }

  String _messageFromDio(DioException error) {
    if (error.response?.statusCode == 401 ||
        error.response?.statusCode == 403) {
      return 'Session expiree. Veuillez vous reconnecter.';
    }

    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.connectionError) {
      return 'Impossible de joindre le serveur.';
    }

    return 'Une erreur est survenue.';
  }
}
