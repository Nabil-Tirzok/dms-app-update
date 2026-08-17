import 'dart:convert';

import 'package:dms_app/utils/api_keys.dart';
import 'package:dms_app/services/location_service.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter_google_maps_webservices/geocoding.dart';
import 'package:geocoding/geocoding.dart' as native_geocoding;
// ignore: depend_on_referenced_packages
import 'package:http/http.dart' as http;

class CompactLocationDisplay extends StatefulWidget {
  final LocationService locationService;
  final double height;
  final double width;
  final ValueChanged<bool> onMapLoaded;
  final ValueChanged<LatLng>? onLocationChanged;

  const CompactLocationDisplay({
    super.key,
    required this.locationService,
    this.height = 200,
    this.width = double.infinity,
    required this.onMapLoaded,
    this.onLocationChanged,
  });

  @override
  State<CompactLocationDisplay> createState() => _CompactLocationDisplayState();
}

class _CompactLocationDisplayState extends State<CompactLocationDisplay> {
  Position? _currentPosition;
  bool _isLoading = false;
  String? _errorMessage;
  String? _address;
  GoogleMapController? _mapController;

  @override
  void initState() {
    super.initState();
    _fetchLocation();
  }

  /// Fallback to native geocoding when Google Maps API is unavailable
  Future<void> _fallbackToNativeGeocoding(double lat, double lng) async {
    try {
      final placemarks = await native_geocoding.placemarkFromCoordinates(
        lat,
        lng,
      );

      if (placemarks.isNotEmpty) {
        final placemark = placemarks.first;
        final parts = <String>[];

        // Build address from available components
        if (placemark.street != null) parts.add(placemark.street!);
        if (placemark.subLocality != null) parts.add(placemark.subLocality!);
        if (placemark.locality != null) parts.add(placemark.locality!);
        if (placemark.administrativeArea != null) {
          parts.add(placemark.administrativeArea!);
        }

        final address = parts.join(', ');
        final cleaned = _cleanBDAddress(address);

        if (mounted) setState(() => _address = cleaned);
      }
    } catch (e) {
      debugPrint('Native geocoding failed: $e');
      if (mounted) {
        setState(() {
          _address =
              'Lat: ${lat.toStringAsFixed}, Long: ${lng.toStringAsFixed}';
        });
      }
    }
  }

