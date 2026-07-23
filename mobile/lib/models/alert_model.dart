class AlertModel {
  const AlertModel({
    required this.id,
    required this.type,
    required this.severity,
    required this.title,
    required this.message,
    required this.isRead,
    required this.createdAt,
    required this.farmId,
    required this.farmName,
    this.fieldId,
    this.fieldName,
    this.diagnosisId,
  });

  final int id;
  final String type;
  final String severity;
  final String title;
  final String message;
  final bool isRead;
  final DateTime createdAt;
  final int farmId;
  final String farmName;
  final int? fieldId;
  final String? fieldName;
  final int? diagnosisId;

  bool get isCritical => severity.toUpperCase() == 'CRITICAL';

  factory AlertModel.fromJson(Map<String, dynamic> json) {
    return AlertModel(
      id: _asInt(json['id']),
      type: json['type'] as String? ?? '',
      severity: json['severity'] as String? ?? '',
      title: json['title'] as String? ?? '',
      message: json['message'] as String? ?? '',
      isRead: json['isRead'] as bool? ?? false,
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
          DateTime.now(),
      farmId: _asInt(json['farmId']),
      farmName: json['farmName'] as String? ?? '',
      fieldId: _asNullableInt(json['fieldId']),
      fieldName: json['fieldName'] as String?,
      diagnosisId: _asNullableInt(json['diagnosisId']),
    );
  }

  AlertModel copyWith({bool? isRead}) {
    return AlertModel(
      id: id,
      type: type,
      severity: severity,
      title: title,
      message: message,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt,
      farmId: farmId,
      farmName: farmName,
      fieldId: fieldId,
      fieldName: fieldName,
      diagnosisId: diagnosisId,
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
}
