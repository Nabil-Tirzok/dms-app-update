import 'package:dms_app/models/visit_info.dart';
import 'package:dms_app/utils/json_parse.dart';

class VisitEndResponse {
  final int? id;
  final DateTime? startTime;
  final DateTime? endTime;
  final double? visitTime;
  final VisitStatus? status;
  final String? notes;

  VisitEndResponse({
    this.id,
    this.startTime,
    this.endTime,
    this.visitTime,
    this.status,
    this.notes,
  });

  factory VisitEndResponse.fromJson(Map<String, dynamic> json) {
    return VisitEndResponse(
      id: JsonParse.asInt(json['id'], 'id', json),
      startTime: JsonParse.asDateTime(json['start_time'], 'start_time', json),
      endTime: JsonParse.asDateTime(json['end_time'], 'end_time', json),
      visitTime: JsonParse.asDouble(json['visit_time'], 'visit_time', json),
      status: VisitStatus.fromValue(json['state']),
      notes: JsonParse.asString(json['notes'], 'notes', json),
    );
  }
}