  /// Get neighborhood/area name using Google Maps Geocoding API with result_type filter
  Future<String?> _getNeighborhoodFromCoords(double lat, double lng) async {
    try {
      final url = Uri.parse(
        'https://maps.googleapis.com/maps/api/geocode/json'
        '?latlng=$lat,$lng'
        '&result_type=neighborhood|sublocality|sublocality_level_1'
        '&key=${ApiKeys.mapsApiKey}',
      );

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data['status'] == 'OK' && data['results'] != null) {
          final results = data['results'] as List;

          if (results.isNotEmpty) {
            // Check first few results for neighborhood/area names
            for (var i = 0; i < results.length && i < 3; i++) {
              final components = results[i]['address_components'] as List;

              for (var comp in components) {
                final types = comp['types'] as List;
                final name = comp['long_name'] as String;

                // Look for neighborhood or sublocality
                if (types.contains('neighborhood') ||
                    types.contains('sublocality') ||
                    types.contains('sublocality_level_1')) {
                  // Skip if it's just "Dhaka" or "ঢাকা"
                  if (name != 'Dhaka' && name != 'ঢাকা') {
                    debugPrint('Found area: $name');
                    return name;
                  }
                }
              }
            }
          }
        }
      }
    } catch (e) {
      debugPrint('Neighborhood search failed: $e');
    }

    return null;
  }

  /// Get full address from coordinates
  Future<void> _getAddressFromCoordinates(double lat, double lng) async {
    ApiKeys.validate();

    if (ApiKeys.mapsApiKey.isEmpty) {
      debugPrint(
        'Google Maps API key missing — falling back to native geocoding',
      );
      return await _fallbackToNativeGeocoding(lat, lng);
    }

    try {
      // Get neighborhood/area name specifically
      final neighborhood = await _getNeighborhoodFromCoords(lat, lng);

      // Get full address from standard geocoding
      final geocoding = GoogleMapsGeocoding(apiKey: ApiKeys.mapsApiKey);
      final response = await geocoding.searchByLocation(
        Location(lat: lat, lng: lng),
      );

      if (response.isOkay && response.results.isNotEmpty) {
        String address = response.results.first.formattedAddress ?? '';

        // Insert neighborhood name if found and not already present
        if (neighborhood != null &&
            !address.toLowerCase().contains(neighborhood.toLowerCase())) {
          // Insert before "Dhaka" or at the end if "Dhaka" not found
          if (address.contains(', Dhaka')) {
            address = address.replaceFirst(', Dhaka', ', $neighborhood, Dhaka');
          } else {
            address = '$address, $neighborhood';
          }
        }

        final cleaned = _cleanBDAddress(address);
        if (mounted) setState(() => _address = cleaned);
        return;
      }
    } catch (e) {
      debugPrint('Google Maps API failed: $e');
    }

    // Fallback if all else fails
    await _fallbackToNativeGeocoding(lat, lng);
  }

  /// Clean up Bangladesh-specific address formatting
  String _cleanBDAddress(String address) {
    return address
        .replaceAll(RegExp(r'\s*,\s*Bangladesh$'), '')
        .replaceAll(RegExp(r'\bBD\b'), '')
        .replaceAll(RegExp(r'\bDhaka Division\b'), 'Dhaka')
        .replaceAll(RegExp(r',\s*,'), ',') // Remove duplicate commas
        .trim();
  }

  /// Fetch current location and address
  Future<void> _fetchLocation() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _address = null;
    });

    try {
      final position = await widget.locationService.getCurrentPosition(
        autoOpenSettings: false,
      );

      if (mounted) {
        setState(() {
          _currentPosition = position;
          _isLoading = false;
          widget.onMapLoaded(true);
          if (position != null && widget.onLocationChanged != null) {
            widget.onLocationChanged!(
              LatLng(position.latitude, position.longitude),
            );
          }
        });

        if (position != null) {
          // Get address from coordinates
          await _getAddressFromCoordinates(
            position.latitude,
            position.longitude,
          );

          // Animate camera to current position
          _mapController?.animateCamera(
            CameraUpdate.newLatLngZoom(
              LatLng(position.latitude, position.longitude),
              15,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Unable to get location';
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeData = Theme.of(context);
    final colorScheme = themeData.colorScheme;
    final textTheme = themeData.textTheme;

    return Container(
      height: widget.height,
      width: widget.width,
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha((0.1 * 255).round()),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: [
            // Map or placeholder
            if (_currentPosition != null)
              GoogleMap(
                initialCameraPosition: CameraPosition(
                  target: LatLng(
                    _currentPosition!.latitude,
                    _currentPosition!.longitude,
                  ),
                  zoom: 15,
                ),
                markers: {
                  Marker(
                    markerId: const MarkerId('current_location'),
                    position: LatLng(
                      _currentPosition!.latitude,
                      _currentPosition!.longitude,
                    ),
                    icon: BitmapDescriptor.defaultMarkerWithHue(
                      BitmapDescriptor.hueBlue,
                    ),
                  ),
                },
                myLocationEnabled: true,
                myLocationButtonEnabled: false,
                zoomControlsEnabled: false,
                mapToolbarEnabled: false,
                onMapCreated: (controller) {
                  _mapController = controller;
                },
              )
            else
              // Placeholder when location is not available
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      colorScheme.primaryContainer.withAlpha(
                        (0.3 * 255).round(),
                      ),
                      colorScheme.secondaryContainer.withAlpha(
                        (0.3 * 255).round(),
                      ),
                    ],
                  ),
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        _isLoading
                            ? Icons.location_searching
                            : Icons.location_on_outlined,
                        size: 64,
                        color: colorScheme.primary.withAlpha(
                          (0.5 * 255).round(),
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (_isLoading)
                        Text(
                          'Locating...',
                          style: textTheme.bodyMedium!.copyWith(
                            color: colorScheme.secondaryFixedDim,
                          ),
                        )
                      else if (_errorMessage != null)
                        Text(
                          _errorMessage!,
                          style: textTheme.bodyMedium!.copyWith(
                            color: colorScheme.error,
                          ),
                        ),
                    ],
                  ),
                ),
              ),

            // Location info overlay
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: colorScheme.surface,
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(16),
                    bottomRight: Radius.circular(16),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlpha((0.1 * 255).round()),
                      blurRadius: 8,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Your location is being captured automatically',
                      textAlign: TextAlign.center,
                      style: textTheme.bodySmall!.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),

                    if (_currentPosition != null) ...[
                      // Coordinates
                      Text(
                        'Lat: ${_currentPosition!.latitude.toStringAsFixed(6)} | Long: ${_currentPosition!.longitude.toStringAsFixed(6)}',
                        textAlign: TextAlign.center,
                        style: textTheme.bodySmall!.copyWith(
                          color: colorScheme.tertiaryFixed,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),

                      // Address
                      if (_address != null)
                        Text(
                          _address!,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodySmall!.copyWith(
                            color: colorScheme.tertiaryFixed,
                            fontWeight: FontWeight.w600,
                          ),
                        )
                      else
                        Text(
                          'Fetching address...',
                          textAlign: TextAlign.center,
                          style: textTheme.bodySmall!.copyWith(
                            color: colorScheme.secondaryFixedDim,
                          ),
                        ),
                    ] else ...[
                      Text(
                        _isLoading
                            ? 'Fetching location...'
                            : 'Location not available',
                        textAlign: TextAlign.center,
                        style: textTheme.bodySmall!.copyWith(
                          color: colorScheme.secondaryFixedDim,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            // Refresh button
            if (!_isLoading && _currentPosition != null)
              Positioned(
                top: 12,
                right: 12,
                child: Material(
                  color: colorScheme.surface,
                  borderRadius: BorderRadius.circular(20),
                  elevation: 4,
                  child: InkWell(
                    onTap: _fetchLocation,
                    borderRadius: BorderRadius.circular(20),
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Icon(
                        Icons.refresh,
                        size: 20,
                        color: colorScheme.primary,
                      ),
                    ),
                  ),
                ),
              ),

            // Loading overlay
            if (_isLoading)
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black.withAlpha((0.2 * 255).round()),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Center(
                    child: CircularProgressIndicator(
                      color: colorScheme.primary,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }
}
