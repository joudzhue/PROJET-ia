import '../models/farm_model.dart';
import '../services/farm_service.dart';

class FarmRepository {
  FarmRepository(this._farmService);

  final FarmService _farmService;

  Future<List<FarmModel>> findAll() {
    return _farmService.findAll();
  }

  Future<FarmModel> findById(int id) {
    return _farmService.findById(id);
  }

  Future<FarmModel> create(FarmModel farm) {
    return _farmService.create(farm);
  }

  Future<FarmModel> update(FarmModel farm) {
    return _farmService.update(farm);
  }

  Future<void> delete(int id) {
    return _farmService.delete(id);
  }
}
