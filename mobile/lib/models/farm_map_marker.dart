class FarmMapMarker {
  const FarmMapMarker({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    this.location,
  });

  final int id;
  final String name;
  final double latitude;
  final double longitude;
  final String? location;

  factory FarmMapMarker.fromJson(Map<String, dynamic> json) {
    return FarmMapMarker(
      id: _asInt(json['id']),
      name: json['name'] as String? ?? '',
      latitude: _asDouble(json['latitude']),
      longitude: _asDouble(json['longitude']),
      location: json['location'] as String?,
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

  static double _asDouble(dynamic value) {
    if (value is num) {
      return value.toDouble();
    }

    return double.tryParse(value?.toString() ?? '') ?? 0;
  }
}
