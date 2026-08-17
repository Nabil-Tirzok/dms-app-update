import 'package:dms_app/utils/json_parse.dart';

class ExpenseType {
  final int? id;
  final String? name;
  final bool? defaultCode;
  final int? categoryId;
  final String? categoryName;
  final int? uomId;
  final String? uomName;
  final double? listPrice;
  final String? description;

  const ExpenseType({
    this.id,
    this.name,
    this.defaultCode,
    this.categoryId,
    this.categoryName,
    this.uomId,
    this.uomName,
    this.listPrice,
    this.description,
  });

  factory ExpenseType.fromJson(Map<String, dynamic> json) {
    return ExpenseType(
      id: JsonParse.asInt(json['id'], 'id', json),
      name: JsonParse.asString(json['name'], 'name', json),
      defaultCode: JsonParse.asBool(json['default_code'], 'default_code', json),
      categoryId: JsonParse.asInt(json['category_id'], 'category_id', json),
      categoryName: JsonParse.asString(
        json['category_name'],
        'category_name',
        json,
      ),
      uomId: JsonParse.asInt(json['uom_id'], 'uom_id', json),
      uomName: JsonParse.asString(json['uom_name'], 'uom_name', json),
      listPrice: JsonParse.asDouble(json['list_price'], 'list_price', json),
      description: JsonParse.asString(json['description'], 'description', json),
    );
  }

  static List<ExpenseType> fromList(dynamic json) {
    if (json == null || json is! List) return [];

    List<ExpenseType> expenseTypes = json
        .map((item) => ExpenseType.fromJson(item as Map<String, dynamic>))
        .toList();

    return expenseTypes;
  }
}
