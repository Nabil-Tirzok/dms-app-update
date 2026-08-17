import 'package:dms_app/utils/json_parse.dart'; // Adjust path if needed

class LeaveTypeModel {
  final int? id;
  final String? name;
  final String? requestUnit;
  final String? requiresAllocation;
  final double? maxLeaves;
  final double? remainingLeaves;
  final double? virtualRemainingLeaves;
  final String? coverImageUrl;

  LeaveTypeModel({
    this.id,
    this.name,
    this.requestUnit,
    this.requiresAllocation,
    this.maxLeaves,
    this.remainingLeaves,
    this.virtualRemainingLeaves,
    this.coverImageUrl,
  });

  factory LeaveTypeModel.fromJson(Map<String, dynamic> json) {
    return LeaveTypeModel(
      id: JsonParse.asInt(json['id'], 'id', json),
      name: JsonParse.asString(json['name'], 'name', json),
      requestUnit: JsonParse.asString(
        json['request_unit'],
        'request_unit',
        json,
      ),
      requiresAllocation: JsonParse.asString(
        json['requires_allocation'],
        'requires_allocation',
        json,
      ),
      maxLeaves: JsonParse.asDouble(json['max_leaves'], 'max_leaves', json),
      remainingLeaves: JsonParse.asDouble(
        json['remaining_leaves'],
        'remaining_leaves',
        json,
      ),
      virtualRemainingLeaves: JsonParse.asDouble(
        json['virtual_remaining_leaves'],
        'virtual_remaining_leaves',
        json,
      ),
      coverImageUrl: JsonParse.asString(
        json['cover_image_url'],
        'cover_image_url',
        json,
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'request_unit': requestUnit,
      'requires_allocation': requiresAllocation,
      'max_leaves': maxLeaves,
      'remaining_leaves': remainingLeaves,
      'virtual_remaining_leaves': virtualRemainingLeaves,
      'cover_image_url': coverImageUrl,
    };
  }

  static List<LeaveTypeModel> fromList(dynamic json) {
    if (json == null || json is! List) return [];

    return json
        .map((item) => LeaveTypeModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
