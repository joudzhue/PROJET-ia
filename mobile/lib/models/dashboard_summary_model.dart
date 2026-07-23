import 'alert_model.dart';
import 'diagnosis_model.dart';
import 'farm_model.dart';
import 'weather_model.dart';

class DashboardSummaryModel {
  const DashboardSummaryModel({
    required this.farmCount,
    required this.fieldCount,
    required this.totalSurfaceHectares,
    required this.diagnosisCount,
    required this.healthyDiagnosisCount,
    required this.sickDiagnosisCount,
    required this.mostFrequentDiseases,
    required this.diagnosesByMonth,
    required this.unreadAlertCount,
    required this.farms,
    required this.latestAlerts,
    required this.latestDiagnoses,
    this.selectedFarmId,
    this.latestWeather,
  });

  final int farmCount;
  final int fieldCount;
  final double totalSurfaceHectares;
  final int diagnosisCount;
  final int healthyDiagnosisCount;
  final int sickDiagnosisCount;
  final List<DiseaseStatModel> mostFrequentDiseases;
  final List<MonthlyDiagnosisStatModel> diagnosesByMonth;
  final int unreadAlertCount;
  final WeatherModel? latestWeather;
  final List<FarmModel> farms;
  final int? selectedFarmId;
  final List<AlertModel> latestAlerts;
  final List<DiagnosisModel> latestDiagnoses;

  factory DashboardSummaryModel.empty() {
    return const DashboardSummaryModel(
      farmCount: 0,
      fieldCount: 0,
      totalSurfaceHectares: 0,
      diagnosisCount: 0,
      healthyDiagnosisCount: 0,
      sickDiagnosisCount: 0,
      mostFrequentDiseases: <DiseaseStatModel>[],
      diagnosesByMonth: <MonthlyDiagnosisStatModel>[],
      unreadAlertCount: 0,
      farms: <FarmModel>[],
      latestAlerts: <AlertModel>[],
      latestDiagnoses: <DiagnosisModel>[],
    );
  }

  factory DashboardSummaryModel.fromJson(Map<String, dynamic> json) {
    return DashboardSummaryModel(
      farmCount: _asInt(json['farmCount']),
      fieldCount: _asInt(json['fieldCount']),
      totalSurfaceHectares: _asDouble(json['totalSurfaceHectares']),
      diagnosisCount: _asInt(json['diagnosisCount']),
      healthyDiagnosisCount: _asInt(json['healthyDiagnosisCount']),
      sickDiagnosisCount: _asInt(json['sickDiagnosisCount']),
      mostFrequentDiseases: _asList(json['mostFrequentDiseases'])
          .map(DiseaseStatModel.fromJson)
          .toList(),
      diagnosesByMonth: _asList(json['diagnosesByMonth'])
          .map(MonthlyDiagnosisStatModel.fromJson)
          .toList(),
      unreadAlertCount: _asInt(json['unreadAlertCount']),
      latestWeather: _asNullableMap(json['latestWeather']) == null
          ? null
          : WeatherModel.fromJson(_asNullableMap(json['latestWeather'])!),
      farms: _asList(json['farms']).map(FarmModel.fromJson).toList(),
      selectedFarmId: _asNullableInt(json['selectedFarmId']),
      latestAlerts: _asList(json['latestAlerts']).map(AlertModel.fromJson).toList(),
      latestDiagnoses:
          _asList(json['latestDiagnoses']).map(DiagnosisModel.fromJson).toList(),
    );
  }

  static List<Map<String, dynamic>> _asList(dynamic value) {
    if (value is! List) {
      return <Map<String, dynamic>>[];
    }

    return value
        .whereType<Map>()
        .map((Map item) => Map<String, dynamic>.from(item))
        .toList();
  }

  static Map<String, dynamic>? _asNullableMap(dynamic value) {
    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }

    return null;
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

  static double _asDouble(dynamic value) {
    if (value is num) {
      return value.toDouble();
    }

    return double.tryParse(value?.toString() ?? '') ?? 0;
  }
}

class DiseaseStatModel {
  const DiseaseStatModel({
    required this.diseaseName,
    required this.count,
  });

  final String diseaseName;
  final int count;

  factory DiseaseStatModel.fromJson(Map<String, dynamic> json) {
    return DiseaseStatModel(
      diseaseName: json['diseaseName'] as String? ?? '',
      count: DashboardSummaryModel._asInt(json['count']),
    );
  }
}

class MonthlyDiagnosisStatModel {
  const MonthlyDiagnosisStatModel({
    required this.month,
    required this.count,
  });

  final String month;
  final int count;

  String get shortLabel {
    final List<String> parts = month.split('-');
    if (parts.length != 2) {
      return month;
    }

    return '${parts[1]}/${parts[0].substring(2)}';
  }

  factory MonthlyDiagnosisStatModel.fromJson(Map<String, dynamic> json) {
    return MonthlyDiagnosisStatModel(
      month: json['month'] as String? ?? '',
      count: DashboardSummaryModel._asInt(json['count']),
    );
  }
}
