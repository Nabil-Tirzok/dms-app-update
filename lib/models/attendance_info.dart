import 'package:dms_app/utils/constants.dart';
import 'package:dms_app/utils/intl_utils.dart';
import 'package:dms_app/utils/json_parse.dart';
import 'package:flutter/cupertino.dart';

enum CheckinStatus { checkedIn, checkedOut, notCheckedInToday }

enum WorkStatus {
  halfDay("half", "Half Day", Color(0xFFD6A654)),
  present("full", "Present", Color(0xFF4DBF7D)),
  absent("absent", "Absent", Color(0xFFD32F2F));

  final String? value;
  final String displayValue;
  final Color color;

  const WorkStatus(this.value, this.displayValue, this.color);
  static WorkStatus? fromValue(String? value) {
    final status = value?.toLowerCase();
    return WorkStatus.values
        .where((s) => s.value == status)
        .cast<WorkStatus?>()
        .firstOrNull;
  }
}

class AttendanceInfo {
  final int id;
  final DateTime? checkIn;
  final DateTime? checkOut;
  final String checkinAddress;
  final String? checkoutAddress;
  final double checkinLatitude;
  final double? checkoutLatitude;
  final double checkinLongitude;
  final double? checkoutLongitude;
  final String checkinLocation;
  final String? checkoutLocation;
  final String? presentTime;
  final CheckinStatus checkinStatus;
  final String? recordRefDate;
  final WorkStatus? workStatus;

  const AttendanceInfo({
    required this.id,
    this.checkIn,
    this.checkOut,
    required this.checkinAddress,
    this.checkoutAddress,
    required this.checkinLatitude,
    this.checkoutLatitude,
    required this.checkinLongitude,
    this.checkoutLongitude,
    required this.checkinLocation,
    this.checkoutLocation,
    this.presentTime,
    this.recordRefDate,
    this.workStatus,
    this.checkinStatus = CheckinStatus.notCheckedInToday,
  });

  factory AttendanceInfo.fromJson(Map<String, dynamic> map) {
    final checkIn = JsonParse.asDateTime(map['check_in'], 'check_in', map);
    final checkOut = JsonParse.asDateTime(map['check_out'], 'check_out', map);

    final minutes = JsonParse.asDouble(
      map['present_time'],
      'present_time',
      map,
    );
    final formattedPresentTime = minutes != null
        ? IntlUtils.formatMinutesToHoursAndMinutes(minutes)
        : null;

    return AttendanceInfo(
      id: (map['id'] is int) ? map['id'] : int.tryParse("${map['id']}") ?? 0,
      checkIn: JsonParse.asDateTime(map['check_in'], 'check_in', map),
      checkOut: JsonParse.asDateTime(map['check_out'], 'check_out', map),
      checkinStatus: _resolveCheckinStatus(checkIn, checkOut),
      checkinAddress: map['checkin_address'] is String
          ? map['checkin_address']
          : '',
      checkoutAddress: map['checkout_address'] is String
          ? map['checkout_address']
          : null,
      checkinLatitude:
          JsonParse.asDouble(
            map['checkin_latitude'],
            'checkin_latitude',
            map,
          ) ??
          0.0,
      checkoutLatitude: JsonParse.asDouble(
        map['checkout_latitude'],
        'checkout_latitude',
        map,
      ),
      checkinLongitude:
          JsonParse.asDouble(
            map['checkin_longitude'],
            'checkin_longitude',
            map,
          ) ??
          0.0,
      checkoutLongitude: JsonParse.asDouble(
        map['checkout_longitude'],
        'checkout_longitude',
        map,
      ),
      checkinLocation:
          JsonParse.asString(
            map['checkin_location'],
            'checkin_location',
            map,
          ) ??
          '',
      checkoutLocation: JsonParse.asString(
        map['checkout_location'],
        'checkout_location',
        map,
      ),
      presentTime: formattedPresentTime,
      recordRefDate: map['date'] is String
          ? IntlUtils.formatHumanReadableTimeFromString(
              map['date'],
              Constants.ddMmmmYyyyDateFormat,
            )
          : null,
      workStatus: map['day_type'] is String
          ? WorkStatus.fromValue(map['day_type'])
          : null,
    );
  }

  static CheckinStatus _resolveCheckinStatus(
    DateTime? checkIn,
    DateTime? checkOut,
  ) {
    if (checkIn == null) {
      return CheckinStatus.notCheckedInToday;
    }

    // Always normalize to device local time
    final localCheckIn = checkIn.isUtc ? checkIn.toLocal() : checkIn;

    final localCheckOut = checkOut == null
        ? null
        : (checkOut.isUtc ? checkOut.toLocal() : checkOut);

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final checkInDay = DateTime(
      localCheckIn.year,
      localCheckIn.month,
      localCheckIn.day,
    );

    // Not checked in today
    if (checkInDay != today) {
      return CheckinStatus.notCheckedInToday;
    }

    // Checked in today but not checked out yet
    if (localCheckOut == null) {
      return CheckinStatus.checkedIn;
    }

    // Checked in & checked out today
    return CheckinStatus.checkedOut;
  }

  AttendanceInfo copyWith({
    int? id,
    DateTime? checkIn,
    DateTime? checkOut,
    String? checkinAddress,
    String? checkoutAddress,
    double? checkinLatitude,
    double? checkoutLatitude,
    double? checkinLongitude,
    double? checkoutLongitude,
    String? checkinLocation,
    String? checkoutLocation,
    CheckinStatus? checkinStatus,
    String? presentTime,
  }) {
    return AttendanceInfo(
      id: id ?? this.id,
      checkIn: checkIn ?? this.checkIn,
      checkOut: checkOut ?? this.checkOut,
      checkinAddress: checkinAddress ?? this.checkinAddress,
      checkoutAddress: checkoutAddress ?? this.checkoutAddress,
      checkinLatitude: checkinLatitude ?? this.checkinLatitude,
      checkoutLatitude: checkoutLatitude ?? this.checkoutLatitude,
      checkinLongitude: checkinLongitude ?? this.checkinLongitude,
      checkoutLongitude: checkoutLongitude ?? this.checkoutLongitude,
      checkinLocation: checkinLocation ?? this.checkinLocation,
      checkoutLocation: checkoutLocation ?? this.checkoutLocation,
      checkinStatus: checkinStatus ?? this.checkinStatus,
      presentTime: presentTime ?? this.presentTime,
    );
  }

  factory AttendanceInfo.initial() => const AttendanceInfo(
    id: 0,
    checkIn: null,
    checkOut: null,
    checkinAddress: '',
    checkoutAddress: '',
    checkinLatitude: 0.0,
    checkoutLatitude: null,
    checkinLongitude: 0.0,
    checkoutLongitude: null,
    checkinLocation: '',
    checkoutLocation: '',
    checkinStatus: CheckinStatus.notCheckedInToday,
  );
}
