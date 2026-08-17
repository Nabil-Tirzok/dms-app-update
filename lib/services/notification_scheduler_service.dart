import 'dart:convert';
import 'dart:io';
import 'package:dms_app/utils/notification_tasks.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tzdata;

typedef OnNotificationTap = void Function(String? payload);

class NotificationService {
  NotificationService._internal();
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;

  String? _pendingLaunchPayload;

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  OnNotificationTap? onNotificationTap;

  // key prefix in SharedPreferences for persistency
  static const String _kStoredRepeatsKey = 'nlp_repeating_series';

  // how many occurrences to schedule ahead per series (iOS limit ~64)
  static const int _kMaxPreSchedulePerSeries = 64;

  Future<void> init(OnNotificationTap onTap) async {
    onNotificationTap = onTap;

    // timezone initialization
    tzdata.initializeTimeZones();

    // Android init
    const AndroidInitializationSettings androidInit =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    // iOS init
    const DarwinInitializationSettings iosInit = DarwinInitializationSettings(
      requestSoundPermission: true,
      requestBadgePermission: true,
      requestAlertPermission: true,
    );

    const InitializationSettings initSettings = InitializationSettings(
      android: androidInit,
      iOS: iosInit,
    );

    await _plugin.initialize(
      settings: initSettings,
      onDidReceiveNotificationResponse: (NotificationResponse resp) {
        onNotificationTap?.call(resp.payload);
      },
    );

    // platform specific permission requests
    if (Platform.isAndroid) {
      final androidImpl = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      await androidImpl?.requestNotificationsPermission();
    } else if (Platform.isIOS) {
      await _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >()
          ?.requestPermissions(alert: true, badge: true, sound: true);
    }

    // Handle app launch from a notification
    await _handleLaunchPayloadIfAny();

    // Reschedule persisted repeating series (if any)
    await _reschedulePersistedSeries();
  }

  Future<void> _handleLaunchPayloadIfAny() async {
    final NotificationAppLaunchDetails? details = await _plugin
        .getNotificationAppLaunchDetails();

    if (details != null && details.didNotificationLaunchApp) {
      // cache it, do NOT call onNotificationTap here
      _pendingLaunchPayload = details.notificationResponse?.payload;
      if (kDebugMode) {
        print('Cached launch payload: $_pendingLaunchPayload');
      }
    }
  }

  String? consumePendingLaunchPayload() {
    final payload = _pendingLaunchPayload;
    _pendingLaunchPayload = null;
    return payload;
  }

  // -------------------------
  // Public API for user
  // -------------------------

  /// Start a repeating series that fires every [minutes] minutes.
  /// [seriesId] is a logical id string (must be unique per repeating series).
  /// [title]/[body] are used for each notification instance.
  Future<void> startRepeatingForSeries({
    required RepeatingSeries series,
    int? minutes, // overrides default
    String? title,
    String? body,
    String? action, // a logical action name that will be delivered on tap
    Map<String, dynamic>? data, // optional structured data to pass along
  }) async {
    final useMinutes = minutes ?? series.defaultMinutes;
    final useTitle = title ?? series.defaultTitle;
    final useBody = body ?? series.defaultBody;
    final useAction = action ?? series.defaultAction;

    // Build structured payload so taps are descriptive
    final payloadMap = <String, dynamic>{
      'series': series.name,
      'action': useAction,
      'data':
          data ??
          {
            'id': series.id,
            'defaultMinutes': series.defaultMinutes,
            'defaultTitle': series.defaultTitle,
            'defaultBody': series.defaultBody,
            'defaultAction': series.defaultAction,
          },
    };
    final payloadJson = jsonEncode(payloadMap);

    // Persist by enum name (keeps compatibility with your existing prefs format,
    // but we use the enum name as the key).
    final prefs = await SharedPreferences.getInstance();
    final Map<String, dynamic> seriesMap = _getPersistedSeriesMap(prefs)
      ..[series.name] = {
        'minutes': useMinutes,
        'title': useTitle,
        'body': useBody,
        'payload': payloadJson,
        'payloadAction': useAction,
        'startedAt': DateTime.now().toIso8601String(),
      };
    await prefs.setString(_kStoredRepeatsKey, jsonEncode(seriesMap));

    // schedule next batch; reuse your existing scheduling helper but pass
    // the JSON payload we constructed.
    await _scheduleUpcomingOccurrencesForSeries(
      series.name,
      useMinutes,
      useTitle,
      useBody,
      payloadJson,
      maxInstances: _kMaxPreSchedulePerSeries,
    );
  }

  /// Stop a repeating series and cancel scheduled occurrences for that series.
  Future<void> stopRepeating(String seriesId) async {
    final prefs = await SharedPreferences.getInstance();
    final Map<String, dynamic> map = _getPersistedSeriesMap(prefs);

    if (!map.containsKey(seriesId)) return;

    // cancel all pending notifications with ids derived from series id
    final base = _seriesIdToBaseInt(seriesId);
    final List<PendingNotificationRequest> pending = await _plugin
        .pendingNotificationRequests();
    for (final p in pending) {
      if (_isIdBelongToSeries(p.id, base)) {
        await _plugin.cancel(id: p.id);
      }
    }

    // remove persisted config
    map.remove(seriesId);
    await prefs.setString(_kStoredRepeatsKey, jsonEncode(map));
  }

