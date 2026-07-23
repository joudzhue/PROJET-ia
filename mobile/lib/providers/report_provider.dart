import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../repositories/report_repository.dart';
import '../services/report_service.dart';
import '../utils/pdf_report_saver.dart';

final Provider<ReportService> reportServiceProvider = Provider<ReportService>(
  (Ref ref) => ReportService(),
);

final Provider<ReportRepository> reportRepositoryProvider =
    Provider<ReportRepository>(
  (Ref ref) => ReportRepository(ref.watch(reportServiceProvider)),
);

final StateNotifierProvider<ReportProvider, ReportState> reportProvider =
    StateNotifierProvider<ReportProvider, ReportState>(
  (Ref ref) => ReportProvider(ref.watch(reportRepositoryProvider)),
);

class ReportState {
  const ReportState({
    this.isLoading = false,
    this.errorMessage,
  });

  final bool isLoading;
  final String? errorMessage;

  ReportState copyWith({
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ReportState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}

class ReportProvider extends StateNotifier<ReportState> {
  ReportProvider(this._reportRepository) : super(const ReportState());

  final ReportRepository _reportRepository;

  Future<bool> downloadDiagnosisReport(int diagnosisId) async {
    return _download(
      fileName: 'diagnosis-$diagnosisId-report.pdf',
      loader: () => _reportRepository.diagnosisReport(diagnosisId),
    );
  }

  Future<bool> downloadFieldReport(int fieldId) async {
    return _download(
      fileName: 'field-$fieldId-report.pdf',
      loader: () => _reportRepository.fieldReport(fieldId),
    );
  }

  Future<bool> _download({
    required String fileName,
    required Future<Uint8List> Function() loader,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final Uint8List bytes = await loader();
      await saveAndOpenPdf(bytes, fileName);
      state = state.copyWith(isLoading: false);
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
        errorMessage: 'Impossible de telecharger le rapport PDF.',
      );
      return false;
    }
  }

  String _messageFromDio(DioException error) {
    if (error.response?.statusCode == 401 ||
        error.response?.statusCode == 403) {
      return 'Acces refuse au rapport PDF.';
    }

    if (error.response?.statusCode == 404) {
      return 'Rapport introuvable.';
    }

    return 'Erreur lors du telechargement du rapport.';
  }
}
