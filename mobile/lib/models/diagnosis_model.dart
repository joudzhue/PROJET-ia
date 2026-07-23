import 'package:intl/intl.dart';

import '../config/api_config.dart';

class DiagnosisModel {
  const DiagnosisModel({
    required this.id,
    required this.diseaseName,
    required this.confidence,
    required this.description,
    required this.treatment,
    this.imageUrl,
    this.diagnosedAt,
    this.fieldId,
    this.fieldName,
  });

  final int id;
  final String diseaseName;
  final double confidence;
  final String description;
  final String treatment;
  final String? imageUrl;
  final DateTime? diagnosedAt;
  final int? fieldId;
  final String? fieldName;

  String? get publicImageUrl {
    final String? value = imageUrl;
    if (value == null || value.isEmpty) {
      return null;
    }

    if (value.startsWith('http://') || value.startsWith('https://')) {
      return value;
    }

    final String path = value.startsWith('/') ? value : '/$value';
    return '${ApiConfig.baseUrl}$path';
  }

  String get formattedDate {
    final DateTime? value = diagnosedAt;
    if (value == null) {
      return 'Date inconnue';
    }

    return DateFormat('dd/MM/yyyy HH:mm').format(value);
  }

  factory DiagnosisModel.fromJson(Map<String, dynamic> json) {
    return DiagnosisModel(
      id: _asInt(json['id']),
      diseaseName: json['diseaseName'] as String? ?? '',
      confidence: _asDouble(json['confidence']) ?? 0,
      description: json['description'] as String? ?? '',
      treatment: json['treatment'] as String? ?? '',
      imageUrl: json['imageUrl'] as String?,
      diagnosedAt: _asDateTime(json['diagnosedAt']),
      fieldId: _asNullableInt(json['fieldId']),
      fieldName: json['fieldName'] as String?,
    );
  }

  static int _asInt(dynamic value) {
    if (value is int) {
      return value;
    }

    if (value is num) {
      return value.toInt();
    }

    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static int? _asNullableInt(dynamic value) {
    if (value == null) {
      return null;
    }

    return _asInt(value);
  }

  static double? _asDouble(dynamic value) {
    if (value == null) {
      return null;
    }

    if (value is num) {
      return value.toDouble();
    }

    return double.tryParse(value.toString());
  }

  static DateTime? _asDateTime(dynamic value) {
    if (value == null) {
      return null;
    }

    return DateTime.tryParse(value.toString());
  }
}
