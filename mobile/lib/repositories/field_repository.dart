import '../models/field_model.dart';
import '../services/field_service.dart';

class FieldRepository {
  FieldRepository(this._fieldService);

  final FieldService _fieldService;

  Future<List<FieldModel>> findAll() {
    return _fieldService.findAll();
  }

  Future<List<FieldModel>> findByFarmId(int farmId) {
    return _fieldService.findByFarmId(farmId);
  }

  Future<FieldModel> create({
    required int farmId,
    required FieldModel field,
  }) {
    return _fieldService.create(farmId: farmId, field: field);
  }

  Future<FieldModel> update(FieldModel field) {
    return _fieldService.update(field);
  }

  Future<void> delete(int id) {
    return _fieldService.delete(id);
  }
}
