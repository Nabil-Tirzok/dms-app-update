import 'package:flutter/foundation.dart';

class JsonParse {
  static int? asInt(
    dynamic value,
    String fieldName,
    Map<String, dynamic> fullJson,
  ) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) {
      final i = int.tryParse(value);
      if (i != null) return i;
      final d = double.tryParse(value);
      if (d != null) return d.toInt();
    }
    _warn(fieldName, value, fullJson, 'int');
    return null;
  }

  static double? asDouble(
    dynamic value,
    String fieldName,
    Map<String, dynamic> fullJson,
  ) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is num) return value.toDouble();
    if (value is String) {
      final d = double.tryParse(value);
      if (d != null) return d;
    }
    _warn(fieldName, value, fullJson, 'double');
    return null;
  }

  static String? asString(
    dynamic value,
    String fieldName,
    Map<String, dynamic> fullJson,
  ) {
    if (value == null) return null;
    if (value is String) return value;
    if (value is num || value is bool) return value.toString();
    _warn(fieldName, value, fullJson, 'String');
    return null;
  }

  static bool? asBool(
    dynamic value,
    String fieldName,
    Map<String, dynamic> fullJson,
  ) {
    if (value == null) return null;
    if (value is bool) return value;
    if (value is int) return value != 0;
    if (value is String) {
      final v = value.toLowerCase();
      if (v == 'true' || v == '1') return true;
      if (v == 'false' || v == '0') return false;
    }
    _warn(fieldName, value, fullJson, 'bool');
    return null;
  }

  static DateTime? asDateTime(
    dynamic value,
    String fieldName,
    Map<String, dynamic> fullJson,
  ) {
    if (value == null) return null;

    if (value is DateTime) {
      return value.isUtc ? value.toLocal() : value;
    }

    if (value is String) {
      final dt = DateTime.tryParse(value);
      if (dt != null) {
        return dt.isUtc ? dt.toLocal() : dt;
      }

      final i = int.tryParse(value);
      if (i != null) {
        return DateTime.fromMillisecondsSinceEpoch(i).toLocal();
      }
    }

    if (value is int) {
      if (value > 100000000000) {
        return DateTime.fromMillisecondsSinceEpoch(value).toLocal();
      } else {
        return DateTime.fromMillisecondsSinceEpoch(value * 1000).toLocal();
      }
    }

    _warn(fieldName, value, fullJson, 'DateTime');
    return null;
  }

  static List<T>? asList<T>(
    dynamic value,
    String fieldName,
    Map<String, dynamic> fullJson,
  ) {
    if (value == null) return null;
    if (value is List) {
      return List<T>.from(value);
    }
    _warn(fieldName, value, fullJson, 'List');
    return null;
  }

  static Map<String, dynamic>? asMap(
    dynamic value,
    String fieldName,
    Map<String, dynamic> fullJson,
  ) {
    if (value == null) return null;

    if (value is Map<String, dynamic>) {
      return value;
    }

    // Odoo-style false for empty relational fields
    if (value == false) return null;

    _warn(fieldName, value, fullJson, 'Map<String, dynamic>');
    return null;
  }

  static void _warn(
    String field,
    dynamic value,
    Map<String, dynamic> fullJson,
    String expected,
  ) {
    debugPrint(
      '⚠️ JSON parse warning: field "$field" expected <$expected> but got '
      '${value.runtimeType}: $value\nfull json: $fullJson',
    );
  }
}
