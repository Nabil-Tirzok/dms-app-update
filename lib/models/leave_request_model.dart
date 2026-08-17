import 'package:dms_app/utils/json_parse.dart';
import 'package:flutter/painting.dart'; // Adjust path if needed

import 'package:flutter/material.dart';

enum LeaveState {
  all('', "All", Color(0xFFFFFFFF), Color(0xFFFFFFFF)),
  draft("draft", "Draft", Color(0xFF4B5563), Color(0xFFF3F4F6)),
  confirm("confirm", "Pending", Color(0xFFB45309), Color(0xFFFEF3C7)),
  validate(
    "validate",
    "Approved",
    Color(0xFF15803D),
    Color(0xFFDCFCE7),
    aliases: ['validate1'],
  ),
  refused("refuse", "Rejected", Color(0xFFB91C1C), Color(0xFFFEE2E2)),
  unknown("unknown", "Unknown", Color(0xFF4B5563), Color(0xFFF1F5F9));

  final String? value;
  final String displayValue;
  final Color color;
  final Color bgColor;
  final List<String> aliases;

  const LeaveState(
    this.value,
    this.displayValue,
    this.color,
    this.bgColor, {
    this.aliases = const [],
  });

  static LeaveState fromValue(String? value) {
    if (value == null || value.isEmpty) return LeaveState.unknown;
    final normalized = value.toLowerCase();

    return LeaveState.values.firstWhere(
      // Checks both the primary value AND any alternate names in aliases
      (e) => e.value == normalized || e.aliases.contains(normalized),
      orElse: () => LeaveState.unknown,
    );
  }
}

class LeaveRequestModel {
  final int? id;
  final String? name;
  final String? holidayStatusId;
  final DateTime? dateFrom;
  final DateTime? dateTo;
  final double? numberOfDays;
  final LeaveState? state;
  final String? description;
  final DateTime? appliedOnDate;
  final String? coverImageUrl;
  final DateTime? approvedOn;
  final String? approvedBy;

  LeaveRequestModel({
    this.id,
    this.name,
    this.holidayStatusId,
    this.dateFrom,
    this.dateTo,
    this.numberOfDays,
    this.state,
    this.description,
    this.appliedOnDate,
    this.coverImageUrl,
    this.approvedOn,
    this.approvedBy,
  });

  factory LeaveRequestModel.fromJson(Map<String, dynamic> json) {
    return LeaveRequestModel(
      id: JsonParse.asInt(json['id'], 'id', json),
      name: JsonParse.asString(json['name'], 'name', json),
      holidayStatusId: JsonParse.asString(
        json['holiday_status_id'],
        'holiday_status_id',
        json,
      ),
      dateFrom: JsonParse.asDateTime(json['date_from'], 'date_from', json),
      dateTo: JsonParse.asDateTime(json['date_to'], 'date_to', json),
      numberOfDays: JsonParse.asDouble(
        json['number_of_days'],
        'number_of_days',
        json,
      ),
      state: LeaveState.fromValue(
        JsonParse.asString(json['state'], 'state', json),
      ),
      description: JsonParse.asString(json['description'], 'description', json),
      appliedOnDate: JsonParse.asDateTime(
        json['applied_on_date'],
        'applied_on_date',
        json,
      ),
      approvedOn: JsonParse.asDateTime(
        json['approved_on'],
        'approved_on',
        json,
      ),
      coverImageUrl: JsonParse.asString(
        json['cover_image_url'],
        'cover_image_url',
        json,
      ),
      approvedBy: JsonParse.asString(json['approved_by'], 'approved_by', json),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'holiday_status_id': holidayStatusId,
      'date_from': dateFrom,
      'date_to': dateTo,
      'number_of_days': numberOfDays,
      'state': state,
      'description': description,
      'applied_on_date': appliedOnDate,
      'cover_image_url': coverImageUrl,
    };
  }

  static List<LeaveRequestModel> fromList(dynamic json) {
    if (json == null || json is! List) return [];

    return json
        .map((item) => LeaveRequestModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
