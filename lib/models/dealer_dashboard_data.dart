import 'package:dms_app/models/dealer_dashboard_summary.dart';
import 'package:dms_app/models/product_stock.dart';

class DealerDashboardData {
  final DealerDashboardSummary? summary;
  final List<ProductStock> stocks;
  final List<ProductStock> lowStocks;
  final bool isOffline;

  DealerDashboardData({
    this.summary,
    this.stocks = const [],
    this.lowStocks = const [],
    this.isOffline = false,
  });
}
