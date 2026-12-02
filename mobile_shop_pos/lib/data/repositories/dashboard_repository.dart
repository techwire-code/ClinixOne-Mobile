import '../database/app_database.dart';
import '../database/daos/dashboard_dao.dart';

class DashboardRepository {
  DashboardRepository(this._db, this._shopId);

  final AppDatabase _db;
  final String _shopId;

  Stream<DashboardSummary> watchSummary() {
    return _db.dashboardDao.watchDashboardSummary(_shopId);
  }
}
