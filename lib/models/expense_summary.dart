import 'package:dms_app/utils/json_parse.dart';

class ExpenseSummary {
  int? todayCount;
  double? todayAmount;
  String? todayCurrency;
  int? thisMonthCount;
  double? thisMonthAmount;
  String? thisMonthCurrency;

  ExpenseSummary({
    this.todayCount,
    this.todayAmount,
    this.todayCurrency,
    this.thisMonthCount,
    this.thisMonthAmount,
    this.thisMonthCurrency,
  });

  factory ExpenseSummary.fromJson(Map<String, dynamic> json) {
    final thisMonth = json['this_month'] as Map<String, dynamic>?;
    final today = json['today'] as Map<String, dynamic>?;
    return ExpenseSummary(
      todayCount: JsonParse.asInt(today?['count'], 'today_count', json),
      todayAmount: JsonParse.asDouble(
        today?['total_amount'],
        'today_amount',
        json,
      ),
      todayCurrency: JsonParse.asString(
        today?['currency'],
        'today_currency',
        json,
      ),
      thisMonthCount: JsonParse.asInt(
        thisMonth?['count'],
        'this_month_count',
        json,
      ),
      thisMonthAmount: JsonParse.asDouble(
        thisMonth?['total_amount'],
        'this_month_amount',
        json,
      ),
      thisMonthCurrency: JsonParse.asString(
        thisMonth?['currency'],
        'this_month_currency',
        json,
      ),
    );
  }
}
