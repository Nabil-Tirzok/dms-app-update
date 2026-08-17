import 'package:dms_app/models/auth_info.dart';
import 'package:dms_app/utils/json_parse.dart';
import 'package:dms_app/utils/string_utils.dart';
import 'package:flutter/foundation.dart';

class PartnerDetailedInfo {
  final int? id;
  final String? name;
  final String? shopName;
  final String? address;
  final String? mobile;
  final String? additionalContact;
  final String? depotType;
  final String? postcodeDisplay;
  final int? postcodeId;
  final String? districtName;
  final double? totalDueAmount;
  final DateTime? lastPaymentDate;
  final double? latitude;
  final double? longitude;
  final String? imageUrl;
  final UserRole? appRole;

  const PartnerDetailedInfo({
    this.id,
    this.name,
    this.shopName,
    this.address,
    this.mobile,
    this.additionalContact,
    this.depotType,
    this.postcodeDisplay,
    this.postcodeId,
    this.districtName,
    this.totalDueAmount,
    this.lastPaymentDate,
    this.latitude,
    this.longitude,
    this.imageUrl,
    this.appRole,
  });

  factory PartnerDetailedInfo.fromJson(Map<String, dynamic> json) {
    try {
      return PartnerDetailedInfo(
        id: JsonParse.asInt(json['id'], 'id', json),
        name: JsonParse.asString(json['name'], 'name', json),
        shopName: JsonParse.asString(json['shop_name'], 'shop_name', json),
        address: addressFormatter(
          JsonParse.asString(json['address'], 'address', json),
        ),
        mobile: JsonParse.asString(json['mobile'], 'mobile', json),
        additionalContact: JsonParse.asString(
          json['additional_contact'],
          'additional_contact',
          json,
        ),
        depotType: JsonParse.asString(json['depot_type'], 'depot_type', json),
        appRole: UserRole.fromValue(json['depot_type']),
        postcodeDisplay: JsonParse.asString(
          json['postcode_display'],
          'postcode_display',
          json,
        ),
        postcodeId: JsonParse.asInt(json['postcode_id'], 'postcode_id', json),
        districtName: JsonParse.asString(
          json['district_name'],
          'district_name',
          json,
        ),
        totalDueAmount: JsonParse.asDouble(
          json['total_due_amount'],
          'total_due_amount',
          json,
        ),
        lastPaymentDate: JsonParse.asDateTime(
          json['last_payment_date'],
          'last_payment_date',
          json,
        ),
        latitude: JsonParse.asDouble(json['latitude'], 'latitude', json),
        longitude: JsonParse.asDouble(json['longitude'], 'longitude', json),
        imageUrl: JsonParse.asString(json['image_url'], 'imageUrl', json),
      );
    } catch (e, st) {
      debugPrint('🔥 Error parsing Partner.fromJson: $e\njson: $json\n$st');
      rethrow;
    }
  }

  PartnerDetailedInfo copyWith({
    int? id,
    String? name,
    String? shopName,
    String? address,
    String? mobile,
    String? depotType,
    String? postcodeDisplay,
    int? postcodeId,
    String? districtName,
  }) {
    return PartnerDetailedInfo(
      id: id ?? this.id,
      name: name ?? this.name,
      shopName: shopName ?? this.shopName,
      address: address ?? this.address,
      mobile: mobile ?? this.mobile,
      depotType: depotType ?? this.depotType,
      postcodeDisplay: postcodeDisplay ?? this.postcodeDisplay,
      postcodeId: postcodeId ?? this.postcodeId,
      districtName: districtName ?? this.districtName,
    );
  }
}
