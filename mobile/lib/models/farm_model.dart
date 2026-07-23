class FarmModel {
  const FarmModel({
    required this.id,
    required this.name,
    this.location,
    this.latitude,
    this.longitude,
    this.createdAt,
    this.userId,
    this.ownerEmail,
  });

  final int id;
  final String name;
  final String? location;
  final double? latitude;
  final double? longitude;
  final DateTime? createdAt;
  final int? userId;
  final String? ownerEmail;

  factory FarmModel.fromJson(Map<String, dynamic> json) {
    return FarmModel(
      id: _asInt(json['id']),
      name: json['name'] as String? ?? '',
      location: json['location'] as String?,
      latitude: _asDouble(json['latitude']),
      longitude: _asDouble(json['longitude']),
      createdAt: _asDateTime(json['createdAt']),
      userId: _asNullableInt(json['userId']),
      ownerEmail: json['ownerEmail'] as String?,
    );
  }

  Map<String, dynamic> toRequestJson() {
    return <String, dynamic>{
      'name': name,
      'location': location,
      'latitude': latitude,
      'longitude': longitude,
    };
  }

  FarmModel copyWith({
    int? id,
    String? name,
    String? location,
    double? latitude,
    double? longitude,
    DateTime? createdAt,
    int? userId,
    String? ownerEmail,
  }) {
    return FarmModel(
      id: id ?? this.id,
      name: name ?? this.name,
      location: location ?? this.location,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      createdAt: createdAt ?? this.createdAt,
      userId: userId ?? this.userId,
      ownerEmail: ownerEmail ?? this.ownerEmail,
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