  Future<void> stopRepeatingForSeries(RepeatingSeries series) async {
    final seriesId = series.name;

    final prefs = await SharedPreferences.getInstance();
    final Map<String, dynamic> map = _getPersistedSeriesMap(prefs);

    if (!map.containsKey(seriesId)) return;

    // cancel all pending notifications with ids derived from series id
    final base = _seriesIdToBaseInt(seriesId);
    final List<PendingNotificationRequest> pending = await _plugin
        .pendingNotificationRequests();

    for (final p in pending) {
      if (_isIdBelongToSeries(p.id, base)) {
        await _plugin.cancel(id: p.id);
      }
    }

    // remove persisted config
    map.remove(seriesId);
    await prefs.setString(_kStoredRepeatsKey, jsonEncode(map));
  }

  /// Cancel all notifications and clear all stored series
  Future<void> cancelAllAndClear() async {
    await _plugin.cancelAll();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kStoredRepeatsKey);
  }

  // -------------------------
  // Internal helpers
  // -------------------------

  /// schedule next [maxInstances] occurrences for a single repeating series
  Future<void> _scheduleUpcomingOccurrencesForSeries(
    String seriesId,
    int minutes,
    String title,
    String body,
    String? payload, {
    int maxInstances = _kMaxPreSchedulePerSeries,
  }) async {
    // compute start point: now
    final now = tz.TZDateTime.now(tz.local);

    // create notification channel on Android (id derived from series)
    if (Platform.isAndroid) {
      final androidImpl = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      final channelId = 'series_${_seriesIdToBaseInt(seriesId)}';
      final channel = AndroidNotificationChannel(
        channelId,
        'Repeating ($seriesId)',
        description: 'Repeating notifications for series $seriesId',
        importance: Importance.max,
      );
      await androidImpl?.createNotificationChannel(channel);
    }

    // schedule the next N occurrences
    for (int i = 0; i < maxInstances; i++) {
      final scheduledTime = now.add(Duration(minutes: minutes * (i + 1)));

      // build per-instance id: base + index
      final int id = _seriesIdToBaseInt(seriesId) + i;

      try {
        await _plugin.zonedSchedule(
          id: id,
          title: title,
          body: body,
          scheduledDate: scheduledTime,
          notificationDetails: NotificationDetails(
            android: AndroidNotificationDetails(
              'series_${_seriesIdToBaseInt(seriesId)}',
              'Repeating ($seriesId)',
              channelDescription:
                  'Repeating notifications for series $seriesId',
              importance: Importance.max,
              priority: Priority.high,
            ),
            iOS: const DarwinNotificationDetails(
              presentAlert: true,
              presentBadge: true,
              presentSound: true,
            ),
          ),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          payload: payload,
        );
      } catch (e) {
        if (kDebugMode) {
          print('Failed to schedule id=$id: $e. Falling back to inexact.');
        }

        await _plugin.zonedSchedule(
          id: id,
          title: title,
          body: body,
          scheduledDate: scheduledTime,
          notificationDetails: NotificationDetails(
            android: AndroidNotificationDetails(
              'series_${_seriesIdToBaseInt(seriesId)}',
              'Repeating ($seriesId)',
              channelDescription:
                  'Repeating notifications for series $seriesId',
              importance: Importance.max,
              priority: Priority.high,
            ),
            iOS: const DarwinNotificationDetails(),
          ),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          payload: payload,
        );
      }
    }
  }

  /// read persisted map from SharedPreferences
  Map<String, dynamic> _getPersistedSeriesMap(SharedPreferences prefs) {
    final s = prefs.getString(_kStoredRepeatsKey);
    if (s == null || s.isEmpty) return {};
    try {
      return jsonDecode(s) as Map<String, dynamic>;
    } catch (_) {
      return {};
    }
  }

  /// Convert a string series id into a deterministic integer base
  /// We map to a safe integer range and leave room for appended indices.
  int _seriesIdToBaseInt(String seriesId) {
    // simple hash -> int (keep under 1e6)
    final int h = seriesId.runes.fold(0, (prev, r) => prev + r) % 100000;
    return (h * 1000); // leave 1000 slots for instances (0..999)
  }

  bool _isIdBelongToSeries(int id, int base) {
    return id >= base && id < base + 1000;
  }

  /// Called at init to reschedule all persisted series (e.g. app start or boot receiver)
  Future<void> _reschedulePersistedSeries() async {
    final prefs = await SharedPreferences.getInstance();
    final map = _getPersistedSeriesMap(prefs);

    if (map.isEmpty) return;

    // Cancel stale previously scheduled notifications for these series
    final pending = await _plugin.pendingNotificationRequests();
    for (final entry in map.entries) {
      final seriesId = entry.key;
      final cfg = Map<String, dynamic>.from(entry.value);
      final int minutes = cfg['minutes'] as int;
      final String title = cfg['title'] as String;
      final String body = cfg['body'] as String;
      final String? payload = cfg['payload'] as String?;
      final base = _seriesIdToBaseInt(seriesId);

      // Remove pending notifications that belong to this series (we will reschedule)
      for (final p in pending) {
        if (_isIdBelongToSeries(p.id, base)) {
          await _plugin.cancel(id: p.id);
        }
      }

      // Schedule upcoming occurrences again (those in the future)
      await _scheduleUpcomingOccurrencesForSeries(
        seriesId,
        minutes,
        title,
        body,
        payload,
        maxInstances: _kMaxPreSchedulePerSeries,
      );
    }
  }

  /// Utility: get list of active stored series (for UI)
  Future<Map<String, Map<String, dynamic>>> getActiveSeries() async {
    final prefs = await SharedPreferences.getInstance();
    final map = _getPersistedSeriesMap(prefs);
    return map.map((k, v) => MapEntry(k, Map<String, dynamic>.from(v)));
  }

  /// Utility: check if a given series is registered
  Future<bool> isSeriesActive(String seriesId) async {
    final prefs = await SharedPreferences.getInstance();
    final map = _getPersistedSeriesMap(prefs);
    return map.containsKey(seriesId);
  }
}
