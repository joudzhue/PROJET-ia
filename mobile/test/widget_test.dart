import 'package:farmmind_ai/models/alert_model.dart';
import 'package:farmmind_ai/models/dashboard_summary_model.dart';
import 'package:farmmind_ai/models/farm_model.dart';
import 'package:farmmind_ai/models/field_model.dart';
import 'package:farmmind_ai/models/diagnosis_model.dart';
import 'package:farmmind_ai/models/weather_model.dart';
import 'package:farmmind_ai/models/weather_forecast_model.dart';
import 'package:farmmind_ai/providers/alert_provider.dart';
import 'package:farmmind_ai/providers/dashboard_provider.dart';
import 'package:farmmind_ai/providers/diagnosis_provider.dart';
import 'package:farmmind_ai/providers/farm_provider.dart';
import 'package:farmmind_ai/providers/field_provider.dart';
import 'package:farmmind_ai/providers/weather_provider.dart';
import 'package:farmmind_ai/repositories/alert_repository.dart';
import 'package:farmmind_ai/repositories/dashboard_repository.dart';
import 'package:farmmind_ai/repositories/diagnosis_repository.dart';
import 'package:farmmind_ai/repositories/farm_repository.dart';
import 'package:farmmind_ai/repositories/field_repository.dart';
import 'package:farmmind_ai/repositories/weather_repository.dart';
import 'package:farmmind_ai/screens/dashboard_screen.dart';
import 'package:farmmind_ai/screens/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('LoginScreen renders login form', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: LoginScreen()),
      ),
    );

    expect(find.text('Connexion'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Mot de passe'), findsOneWidget);
  });

  testWidgets('DashboardScreen renders metrics', (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          dashboardRepositoryProvider
              .overrideWithValue(_DashboardSummaryRepository()),
          farmRepositoryProvider.overrideWithValue(_DashboardFarmRepository()),
          fieldRepositoryProvider.overrideWithValue(_DashboardFieldRepository()),
          diagnosisRepositoryProvider
              .overrideWithValue(_DashboardDiagnosisRepository()),
          weatherRepositoryProvider.overrideWithValue(_DashboardWeatherRepository()),
          alertRepositoryProvider.overrideWithValue(_DashboardAlertRepository()),
        ],
        child: const MaterialApp(home: DashboardScreen()),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Dashboard'), findsOneWidget);
    expect(find.text('Exploitations'), findsOneWidget);
    expect(find.text('Parcelles'), findsOneWidget);
    expect(find.text('Diagnostics'), findsOneWidget);
  });
}

class _DashboardSummaryRepository implements DashboardRepository {
  @override
  Future<DashboardSummaryModel> summary({int? farmId}) async {
    return const DashboardSummaryModel(
      farmCount: 1,
      fieldCount: 1,
      totalSurfaceHectares: 10,
      diagnosisCount: 1,
      healthyDiagnosisCount: 1,
      sickDiagnosisCount: 0,
      mostFrequentDiseases: <DiseaseStatModel>[],
      diagnosesByMonth: <MonthlyDiagnosisStatModel>[
        MonthlyDiagnosisStatModel(month: '2026-07', count: 1),
      ],
      unreadAlertCount: 0,
      farms: <FarmModel>[FarmModel(id: 1, name: 'Farm A')],
      selectedFarmId: 1,
      latestAlerts: <AlertModel>[],
      latestDiagnoses: <DiagnosisModel>[
        DiagnosisModel(
          id: 1,
          diseaseName: 'Tomate saine',
          confidence: 91,
          description: 'Ok',
          treatment: 'Surveillance',
        ),
      ],
    );
  }
}

class _DashboardFarmRepository implements FarmRepository {
  @override
  Future<List<FarmModel>> findAll() async {
    return const <FarmModel>[FarmModel(id: 1, name: 'Farm A')];
  }

  @override
  Future<FarmModel> findById(int id) async {
    return const FarmModel(id: 1, name: 'Farm A');
  }

  @override
  Future<FarmModel> create(FarmModel farm) async => farm;

  @override
  Future<FarmModel> update(FarmModel farm) async => farm;

  @override
  Future<void> delete(int id) async {}
}

class _DashboardAlertRepository implements AlertRepository {
  @override
  Future<List<AlertModel>> findAll() async => const <AlertModel>[];

  @override
  Future<List<AlertModel>> findUnread() async => const <AlertModel>[];

  @override
  Future<AlertModel> markAsRead(int id) async {
    return AlertModel(
      id: id,
      type: 'WEATHER',
      severity: 'WARNING',
      title: 'Alerte',
      message: 'Message',
      isRead: true,
      createdAt: DateTime(2026, 7, 15),
      farmId: 1,
      farmName: 'Farm A',
    );
  }

  @override
  Future<void> markAllAsRead() async {}

  @override
  Future<void> delete(int id) async {}
}

class _DashboardFieldRepository implements FieldRepository {
  @override
  Future<List<FieldModel>> findAll() async {
    return const <FieldModel>[FieldModel(id: 1, name: 'Field A')];
  }

  @override
  Future<List<FieldModel>> findByFarmId(int farmId) async {
    return const <FieldModel>[FieldModel(id: 1, name: 'Field A')];
  }

  @override
  Future<FieldModel> create({
    required int farmId,
    required FieldModel field,
  }) async =>
      field;

  @override
  Future<FieldModel> update(FieldModel field) async => field;

  @override
  Future<void> delete(int id) async {}
}

class _DashboardDiagnosisRepository implements DiagnosisRepository {
  @override
  Future<List<DiagnosisModel>> findAll() async {
    return const <DiagnosisModel>[
      DiagnosisModel(
        id: 1,
        diseaseName: 'Tomate saine',
        confidence: 91,
        description: 'Ok',
        treatment: 'Surveillance',
      ),
    ];
  }

  @override
  Future<DiagnosisModel> analyze({
    required int fieldId,
    required String imagePath,
    dynamic imageBytes,
    String? fileName,
  }) async {
    return (await findAll()).first;
  }
}

class _DashboardWeatherRepository implements WeatherRepository {
  @override
  Future<WeatherModel> findByFarmId(int farmId) async {
    return const WeatherModel(
      id: 1,
      farmId: 1,
      farmName: 'Farm A',
      temperatureCelsius: 25,
      humidityPercentage: 60,
      windSpeedKmh: 10,
      rainfallMillimeters: 0,
      description: 'clair',
    );
  }

  @override
  Future<WeatherModel> refresh(int farmId) => findByFarmId(farmId);

  @override
  Future<List<WeatherForecastModel>> forecast(int farmId) async {
    return <WeatherForecastModel>[
      WeatherForecastModel(
        date: DateTime(2026, 7, 15),
        temperatureMinCelsius: 20,
        temperatureMaxCelsius: 28,
        humidityPercentage: 60,
        rainfallMillimeters: 0,
        windSpeedKmh: 10,
        description: 'clair',
      ),
    ];
  }
}
