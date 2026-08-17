import 'package:dms_app/utils/json_parse.dart';

class VisitPurpose {
  final int? id;
  final String? name;
  final String? code;

  VisitPurpose({this.id, this.name, this.code});

  factory VisitPurpose.fromJson(Map<String, dynamic> json) {
    return VisitPurpose(
      id: JsonParse.asInt(json['id'], 'id', json),
      name: JsonParse.asString(json['name'], 'name', json),
      code: JsonParse.asString(json['code'], 'code', json),
    );
  }
}
