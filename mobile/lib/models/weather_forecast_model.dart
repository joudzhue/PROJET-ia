class WeatherForecastModel {
  const WeatherForecastModel({
    required this.date,
    required this.temperatureMinCelsius,
    required this.temperatureMaxCelsius,
    required this.humidityPercentage,
    required this.rainfallMillimeters,
    required this.windSpeedKmh,
    required this.description,
    this.iconCode,
  });

  final DateTime date;
  final double temperatureMinCelsius;
  final double temperatureMaxCelsius;
  final double humidityPercentage;
  final double rainfallMillimeters;
  final double windSpeedKmh;
  final String description;
  final String? iconCode;

  String? get iconUrl {
    if (iconCode == null || iconCode!.isEmpty) {
      return null;
    }

    return 'https://openweathermap.org/img/wn/$iconCode@2x.png';
  }

  factory WeatherForecastModel.fromJson(Map<String, dynamic> json) {
    return WeatherForecastModel(
      date: DateTime.tryParse(json['date']?.toString() ?? '') ?? DateTime.now(),
      temperatureMinCelsius: _asDouble(json['temperatureMinCelsius']),
      temperatureMaxCelsius: _asDouble(json['temperatureMaxCelsius']),
      humidityPercentage: _asDouble(json['humidityPercentage']),
      rainfallMillimeters: _asDouble(json['rainfallMillimeters']),
      windSpeedKmh: _asDouble(json['windSpeedKmh']),
      description: json['description'] as String? ?? 'Meteo indisponible',
      iconCode: json['iconCode'] as String?,
    );
  }

  static double _asDouble(dynamic value) {
    if (value is num) {
      return value.toDouble();
    }

    return double.tryParse(value?.toString() ?? '') ?? 0;
  }
}
