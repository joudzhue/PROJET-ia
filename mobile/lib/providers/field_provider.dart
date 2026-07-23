import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/field_model.dart';
import '../repositories/field_repository.dart';
import '../services/field_service.dart';

final Provider<FieldService> fieldServiceProvider = Provider<FieldService>(
  (Ref ref) => FieldService(),
);

final Provider<FieldRepository> fieldRepositoryProvider =
    Provider<FieldRepository>(
  (Ref ref) => FieldRepository(ref.watch(fieldServiceProvider)),
);

final StateNotifierProvider<FieldProvider, FieldState> fieldProvider =
    StateNotifierProvider<FieldProvider, FieldState>(
  (Ref ref) => FieldProvider(ref.watch(fieldRepositoryProvider)),
);

class FieldState {
  const FieldState({
    this.isLoading = false,
    this.fields = const <FieldModel>[],
    this.errorMessage,
  });

  final bool isLoading;
  final List<FieldModel> fields;
  final String? errorMessage;

  FieldState copyWith({
    bool? isLoading,
    List<FieldModel>? fields,
    String? errorMessage,
    bool clearError = false,
  }) {
    return FieldState(
      isLoading: isLoading ?? this.isLoading,
      fields: fields ?? this.fields,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}

class FieldProvider extends StateNotifier<FieldState> {
  FieldProvider(this._fieldRepository) : super(const FieldState());

  final FieldRepository _fieldRepository;

  Future<void> loadFields() async {
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final List<FieldModel> fields = await _fieldRepository.findAll();
      state = state.copyWith(isLoading: false, fields: fields);
    } on DioException catch (error) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: _messageFromDio(error),
      );
    } on Object catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Impossible de charger les parcelles.',
      );
    }
  }

  Future<void> loadFieldsByFarm(int farmId) async {
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final List<FieldModel> fields = await _fieldRepository.findByFarmId(farmId);
      state = state.copyWith(isLoading: false, fields: fields);
    } on DioException catch (error) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: _messageFromDio(error),
      );
    } on Object catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Impossible de charger les parcelles.',
      );
    }
  }

  Future<bool> createField({
    required int farmId,
    required FieldModel field,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final FieldModel createdField = await _fieldRepository.create(
        farmId: farmId,
        field: field,
      );
      state = state.copyWith(
        isLoading: false,
        fields: <FieldModel>[...state.fields, createdField],
      );
      return true;
    } on DioException catch (error) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: _messageFromDio(error),
      );
      return false;
    } on Object catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Impossible de creer la parcelle.',
      );
      return false;
    }
  }

  Future<bool> updateField(FieldModel field) async {
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final FieldModel updatedField = await _fieldRepository.update(field);
      state = state.copyWith(
        isLoading: false,
        fields: state.fields
            .map((FieldModel item) => item.id == updatedField.id ? updatedField : item)
            .toList(),
      );
      return true;
    } on DioException catch (error) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: _messageFromDio(error),
      );
      return false;
    } on Object catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Impossible de modifier la parcelle.',
      );
      return false;
    }
  }

  Future<bool> deleteField(int id) async {
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      await _fieldRepository.delete(id);
      state = state.copyWith(
        isLoading: false,
        fields: state.fields.where((FieldModel field) => field.id != id).toList(),
      );
      return true;
    } on DioException catch (error) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: _messageFromDio(error),
      );
      return false;
    } on Object catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Impossible de supprimer la parcelle.',
      );
      return false;
    }
  }

  FieldModel? findById(int id) {
    for (final FieldModel field in state.fields) {
      if (field.id == id) {
        return field;
      }
    }

    return null;
  }

  String _messageFromDio(DioException error) {
    final int? statusCode = error.response?.statusCode;

    if (statusCode == 401 || statusCode == 403) {
      return 'Session expiree. Veuillez vous reconnecter.';
    }

    if (statusCode == 404) {
      return 'Parcelle introuvable.';
    }

    if (statusCode == 400) {
      return 'Les informations de la parcelle sont invalides.';
    }

    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.connectionError) {
      return 'Impossible de joindre le serveur.';
    }

    return 'Une erreur est survenue.';
  }
}
