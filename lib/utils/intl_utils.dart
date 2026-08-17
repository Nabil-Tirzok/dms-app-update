import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class IntlUtils {
  static String formatIndian(num? number) {
    if (number == null) return "";
    final formatter = NumberFormat("#,##,###");
    return formatter.format(number);
  }

  static String formatIndianDouble(num? number) {
    if (number == null) return "";
    final formatter = NumberFormat("#,##,###0.00");
    return formatter.format(number);
  }

  static String? formatDeliveryDate(DateTime? date) {
    if (date == null) return null;
    return DateFormat('yyyy-MM-dd').format(date);
  }

  static String? formatHumanReadableTime(DateTime? date) {
    if (date == null) return null;
    return DateFormat.jm().format(date);
  }

  static String? formatHhMm(DateTime? date) {
    if (date == null) return null;
    return DateFormat('hh:mm').format(date);
  }

  static String? formatAmPm(DateTime? date) {
    if (date == null) return null;
    return DateFormat('a').format(date);
  }

  static String? formatHhMmAmPm(DateTime? date) {
    if (date == null) return null;
    return DateFormat('hh:mm a').format(date);
  }

  static String? formatHumanReadableTimeFromString(
    dynamic date,
    String? format,
  ) {
    if (date == null || format == null || format.isEmpty) {
      return null;
    }

    DateTime? parsedDate;

    if (date is DateTime) {
      parsedDate = date;
    } else if (date is String && date.isNotEmpty) {
      try {
        parsedDate = DateTime.parse(date);
      } catch (_) {
        return null;
      }
    } else {
      return null;
    }

    try {
      return DateFormat(format).format(parsedDate);
    } catch (_) {
      return null;
    }
  }

  static String formatMinutesToHoursAndMinutes(double totalMinutes) {
    final hours = totalMinutes ~/ 60;
    final minutes = (totalMinutes % 60).round();
    return '$hours h $minutes m';
  }

  static DateTime? parseDateFromString(dynamic value) {
    if (value == null) return null;

    if (value is String && value.trim().isNotEmpty) {
      try {
        return DateTime.parse(value.replaceFirst(' ', 'T'));
      } catch (_) {
        return null;
      }
    }

    return null;
  }

  static Duration? getRoundedDuration(DateTime? startTime) {
    if (startTime == null) return null;

    final now = DateTime.now();
    final difference = now.difference(startTime);

    // Round seconds up to minutes
    int totalMinutes = difference.inMinutes;
    if (difference.inSeconds % 60 != 0) {
      totalMinutes += 1; // round up if there are leftover seconds
    }

    int hours = totalMinutes ~/ 60;
    int minutes = totalMinutes % 60;

    return Duration(hours: hours, minutes: minutes);
  }

  static Duration? getDurationWithSeconds(DateTime? startTime) {
    if (startTime == null) return null;

    final now = DateTime.now();
    return now.difference(startTime);
  }

  static String formatRelativeDateTime(
    DateTime? dateTime,
    BuildContext context,
  ) {
    if (dateTime == null) return "";

    final local = dateTime.toLocal();
    final now = DateTime.now();

    final today = DateTime(now.year, now.month, now.day);
    final targetDay = DateTime(local.year, local.month, local.day);

    final dayDifference = today.difference(targetDay).inDays;

    // Today → show localized time
    if (dayDifference == 0) {
      return TimeOfDay.fromDateTime(local).format(context);
    }

    // Yesterday
    if (dayDifference == 1) {
      return 'Yesterday';
    }

    // Older
    return '$dayDifference days ago';
  }
}
