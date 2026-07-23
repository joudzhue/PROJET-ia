import 'dart:typed_data';

import 'package:farmmind_ai/models/auth_request.dart';
import 'package:farmmind_ai/models/auth_response.dart';
import 'package:farmmind_ai/models/diagnosis_model.dart';
import 'package:farmmind_ai/models/farm_model.dart';
import 'package:farmmind_ai/models/field_model.dart';
import 'package:farmmind_ai/models/register_request.dart';
import 'package:farmmind_ai/models/user_model.dart';
import 'package:farmmind_ai/providers/auth_provider.dart';
import 'package:farmmind_ai/providers/diagnosis_provider.dart';
import 'package:farmmind_ai/providers/farm_provider.dart';
import 'package:farmmind_ai/providers/field_provider.dart';
import 'package:farmmind_ai/repositories/auth_repository.dart';
import 'package:farmmind_ai/repositories/diagnosis_repository.dart';
import 'package:farmmind_ai/repositories/farm_repository.dart';
import 'package:farmmind_ai/repositories/field_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('AuthProvider logs in and stores authenticated state', () async {
    final AuthProvider provider = AuthProvider(_FakeAuthRepository());

    final bool success = await provider.login(
      email: 'owner@farmmind.test',
      password: 'password123',
    );

    expect(success, isTrue);
    expect(provider.state.isAuthenticated, isTrue);
    expect(provider.state.token, 'jwt-token');
  });

  test('FarmProvider loads farms', () async {
    final FarmProvider provider = FarmProvider(_FakeFarmRepository());

    await provider.loadFarms();

    expect(provider.state.farms, hasLength(1));
    expect(provider.state.farms.first.name, 'Farm A');
  });

  test('FieldProvider creates field', () async {
    final FieldProvider provider = FieldProvider(_FakeFieldRepository());

    final bool success = await provider.createField(
      farmId: 1,
      field: const FieldModel(id: 0, name: 'Tomates'),
    );

    expect(success, isTrue);
    expect(provider.state.fields.first.name, 'Tomates');
  });

  test('DiagnosisProvider loads history and analyzes image', () async {
    final DiagnosisProvider provider =
        DiagnosisProvider(_FakeDiagnosisRepository());

    await provider.loadHistory();
    final DiagnosisModel? result = await provider.analyze(
      fieldId: 1,
      imagePath: 'leaf.jpg',
      imageBytes: Uint8List.fromList(<int>[1, 2, 3]),
      fileName: 'leaf.jpg',
    );

    expect(provider.state.history, isNotEmpty);
    expect(result?.diseaseName, 'Tomate saine');
  });
}

class _FakeAuthRepository implements AuthRepository {
  @override
  Future<AuthResponse> login(AuthRequest request) async {
    return const AuthResponse(token: 'jwt-token', tokenType: 'Bearer');
  }

  @override
  Future<AuthResponse> register(RegisterRequest request) async {
    return const AuthResponse(token: 'jwt-token', tokenType: 'Bearer');
  }

  @override
  Future<String?> getStoredToken() async => 'jwt-token';

  @override
  Future<UserModel> me() async {
    return const UserModel(email: 'owner@farmmind.test');
  }

  @override
  Future<UserModel> updateMe(UserModel user) async => user;

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {}

  @override
  Future<void> logout() async {}
}

class _FakeFarmRepository implements FarmRepository {
  final List<FarmModel> farms = <FarmModel>[
    const FarmModel(id: 1, name: 'Farm A', location: 'Rabat'),
  ];

  @override
  Future<List<FarmModel>> findAll() async => farms;

  @override
  Future<FarmModel> findById(int id) async {
    return farms.firstWhere((FarmModel farm) => farm.id == id);
  }

  @override
  Future<FarmModel> create(FarmModel farm) async => farm.copyWith(id: 2);

  @override
  Future<FarmModel> update(FarmModel farm) async => farm;

  @override
  Future<void> delete(int id) async {}
}

class _FakeFieldRepository implements FieldRepository {
  @override
  Future<List<FieldModel>> findAll() async {
    return const <FieldModel>[FieldModel(id: 1, name: 'Field A')];
  }

  @override
  Future<List<FieldModel>> findByFarmId(int farmId) async {
    return const <FieldModel>[FieldModel(id: 1, name: 'Field A', farmId: 1)];
  }

  @override
  Future<FieldModel> create({
    required int farmId,
    required FieldModel field,
  }) async {
    return FieldModel(id: 1, name: field.name, farmId: farmId);
  }

  @override
  Future<FieldModel> update(FieldModel field) async => field;

  @override
  Future<void> delete(int id) async {}
}

class _FakeDiagnosisRepository implements DiagnosisRepository {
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
    Uint8List? imageBytes,
    String? fileName,
  }) async {
    return const DiagnosisModel(
      id: 2,
      diseaseName: 'Tomate saine',
      confidence: 92,
      description: 'Ok',
      treatment: 'Surveillance',
    );
  }
}
