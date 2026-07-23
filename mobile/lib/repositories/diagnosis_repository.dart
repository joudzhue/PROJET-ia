import 'dart:typed_data';

import '../models/diagnosis_model.dart';
import '../services/diagnosis_service.dart';

class DiagnosisRepository {
  DiagnosisRepository(this._diagnosisService);

  final DiagnosisService _diagnosisService;

  Future<List<DiagnosisModel>> findAll() {
    return _diagnosisService.findAll();
  }

  Future<DiagnosisModel> analyze({
    required int fieldId,
    required String imagePath,
    Uint8List? imageBytes,
    String? fileName,
  }) {
    return _diagnosisService.analyze(
      fieldId: fieldId,
      imagePath: imagePath,
      imageBytes: imageBytes,
      fileName: fileName,
    );
  }
}
