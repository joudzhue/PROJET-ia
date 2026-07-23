class FieldModel {
  const FieldModel({
    required this.id,
    required this.name,
    this.areaHectares,
    this.cropType,
    this.createdAt,
    this.farmId,
    this.farmName,
  });

  final int id;
  final String name;
  final double? areaHectares;
  final String? cropType;
  final DateTime? createdAt;
  final int? farmId;
  final String? farmName;

  factory FieldModel.fromJson(Map<String, dynamic> json) {
    return FieldModel(
      id: _asInt(json['id']),
      name: json['name'] as String? ?? '',
      areaHectares: _asDouble(json['areaHectares']),
      cropType: json['cropType'] as String?,
      createdAt: _asDateTime(json['createdAt']),
      farmId: _asNullableInt(json['farmId']),
      farmName: json['farmName'] as String?,
    );
  }

  Map<String, dynamic> toRequestJson() {
    return <String, dynamic>{
      'name': name,
      'areaHectares': areaHectares,
      'cropType': cropType,
    };
  }

  String get displayName {
    final String farm = farmName == null || farmName!.isEmpty ? '' : ' - $farmName';
    return '$name$farm';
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
