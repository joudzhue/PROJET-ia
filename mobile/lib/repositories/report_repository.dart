import 'dart:typed_data';

import '../services/report_service.dart';

class ReportRepository {
  ReportRepository(this._reportService);

  final ReportService _reportService;

  Future<Uint8List> diagnosisReport(int diagnosisId) {
    return _reportService.diagnosisReport(diagnosisId);
  }

  Future<Uint8List> fieldReport(int fieldId) {
    return _reportService.fieldReport(fieldId);
  }
}
