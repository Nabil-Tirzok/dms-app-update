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

  Future<Position?> getCurrentPosition({bool autoOpenSettings = true}) async {
    try {
      LocationPermissionResult permissionResult =
          await requestLocationPermission();

      if (!permissionResult.hasPermission) {
        if (autoOpenSettings && permissionResult.shouldOpenSettings) {
          if (permissionResult.isServiceDisabled) {
            debugPrint('📍 Opening location settings to enable GPS');
            await openLocationSettings();
          } else if (permissionResult.isDeniedForever) {
            debugPrint('📍 Opening app settings to enable location permission');
            await openAppSettings();
          }
        }
        return null;
      }

      Position position = await Geolocator.getCurrentPosition(
        locationSettings: AndroidSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
          forceLocationManager: false,
        ),
      );

      debugPrint(
        '📍 Location acquired: ${position.latitude}, ${position.longitude}',
      );
      return position;
    } on TimeoutException catch (e) {
      debugPrint('📍 Location timeout: $e');
      return null;
    } on LocationServiceDisabledException catch (e) {
      debugPrint('📍 Location service disabled: $e');
      if (autoOpenSettings) {
        await openLocationSettings();
      }
      return null;
    } on PermissionDeniedException catch (e) {
      debugPrint('📍 Permission denied: $e');
      if (autoOpenSettings) {
        await openAppSettings();
      }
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
