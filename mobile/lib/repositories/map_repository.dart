import '../models/farm_map_marker.dart';
import '../services/map_service.dart';

class MapRepository {
  MapRepository(this._mapService);

  final MapService _mapService;

  Future<List<FarmMapMarker>> findAll() {
    return _mapService.findAll();
  }
}
