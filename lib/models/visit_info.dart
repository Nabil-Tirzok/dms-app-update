import 'package:dms_app/models/auth_info.dart';
import 'package:dms_app/models/visit_end_response.dart';
import 'package:dms_app/repositories/visit_repo.dart';
import 'package:dms_app/utils/api_response_handler.dart';
import 'package:dms_app/utils/color_constants.dart';
import 'package:dms_app/utils/json_parse.dart';
import 'package:flutter/material.dart';

enum VisitStatus {
  all(
    null,
    "All",
    "",
    Color(0xFFF5F5F5),
    Color(0xFFF5F5F5),
    Icons.all_inclusive,
  ),
  draft(
    "draft",
    "Pending",
    "Pending",
    Color(0xFFAD7214),
    Colors.blueGrey,
    Icons.pending_actions,
  ),
  approved(
    "approved",
    "Approved",
    "Approved",
    Color(0xFF2E7D32),
    Colors.green,
    Icons.check_circle_outlined,
  ),
  started(
    "started",
    "Started",
    "Check-in Required",
    Colors.black,
    Colors.blueAccent,
    Icons.start_outlined,
  ),
  done(
    "done",
    "Done",
    "Visited",
    Color.fromARGB(255, 83, 184, 125),
    Colors.grey,
    Icons.check_circle,
  ),
  missed(
    "missed",
    "Missed",
    "Reschedule Needed",
    Colors.red,
    Colors.red,
    Icons.event_busy,
  ),
  cancel(
    "cancel",
    "Cancel",
    "Cancelled",
    Color(0xFFD32F2F),
    Color(0xFFD32F2F),
    Icons.cancel,
  );

  final String? value;
  final String displayValue;
  final String message;
  final Color color;
  final Color timeColor;
  final IconData iconData;

  const VisitStatus(
    this.value,
    this.displayValue,
    this.message,
    this.color,
    this.timeColor,
    this.iconData,
  );
  static VisitStatus? fromValue(String? value) {
    final status = value?.toLowerCase();
    return VisitStatus.values
        .where((s) => s.value == status)
        .cast<VisitStatus?>()
        .firstOrNull;
  }
}

enum VisitTargetType {
  partner("distributor"),
  area("area");

  final String value;
  const VisitTargetType(this.value);

  static VisitTargetType? fromValue(String? value) {
    final type = value?.toLowerCase();
    return VisitTargetType.values
        .where((t) => t.value == type)
        .cast<VisitTargetType?>()
        .firstOrNull;
  }
}

class VisitStatusAction<T> {
  final String message;
  final String? successMessage;
  final String? failedMessage;
  final Color bgColor;
  final Icon icon;
  final bool outlined;
  final Future<ApiResult<T>> Function(int id, String token) callback;
  final Color textColor;

  const VisitStatusAction({
    required this.message,
    this.successMessage,
    this.failedMessage,
    required this.bgColor,
    required this.icon,
    this.outlined = false,
    required this.callback,
    required this.textColor,
  });
}

const Map<VisitStatus, int> visitStatusPriority = {
  VisitStatus.started: 0,
  VisitStatus.approved: 1,
  VisitStatus.draft: 2,
  VisitStatus.missed: 3,
  VisitStatus.cancel: 4,
  VisitStatus.done: 5,
};

final defaultVisitStatusAction = VisitStatusAction(
  message: "View Summary",
  bgColor: ColorConstants.lightSurfaceColor,
  icon: Icon(Icons.remove_red_eye, color: ColorConstants.lightPrimaryColor),
  callback: (id, token) async {
    return ApiResult.success({});
  },
  outlined: true,
  textColor: ColorConstants.lightPrimaryColor,
);
final Map<VisitStatus, VisitStatusAction> visitStatus = {
  VisitStatus.started: VisitStatusAction<VisitEndResponse>(
    message: "Stop",
    bgColor: ColorConstants.lightSecondaryColor,
    icon: Icon(Icons.stop, color: ColorConstants.lightSurfaceColor),
    callback: (id, token) async {
      return await VisitRepo().endVisit(id, token, null);
    },
    successMessage: "Visit stopped successfully",
    failedMessage: "Failed to stop visit",
    textColor: ColorConstants.lightSurfaceColor,
  ),
  VisitStatus.approved: VisitStatusAction<Map<String, dynamic>>(
    message: "Start Visit",
    bgColor: ColorConstants.lightPrimaryColor,
    icon: Icon(Icons.play_arrow, color: ColorConstants.lightSurfaceColor),
    callback: (id, token) async {
      return await VisitRepo().startVisit(id, token);
    },
    successMessage: "Visit started successfully",
    failedMessage: "Failed to start visit",
    textColor: ColorConstants.lightSurfaceColor,
  ),
};

