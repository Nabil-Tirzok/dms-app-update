import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

class LocationService {
  Future<bool> isLocationServiceEnabled() async {
    return await Geolocator.isLocationServiceEnabled();
  }

  Future<LocationPermissionResult> requestLocationPermission() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      debugPrint('📍 Location services are disabled');
      return LocationPermissionResult(
        hasPermission: false,
        shouldOpenSettings: true,
        isServiceDisabled: true,
      );
    }

    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        debugPrint('📍 Location permission denied by user');
        return LocationPermissionResult(
          hasPermission: false,
          shouldOpenSettings: false,
          isDenied: true,
        );
      }
    }

    if (permission == LocationPermission.deniedForever) {
      debugPrint(
        '📍 Location permission denied forever - user must enable in settings',
      );
      return LocationPermissionResult(
        hasPermission: false,
        shouldOpenSettings: true,
        isDeniedForever: true,
      );
    }

    bool hasPermission =
        permission == LocationPermission.whileInUse ||
        permission == LocationPermission.always;

    return LocationPermissionResult(
      hasPermission: hasPermission,
      shouldOpenSettings: false,
    );
  }

  Future<Position?> getCurrentPosition({
    bool autoOpenSettings = true,
    bool forceLocationManager = false,
  }) async {
    try {
      final permissionResult = await requestLocationPermission();

      if (!permissionResult.hasPermission) {
        if (autoOpenSettings && permissionResult.shouldOpenSettings) {
          if (permissionResult.isServiceDisabled) {
            await openLocationSettings();
          } else if (permissionResult.isDeniedForever) {
            await openAppSettings();
          }
        }
        return null;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: AndroidSettings(
          accuracy: LocationAccuracy.best,
          timeLimit: const Duration(seconds: 30),
          forceLocationManager: forceLocationManager,
        ),
      );

      debugPrint('📍 Location service enabled: ''${await Geolocator.isLocationServiceEnabled()}');

      debugPrint('📍 Permission: ${await Geolocator.checkPermission()}');

      debugPrint('📍 Requesting current position...');

      final age = DateTime.now().difference(position.timestamp);

      debugPrint('📍 Latitude: ${position.latitude}');
      debugPrint('📍 Longitude: ${position.longitude}');
      debugPrint('📍 Location timestamp: ${position.timestamp}');
      debugPrint('📍 Location age: ${age.inSeconds} seconds');

      if (age > const Duration(seconds: 15)) {
        debugPrint('⚠️ Android returned a potentially stale location');
      }

      return position;
    } on TimeoutException catch (e) {
      debugPrint('📍 Location timeout: $e');
      return null;
    } on LocationServiceDisabledException catch (e) {
      debugPrint('📍 Location service disabled: $e');
      if (autoOpenSettings) await openLocationSettings();
      return null;
    } on PermissionDeniedException catch (e) {
      debugPrint('📍 Permission denied: $e');
      if (autoOpenSettings) await openAppSettings();
      return null;
    } catch (e) {
      debugPrint('📍 Location error: $e');
      return null;
    }
  }

  Future<Position?> getCurrentOrLastKnownPosition({
    bool autoOpenSettings = true,
  }) async {
    try {
      Position? position = await getCurrentPosition(
        autoOpenSettings: autoOpenSettings,
      );
      if (position != null) return position;

      Position? lastKnown = await Geolocator.getLastKnownPosition();
      if (lastKnown != null) {
        debugPrint(
          '📍 Using last known location: ${lastKnown.latitude}, ${lastKnown.longitude}',
        );
        return lastKnown;
      }

      return null;
    } catch (e) {
      debugPrint('📍 Error getting location: $e');
      return null;
    }
  }

  Future<bool> openAppSettings() async {
    try {
      return await Geolocator.openAppSettings();
    } catch (e) {
      debugPrint('📍 Failed to open app settings: $e');
      return false;
    }
  }

  Future<bool> openLocationSettings() async {
    try {
      return await Geolocator.openLocationSettings();
    } catch (e) {
      debugPrint('📍 Failed to open location settings: $e');
      return false;
    }
  }

  Future<LocationPermission> getPermissionStatus() async {
    return await Geolocator.checkPermission();
  }

  Future<bool> hasLocationPermission() async {
    LocationPermission permission = await Geolocator.checkPermission();
    return permission == LocationPermission.whileInUse ||
        permission == LocationPermission.always;
  }

  Stream<Position> getPositionStream({
    LocationAccuracy accuracy = LocationAccuracy.high,
    int distanceFilter = 10,
  }) {
    const LocationSettings locationSettings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 10,
    );

    return Geolocator.getPositionStream(locationSettings: locationSettings);
  }
}

class LocationPermissionResult {
  final bool hasPermission;
  final bool shouldOpenSettings;
  final bool isServiceDisabled;
  final bool isDenied;
  final bool isDeniedForever;

  LocationPermissionResult({
    required this.hasPermission,
    required this.shouldOpenSettings,
    this.isServiceDisabled = false,
    this.isDenied = false,
    this.isDeniedForever = false,
  });
}
