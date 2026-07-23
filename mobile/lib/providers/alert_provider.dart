import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/alert_model.dart';
import '../repositories/alert_repository.dart';
import '../services/alert_service.dart';

final Provider<AlertService> alertServiceProvider = Provider<AlertService>(
  (Ref ref) => AlertService(),
);

final Provider<AlertRepository> alertRepositoryProvider =
    Provider<AlertRepository>(
  (Ref ref) => AlertRepository(ref.watch(alertServiceProvider)),
);

final StateNotifierProvider<AlertProvider, AlertState> alertProvider =
    StateNotifierProvider<AlertProvider, AlertState>(
  (Ref ref) => AlertProvider(ref.watch(alertRepositoryProvider)),
);

class AlertState {
  const AlertState({
    this.isLoading = false,
    this.alerts = const <AlertModel>[],
    this.errorMessage,
  });

  final bool isLoading;
  final List<AlertModel> alerts;
  final String? errorMessage;

  int get unreadCount =>
      alerts.where((AlertModel alert) => !alert.isRead).length;

  AlertState copyWith({
    bool? isLoading,
    List<AlertModel>? alerts,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AlertState(
      isLoading: isLoading ?? this.isLoading,
      alerts: alerts ?? this.alerts,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}

class AlertProvider extends StateNotifier<AlertState> {
  AlertProvider(this._alertRepository) : super(const AlertState());

  final AlertRepository _alertRepository;

  Future<void> loadAlerts() async {
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final List<AlertModel> alerts = await _alertRepository.findAll();
      state = state.copyWith(isLoading: false, alerts: alerts);
    } on DioException catch (error) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: _messageFromDio(error),
      );
    } on Object catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Impossible de charger les alertes.',
      );
    }
  }

  Future<void> loadUnread() async {
    try {
      final List<AlertModel> alerts = await _alertRepository.findUnread();
      state = state.copyWith(alerts: alerts, clearError: true);
    } on Object catch (_) {
      // The badge should not block the dashboard if alerts are unavailable.
    }
  }

  Future<void> markAsRead(int id) async {
    try {
      final AlertModel updatedAlert = await _alertRepository.markAsRead(id);
      state = state.copyWith(
        alerts: state.alerts.map((AlertModel alert) {
          return alert.id == id ? updatedAlert : alert;
        }).toList(),
        clearError: true,
      );
    } on DioException catch (error) {
      state = state.copyWith(errorMessage: _messageFromDio(error));
    }
  }

  Future<void> markAllAsRead() async {
    try {
      await _alertRepository.markAllAsRead();
      state = state.copyWith(
        alerts: state.alerts
            .map((AlertModel alert) => alert.copyWith(isRead: true))
            .toList(),
        clearError: true,
      );
    } on DioException catch (error) {
      state = state.copyWith(errorMessage: _messageFromDio(error));
    }
  }

  Future<void> deleteAlert(int id) async {
    try {
      await _alertRepository.delete(id);
      state = state.copyWith(
        alerts: state.alerts.where((AlertModel alert) => alert.id != id).toList(),
        clearError: true,
      );
    } on DioException catch (error) {
      state = state.copyWith(errorMessage: _messageFromDio(error));
    }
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
