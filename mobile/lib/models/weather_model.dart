class WeatherModel {
  const WeatherModel({
    required this.id,
    required this.farmId,
    required this.farmName,
    required this.temperatureCelsius,
    required this.humidityPercentage,
    required this.windSpeedKmh,
    required this.rainfallMillimeters,
    required this.description,
    this.iconCode,
    this.provider,
    this.recordedAt,
  });

  final int id;
  final int farmId;
  final String farmName;
  final double temperatureCelsius;
  final double humidityPercentage;
  final double windSpeedKmh;
  final double rainfallMillimeters;
  final String description;
  final String? iconCode;
  final String? provider;
  final DateTime? recordedAt;

  String? get iconUrl {
    if (iconCode == null || iconCode!.isEmpty) {
      return null;
    }

    return 'https://openweathermap.org/img/wn/$iconCode@2x.png';
  }

  factory WeatherModel.fromJson(Map<String, dynamic> json) {
    return WeatherModel(
      id: _asInt(json['id']),
      farmId: _asInt(json['farmId']),
      farmName: json['farmName'] as String? ?? '',
      temperatureCelsius: _asDouble(json['temperatureCelsius']),
      humidityPercentage: _asDouble(json['humidityPercentage']),
      windSpeedKmh: _asDouble(json['windSpeedKmh']),
      rainfallMillimeters: _asDouble(json['rainfallMillimeters']),
      description: json['description'] as String? ?? 'Meteo indisponible',
      iconCode: json['iconCode'] as String?,
      provider: json['provider'] as String?,
      recordedAt: _asDateTime(json['recordedAt']),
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

  static DateTime? _asDateTime(dynamic value) {
    if (value == null) {
      return null;
    }

    return DateTime.tryParse(value.toString());
  }
}