class VisitSummary {
  final int? totalPlans;
  final int? donePlans;
  final int? pendingPlans;
  final int? missedPlans;

  VisitSummary({
    this.totalPlans,
    this.donePlans,
    this.pendingPlans,
    this.missedPlans,
  });

  factory VisitSummary.fromJson(Map<String, dynamic> json) {
    return VisitSummary(
      totalPlans: JsonParse.asInt(json['total_plans'], 'total_plans', json),
      donePlans: JsonParse.asInt(json['done_plans'], 'done_plans', json),
      pendingPlans: JsonParse.asInt(
        json['pending_plans'],
        'pending_plans',
        json,
      ),
      missedPlans: JsonParse.asInt(json['missed_plans'], 'missed_plans', json),
    );
  }
}

class Shop {
  final int? id;
  final String? shopName;
  final String? shopContact;
  final String? shopAddress;
  final String? shopOwnerName;
  final double? srLat;
  final double? srLong;
  final String? shopImageUrl;
  final String? notes;
  final DateTime? createdAt;

  Shop({
    this.id,
    this.shopName,
    this.shopContact,
    this.shopAddress,
    this.shopOwnerName,
    this.srLat,
    this.srLong,
    this.shopImageUrl,
    this.notes,
    this.createdAt,
  });

  factory Shop.fromJson(Map<String, dynamic> json) {
    return Shop(
      id: JsonParse.asInt(json['id'], 'id', json),
      shopName: JsonParse.asString(json['shop_name'], 'shop_name', json),
      shopContact: JsonParse.asString(
        json['shop_contact'],
        'shop_contact',
        json,
      ),
      shopAddress: JsonParse.asString(
        json['shop_address'],
        'shop_address',
        json,
      ),
      shopOwnerName: JsonParse.asString(
        json['shop_owner_name'],
        'shop_owner_name',
        json,
      ),
      srLat: JsonParse.asDouble(json['sr_lat'], 'sr_lat', json),
      srLong: JsonParse.asDouble(json['sr_long'], 'sr_long', json),
      shopImageUrl: JsonParse.asString(
        json['shop_image_url'],
        'shop_image_url',
        json,
      ),
      notes: JsonParse.asString(json['notes'], 'notes', json),
      createdAt: JsonParse.asDateTime(json['created_at'], 'created_at', json),
    );
  }
}

class Visit {
  final int? id;
  final PartnerInfo? partnerInfo;
  final String? visitDate;
  final double? expectedTime;
  final List<String>? visitPurpose;
  final String? visitPurposeDisplay;
  final String? priority;
  final String? notes;
  final String? startTime;
  final String? endTime;
  final VisitStatus? status;
  final String? statusDisplay;
  final VisitTargetType? visitTargetType;
  final String? districtName;
  final String? postcodeName;
  final List<Shop>? shops;
  final int? shopCount;

  Visit({
    this.id,
    this.partnerInfo,
    this.visitDate,
    this.expectedTime,
    this.visitPurpose,
    this.visitPurposeDisplay,
    this.priority,
    this.notes,
    this.startTime,
    this.endTime,
    this.status,
    this.statusDisplay,
    this.visitTargetType,
    this.districtName,
    this.postcodeName,
    this.shops,
    this.shopCount,
  });

