import 'dart:io';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:latlong2/latlong.dart'; // Using this instead of google_maps_flutter

class MapLauncher {
  // Private constructor to prevent instantiation
  MapLauncher._();

  /// Launches Google Maps navigation to the [destination].
  /// If Google Maps is not installed, opens the Play Store / App Store.
  static Future<void> openMap(LatLng destination) async {
    Uri googleMapsUrl;
    Uri storeUrl;

    // 1. Android Configuration
    if (Platform.isAndroid) {
      // Use the 'google.navigation' intent for turn-by-turn navigation
      // mode=d (driving), mode=w (walking), mode=b (bicycling)
      final query =
          'google.navigation:q=${destination.latitude},${destination.longitude}&mode=d';
      googleMapsUrl = Uri.parse(query);

      // Play Store URL for Google Maps
      storeUrl = Uri.parse('market://details?id=com.google.android.apps.maps');
    }
    // 2. iOS Configuration
    else if (Platform.isIOS) {
      // Use the 'comgooglemaps' scheme
      final query =
          'comgooglemaps://?daddr=${destination.latitude},${destination.longitude}&directionsmode=driving';
      googleMapsUrl = Uri.parse(query);

      // App Store URL for Google Maps
      storeUrl = Uri.parse(
        'https://apps.apple.com/us/app/google-maps/id585027354',
      );
    }
    // 3. Fallback (Web)
    else {
      final query =
          'https://www.google.com/maps/dir/?api=1&destination=${destination.latitude},${destination.longitude}&travelmode=driving';
      googleMapsUrl = Uri.parse(query);
      storeUrl = googleMapsUrl;
    }

    // 4. Launch Logic
    try {
      if (await canLaunchUrl(googleMapsUrl)) {
        await launchUrl(googleMapsUrl, mode: LaunchMode.externalApplication);
      } else {
        // If app not found, open the Store
        debugPrint('Google Maps app not found, opening store...');
        if (await canLaunchUrl(storeUrl)) {
          await launchUrl(storeUrl, mode: LaunchMode.externalApplication);
        } else {
          // Final Fallback: Open Google Maps in browser if store fails
          final webFallback = Uri.parse(
            'https://www.google.com/maps/dir/?api=1&destination=${destination.latitude},${destination.longitude}&travelmode=driving',
          );
          await launchUrl(webFallback, mode: LaunchMode.externalApplication);
        }
      }
    } catch (e) {
      debugPrint('Error launching map: $e');
    }
  }
}
