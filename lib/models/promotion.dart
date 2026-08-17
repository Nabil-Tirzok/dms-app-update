import 'package:dms_app/models/auth_info.dart';
import 'package:dms_app/utils/json_parse.dart';
import 'package:flutter/material.dart';

class PromotionSummary {
  final int? active;
  final int? upcoming;

  PromotionSummary({required this.active, required this.upcoming});

  factory PromotionSummary.fromJson(Map<String, dynamic> json) {
    return PromotionSummary(
      active: JsonParse.asInt(json['active'], 'active', json),
      upcoming: JsonParse.asInt(json['upcoming'], 'upcoming', json),
    );
  }
}

enum PromotionStatus {
  active("active", "Active", Color(0xFF1C7D57), Color(0xFFECFDF5)),
  upcoming("upcoming", "Upcoming", Color(0xFFC33E10), Color(0xFFFEF7ED)),
  expired("expired", "Expired", Color(0xFF800000), Color(0xFFFDECEC)),
  unknown("unknown", "Unknown", Color(0xFF6E7E93), Color(0xFFF1F5F9));

  final String? value;
  final String displayValue;
  final Color color;
  final Color bgColor;

  const PromotionStatus(
    this.value,
    this.displayValue,
    this.color,
    this.bgColor,
  );

  static PromotionStatus fromValue(String? value) {
    if (value == null || value.isEmpty) return PromotionStatus.unknown;
    final normalized = value.toLowerCase();

    return PromotionStatus.values.firstWhere(
      (e) => e.value == normalized,
      orElse: () => PromotionStatus.unknown,
    );
  }
}

class Promotion {
  final int? id;
  final String? promotionCode;
  final String? name;
  final String? description;
  final PromotionStatus? status;
  final DateTime? startDate;
  final DateTime? endDate;
  final UserRole? targetPartner;
  final DateTime? createDate;
  final DateTime? writeDate;
  final String? imageUrl;
  final bool? isForAllPartner;

  Promotion({
    required this.id,
    required this.promotionCode,
    required this.name,
    required this.description,
    required this.status,
    required this.startDate,
    required this.endDate,
    required this.targetPartner,
    required this.createDate,
    required this.writeDate,
    required this.imageUrl,
    this.isForAllPartner,
  });

  factory Promotion.fromJson(Map<String, dynamic> json) {
    bool isForAll =
        json['target_partner'] == null ||
        json['target_partner'].toString().trim().isEmpty ||
        json['target_partner'].toString().toLowerCase() == 'all';
    return Promotion(
      id: JsonParse.asInt(json['id'], 'id', json),
      promotionCode: JsonParse.asString(
        json['promotion_code'],
        'promotion_code',
        json,
      ),
      name: JsonParse.asString(json['name'], 'name', json),
      description: JsonParse.asString(json['description'], 'description', json),
      status: PromotionStatus.fromValue(
        JsonParse.asString(json['status'], 'status', json),
      ),
      startDate: JsonParse.asDateTime(json['start_date'], 'start_date', json),
      endDate: JsonParse.asDateTime(json['end_date'], 'end_date', json),
      targetPartner: UserRole.fromValue(
        JsonParse.asString(json['target_partner'], 'target_partner', json),
      ),
      createDate: JsonParse.asDateTime(
        json['create_date'],
        'create_date',
        json,
      ),
      writeDate: JsonParse.asDateTime(json['write_date'], 'write_date', json),
      imageUrl: JsonParse.asString(json['image_url'], 'image_url', json),
      isForAllPartner: isForAll,
    );
  }
}

class PromotionData {
  final List<Promotion> promotions;
  final PromotionSummary summary;
  final int totalCount;

  PromotionData({
    required this.promotions,
    required this.summary,
    this.totalCount = 0,
  });
}