  factory Visit.fromJson(Map<String, dynamic> json) {
    try {
      List<dynamic>? visitPurposeIds = json['visit_purpose_ids'];
      return Visit(
        id: JsonParse.asInt(json['id'], 'id', json),
        partnerInfo: json['partner_info'] == null
            ? null
            : PartnerInfo.fromJson(
                JsonParse.asMap(json['partner_info'], 'partner_info', json),
              ),
        visitDate: JsonParse.asString(json['visit_date'], 'visit_date', json),
        expectedTime: JsonParse.asDouble(
          json['expected_time'],
          'expected_time',
          json,
        ),
        visitPurpose: visitPurposeIds?.map((e) => e['name'] as String).toList(),
        visitPurposeDisplay: JsonParse.asString(
          json['visit_purpose_display'],
          'visit_purpose_display',
          json,
        ),
        priority: JsonParse.asString(json['priority'], 'priority', json),
        notes: json['notes'] == false
            ? null
            : JsonParse.asString(json['notes'], 'notes', json),
        startTime: json['start_time'] == false
            ? null
            : JsonParse.asString(json['start_time'], 'start_time', json),
        endTime: json['end_time'] == false
            ? null
            : JsonParse.asString(json['end_time'], 'end_time', json),
        status: VisitStatus.fromValue(json['status']),
        statusDisplay: JsonParse.asString(
          json['status_display'],
          'status_display',
          json,
        ),
        visitTargetType: VisitTargetType.fromValue(json['visit_type']),
        districtName: JsonParse.asString(
          json['district_name'],
          'district_name',
          json,
        ),
        postcodeName: JsonParse.asString(
          json['postcode_name'],
          'postcode_name',
          json,
        ),
        shops: (json['shops_visited'] as List?)
            ?.whereType<Map<String, dynamic>>()
            .map(Shop.fromJson)
            .toList(),
        shopCount: JsonParse.asInt(json['shop_count'], 'shop_count', json),
      );
    } catch (e, st) {
      debugPrint('🔥 Error while parsing Visit.fromJson: $e\njson: $json\n$st');
      rethrow;
    }
  }
}

class PartnerInfo {
  final int? partnerId;
  final String? partnerName;
  final String? partnerType;
  final String? partnerShopName;
  final String? partnerPhone;
  final String? partnerShopAddress;
  final double? partnerLat;
  final double? partnerLong;
  final UserRole? appRole;
  final String? image;

  PartnerInfo({
    this.partnerId,
    this.partnerName,
    this.partnerType,
    this.partnerShopName,
    this.partnerPhone,
    this.partnerShopAddress,
    this.partnerLat,
    this.partnerLong,
    this.appRole,
    this.image,
  });

  factory PartnerInfo.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return PartnerInfo();
    }

    try {
      return PartnerInfo(
        partnerId: JsonParse.asInt(json['partner_id'], 'partner_id', json),
        partnerName: JsonParse.asString(
          json['partner_name'],
          'partner_name',
          json,
        ),
        partnerType: JsonParse.asString(
          json['partner_type'],
          'partner_type',
          json,
        ),
        appRole: UserRole.fromValue(json['partner_type']),
        partnerShopName: json['partner_shop_name'] == false
            ? null
            : JsonParse.asString(
                json['partner_shop_name'],
                'partner_shop_name',
                json,
              ),
        partnerPhone: json['partner_phone'] == false
            ? null
            : JsonParse.asString(json['partner_phone'], 'partner_phone', json),
        partnerShopAddress: json['partner_shop_address'] == false
            ? null
            : JsonParse.asString(
                json['partner_shop_address'],
                'partner_shop_address',
                json,
              ),
        partnerLat: JsonParse.asDouble(
          json['partner_lat'],
          'partner_lat',
          json,
        ),
        partnerLong: JsonParse.asDouble(
          json['partner_long'],
          'partner_long',
          json,
        ),
        image: json['image_url'] == false
            ? null
            : JsonParse.asString(json['image_url'], 'image_url', json),
      );
    } catch (e, st) {
      debugPrint(
        '🔥 Error while parsing PartnerInfo.fromJson: $e\njson: $json\n$st',
      );
      rethrow;
    }
  }
}
