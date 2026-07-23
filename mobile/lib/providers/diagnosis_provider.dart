import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/diagnosis_model.dart';
import '../repositories/diagnosis_repository.dart';
import '../services/diagnosis_service.dart';

final Provider<DiagnosisService> diagnosisServiceProvider =
    Provider<DiagnosisService>(
  (Ref ref) => DiagnosisService(),
);

final Provider<DiagnosisRepository> diagnosisRepositoryProvider =
    Provider<DiagnosisRepository>(
  (Ref ref) => DiagnosisRepository(ref.watch(diagnosisServiceProvider)),
);

final StateNotifierProvider<DiagnosisProvider, DiagnosisState>
    diagnosisProvider =
    StateNotifierProvider<DiagnosisProvider, DiagnosisState>(
  (Ref ref) => DiagnosisProvider(ref.watch(diagnosisRepositoryProvider)),
);

class DiagnosisState {
  const DiagnosisState({
    this.isLoading = false,
    this.history = const <DiagnosisModel>[],
    this.result,
    this.errorMessage,
  });

  final bool isLoading;
  final List<DiagnosisModel> history;
  final DiagnosisModel? result;
  final String? errorMessage;

  DiagnosisState copyWith({
    bool? isLoading,
    List<DiagnosisModel>? history,
    DiagnosisModel? result,
    String? errorMessage,
    bool clearError = false,
    bool clearResult = false,
  }) {
    return DiagnosisState(
      isLoading: isLoading ?? this.isLoading,
      history: history ?? this.history,
      result: clearResult ? null : result ?? this.result,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}

class DiagnosisProvider extends StateNotifier<DiagnosisState> {
  DiagnosisProvider(this._diagnosisRepository) : super(const DiagnosisState());

  final DiagnosisRepository _diagnosisRepository;

  Future<void> loadHistory() async {
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final List<DiagnosisModel> history = await _diagnosisRepository.findAll();
      state = state.copyWith(isLoading: false, history: history);
    } on DioException catch (error) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: _messageFromDio(error),
      );
    } on Object catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Impossible de charger l historique.',
      );
    }
  }

  Future<DiagnosisModel?> analyze({
    required int fieldId,
    required String imagePath,
    Uint8List? imageBytes,
    String? fileName,
  }) async {
    state = state.copyWith(
      isLoading: true,
      clearError: true,
      clearResult: true,
    );

    try {
      final DiagnosisModel result = await _diagnosisRepository.analyze(
        fieldId: fieldId,
        imagePath: imagePath,
        imageBytes: imageBytes,
        fileName: fileName,
      );
      state = state.copyWith(
        isLoading: false,
        result: result,
        history: <DiagnosisModel>[result, ...state.history],
      );
      return result;
    } on DioException catch (error) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: _messageFromDio(error),
      );
      return null;
    } on Object catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Impossible d analyser l image.',
      );
      return null;
    }
  }

  String _messageFromDio(DioException error) {
    final int? statusCode = error.response?.statusCode;

    if (statusCode == 401 || statusCode == 403) {
      return 'Analyse refusee par le backend. Reconnectez-vous puis verifiez que le backend a ete redemarre.';
    }

    if (statusCode == 404) {
      return 'Parcelle introuvable.';
    }

    if (statusCode == 503) {
      return 'Le service IA est indisponible.';
    }

    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.connectionError) {
      return 'Impossible de joindre le serveur.';
    }

    return 'Une erreur est survenue.';
  }
}
