import 'package:dms_app/utils/json_parse.dart';

class SaleSummary {
  final String todayDate;
  final int todaysTotalOrdersCount;
  final int todaysDeliveredOrdersCount;
  final double todaysDeliveredSalesAmount;
  final int todaysPendingOrdersCount;
  final int todaysCancelledOrdersCount;
  final double weeklyAchievedAmount;
  final double weeklyTargetAmount;
  final double monthlyAchievedAmount;
  final double monthlyTargetAmount;
  final String? targetUnit;
  final int stockAlertCount;
  final List<DailySale> dailySales;

  SaleSummary({
    required this.todayDate,
    required this.todaysTotalOrdersCount,
    required this.todaysDeliveredOrdersCount,
    required this.todaysDeliveredSalesAmount,
    required this.todaysPendingOrdersCount,
    required this.todaysCancelledOrdersCount,
    required this.weeklyAchievedAmount,
    required this.weeklyTargetAmount,
    required this.monthlyAchievedAmount,
    required this.monthlyTargetAmount,
    required this.stockAlertCount,
    required this.dailySales,
    required this.targetUnit,
  });

  factory SaleSummary.fromJson(Map<String, dynamic> json) {
    return SaleSummary(
      todayDate: json["today_date"],
      todaysTotalOrdersCount: json["todays_total_orders_count"],
      todaysDeliveredOrdersCount: json["todays_delivered_orders_count"],
      todaysDeliveredSalesAmount: (json["todays_delivered_sales_amount"] ?? 0)
          .toDouble(),
      todaysPendingOrdersCount: json["todays_pending_orders_count"],
      todaysCancelledOrdersCount: json["todays_cancelled_orders_count"],
      weeklyAchievedAmount: (json["weekly_achieved"] ?? 0).toDouble(),
      weeklyTargetAmount: (json["weekly_target"] ?? 0).toDouble(),
      monthlyAchievedAmount: (json["monthly_achieved"] ?? 0).toDouble(),
      monthlyTargetAmount: (json["monthly_target"] ?? 0).toDouble(),
      targetUnit: json["target_unit"] as String,
      stockAlertCount: json["stock_alert_count"],
      dailySales: parseSalesList(json["sales_list"] as List<dynamic>?),
    );
  }
}

String barChartSummaryDayShort(DateTime date) {
  const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  return days[date.weekday - 1];
}

String barChartSummaryCompactAmount(double value) {
  if (value >= 1000000) {
    return '${(value / 1000000).toStringAsFixed(0)}M';
  } else if (value >= 1000) {
    return '${(value / 1000).toStringAsFixed(0)}k';
  }
  return value.toStringAsFixed(0);
}

List<DailySale> parseSalesList(List<dynamic>? jsonList) {
  if (jsonList == null || jsonList.isEmpty) {
    return <DailySale>[];
  }

  final List<DailySale> list = [];

  for (final item in jsonList) {
    if (item is Map<String, dynamic>) {
      try {
        list.add(DailySale.fromJson(item));
      } catch (_) {}
    }
  }

  list.sort((a, b) {
    final da = a.date;
    final db = b.date;

    if (da == null && db == null) return 0;
    if (da == null) return 1;
    if (db == null) return -1;

    return da.compareTo(db);
  });

  return list;
}

class DailySale {
  final DateTime? date;
  final String? day;
  final double? amount;

  DailySale({this.date, this.day, this.amount});

  factory DailySale.fromJson(Map<String, dynamic> json) {
    return DailySale(
      date: JsonParse.asDateTime(json['date'], 'date', json),
      day: json['day'] as String,
      amount: (json['amount'] as num).toDouble(),
    );
  }
}
