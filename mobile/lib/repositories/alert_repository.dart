import '../models/alert_model.dart';
import '../services/alert_service.dart';

class AlertRepository {
  AlertRepository(this._alertService);

  final AlertService _alertService;

  Future<List<AlertModel>> findAll() {
    return _alertService.findAll();
  }

  Future<List<AlertModel>> findUnread() {
    return _alertService.findUnread();
  }

  Future<AlertModel> markAsRead(int id) {
    return _alertService.markAsRead(id);
  }

  Future<void> markAllAsRead() {
    return _alertService.markAllAsRead();
  }

  Future<void> delete(int id) {
    return _alertService.delete(id);
  }
}
