import '../models/dashboard_summary_model.dart';
import '../services/dashboard_service.dart';

class DashboardRepository {
  DashboardRepository(this._dashboardService);

  final DashboardService _dashboardService;

  Future<DashboardSummaryModel> summary({int? farmId}) {
    return _dashboardService.summary(farmId: farmId);
  }
}
