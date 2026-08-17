import 'package:dms_app/models/auth_info.dart';
import 'package:dms_app/utils/json_parse.dart';
import 'package:dms_app/utils/string_utils.dart';
import 'package:flutter/cupertino.dart';

class Partner {
  final int? id;
  final String? name;
  final String? shopName;
  final String? address;
  final String? phone;
  final double? latitude;
  final double? longitude;
  final UserRole? userRole;
  final String? imageUrl;

  Partner({
    this.id,
    this.name,
    this.shopName,
    this.address,
    this.phone,
    this.latitude,
    this.longitude,
    this.userRole,
    this.imageUrl,
  });

  factory Partner.fromJson(Map<String, dynamic> json) {
    try {
      return Partner(
        id: JsonParse.asInt(json['id'], 'partner.id', json),
        name: JsonParse.asString(json['name'], 'partner.name', json),
        shopName: JsonParse.asString(
          json['shop_name'],
          'partner.shop_name',
          json,
        ),
        address: addressFormatter(
          JsonParse.asString(json['address'], 'partner.address', json),
        ),
        phone: JsonParse.asString(json['phone'], 'partner.phone', json),
        latitude: JsonParse.asDouble(
          json['latitude'],
          'partner.latitude',
          json,
        ),
        longitude: JsonParse.asDouble(
          json['longitude'],
          'partner.longitude',
          json,
        ),
        imageUrl: JsonParse.asString(
          json['image_url'],
          'partner.image_url',
          json,
        ),
        userRole: UserRole.fromValue(
          JsonParse.asString(json["depot_type"], "depot_type", json),
        ),
      );
    } catch (e, st) {
      debugPrint('🔥 Error parsing Partner.fromJson: $e\njson: $json\n$st');
      rethrow;
    }
  }
}
