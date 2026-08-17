import 'package:dms_app/utils/json_parse.dart';

class PaymentJournal {
  final int? id;
  final String? name;
  final String? code;
  final String? type;

  PaymentJournal({
    required this.id,
    required this.name,
    required this.code,
    required this.type,
  });

  factory PaymentJournal.fromJson(Map<String, dynamic> json) {
    return PaymentJournal(
      id: JsonParse.asInt(json['id'], 'id', json),
      name: JsonParse.asString(json['name'], 'name', json),
      code: JsonParse.asString(json['code'], 'code', json),
      type: JsonParse.asString(json['type'], 'type', json),
    );
  }
}
