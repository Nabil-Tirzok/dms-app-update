import 'dart:convert';
import 'package:dms_app/utils/api_keys.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter_google_maps_webservices/geocoding.dart';
import 'package:geocoding/geocoding.dart' as native_geocoding;
// ignore: depend_on_referenced_packages
import 'package:http/http.dart' as http;

class StaticLocationDisplay extends StatefulWidget {
  final double latitude;
  final double longitude;
  final double height;
  final double width;
  final String? titleText;
  final bool showRefreshButton;
  final Color? markerColor;

  const StaticLocationDisplay({
    super.key,
    required this.latitude,
    required this.longitude,
    this.height = 200,
    this.width = double.infinity,
    this.titleText,
    this.showRefreshButton = true,
    this.markerColor,
  });

  @override
  State<StaticLocationDisplay> createState() => _StaticLocationDisplayState();
}

class _StaticLocationDisplayState extends State<StaticLocationDisplay> {
  bool _isLoading = false;
  String? _address;
  String? _errorMessage;
  GoogleMapController? _mapController;
  LatLng _currentPosition = const LatLng(0, 0);

  @override
  void initState() {
    super.initState();
    _currentPosition = LatLng(widget.latitude, widget.longitude);
    _fetchAddress();
  }

  @override
  void didUpdateWidget(StaticLocationDisplay oldWidget) {
    super.didUpdateWidget(oldWidget);
    final newLatLng = LatLng(widget.latitude, widget.longitude);
    if (newLatLng != _currentPosition) {
      setState(() {
        _currentPosition = newLatLng;
        _address = null;
        _errorMessage = null;
      });
      _fetchAddress();
      _updateMapLocation();
    }
  }

  void _updateMapLocation() {
    _mapController?.animateCamera(
      CameraUpdate.newLatLngZoom(_currentPosition, 15),
    );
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

        if (placemark.street != null && placemark.street!.isNotEmpty) {
          parts.add(placemark.street!);
        }
        if (placemark.subLocality != null &&
            placemark.subLocality!.isNotEmpty) {
          parts.add(placemark.subLocality!);
        }
        if (placemark.locality != null && placemark.locality!.isNotEmpty) {
          parts.add(placemark.locality!);
        }

        final address = parts.join(', ');
        final cleaned = _cleanAddress(address);
        if (mounted && cleaned.isNotEmpty) {
          setState(() => _address = cleaned);
        }
      }
    } catch (e) {
      debugPrint('Native geocoding failed: $e');
      if (mounted) {
        setState(() {
          _address =
              'Location: ${lat.toStringAsFixed(4)}, ${lng.toStringAsFixed(4)}';
        });
      }
    }
  }

  /// Get neighborhood/area name using Google Maps Geocoding API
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
            for (var i = 0; i < results.length && i < 3; i++) {
              final components = results[i]['address_components'] as List;
              for (var comp in components) {
                final types = comp['types'] as List;
                final name = comp['long_name'] as String;

                if (types.contains('neighborhood') ||
                    types.contains('sublocality') ||
                    types.contains('sublocality_level_1')) {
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

  /// Build proper address from components
  String _buildAddressFromComponents(List<AddressComponent> components) {
    String? streetNumber;
    String? route;
    String? premise;
    String? sublocality;
    String? locality;

    for (final comp in components) {
      final types = comp.types;
      final name = comp.longName;

      if (types.contains('street_number')) streetNumber = name;
      if (types.contains('route')) route = name;
      if (types.contains('premise')) premise = name;
      if (types.contains('sublocality') ||
          types.contains('sublocality_level_1')) {
        if (name != 'Dhaka' && name != 'ঢাকা') sublocality = name;
      }
      if (types.contains('locality')) locality = name;
    }

    final parts = <String>[];

    // Build address in proper order: House/Premise -> Road -> Area -> City
    if (premise != null && premise.isNotEmpty) parts.add(premise);
    if (streetNumber != null && route != null) {
      parts.add('$streetNumber $route');
    } else if (route != null) {
      parts.add(route);
    }
    if (sublocality != null) parts.add(sublocality);
    if (locality != null && locality != 'Dhaka') parts.add(locality);

    return parts.join(', ');
  }

  /// Remove Plus Codes and unwanted patterns from address
  String _removePlusCodes(String address) {
    // Remove Plus Codes (pattern: Q7JH+JJ3, 2X3C+4RF, etc.)
    String cleaned = address.replaceAll(
      RegExp(r'\b[A-Z0-9]{4}\+[A-Z0-9]{2,4}\b'),
      '',
    );

    // Remove standalone Plus Code segments (e.g., ", Q7JH+JJ3,")
    cleaned = cleaned.replaceAll(
      RegExp(r',\s*[A-Z0-9]{4}\+[A-Z0-9]{2,4}\s*,'),
      ',',
    );

    // Remove Plus Code at start or end
    cleaned = cleaned.replaceAll(
      RegExp(r'^[A-Z0-9]{4}\+[A-Z0-9]{2,4}\s*,\s*'),
      '',
    );
    cleaned = cleaned.replaceAll(
      RegExp(r',\s*[A-Z0-9]{4}\+[A-Z0-9]{2,4}\s*$'),
      '',
    );

    return cleaned;
  }

  /// Get full address from coordinates with component-based building
  Future<void> _getAddressFromCoordinates(double lat, double lng) async {
    try {
      ApiKeys.validate();
    } catch (e) {
      debugPrint('API key validation failed: $e');
      await _fallbackToNativeGeocoding(lat, lng);
      return;
    }

    if (ApiKeys.mapsApiKey.isEmpty) {
      debugPrint('Google Maps API key missing — falling back');
      await _fallbackToNativeGeocoding(lat, lng);
      return;
    }

    try {
      final geocoding = GoogleMapsGeocoding(apiKey: ApiKeys.mapsApiKey);
      final response = await geocoding.searchByLocation(
        Location(lat: lat, lng: lng),
      );

      if (response.isOkay && response.results.isNotEmpty) {
        final result = response.results.first;

        // First, try to build address from components
        final componentAddress = _buildAddressFromComponents(
          result.addressComponents,
        );

        String finalAddress;

        if (componentAddress.isNotEmpty) {
          // We got a good address from components
          finalAddress = componentAddress;
          debugPrint('Built from components: $finalAddress');
        } else {
          // Fall back to formatted address but clean it
          finalAddress = result.formattedAddress ?? '';
          finalAddress = _removePlusCodes(finalAddress);
          debugPrint('Using formatted (cleaned): $finalAddress');
        }

        // Try to add neighborhood if not present
        final neighborhood = await _getNeighborhoodFromCoords(lat, lng);
        if (neighborhood != null &&
            !finalAddress.toLowerCase().contains(neighborhood.toLowerCase())) {
          if (finalAddress.contains('Dhaka')) {
            finalAddress = finalAddress.replaceFirst(
              'Dhaka',
              '$neighborhood, Dhaka',
            );
          } else if (finalAddress.isNotEmpty) {
            finalAddress = '$finalAddress, $neighborhood';
          }
        }

        final cleaned = _cleanAddress(finalAddress);
        if (mounted && cleaned.isNotEmpty) {
          setState(() => _address = cleaned);
          return;
        }
      }
    } catch (e) {
      debugPrint('Google Maps API failed: $e');
    }

    // Final fallback
    await _fallbackToNativeGeocoding(lat, lng);
  }

  /// Clean up address formatting
  String _cleanAddress(String address) {
    return address
        .replaceAll(RegExp(r'\s*,\s*Bangladesh$'), '')
        .replaceAll(RegExp(r'\bBD\b'), '')
        .replaceAll(RegExp(r'\bDhaka Division\b'), 'Dhaka')
        .replaceAll(RegExp(r',\s*,+'), ',') // Multiple commas
        .replaceAll('Dhaka, Dhaka', 'Dhaka')
        .replaceAll(RegExp(r'^\s*,\s*'), '') // Leading comma
        .replaceAll(RegExp(r'\s*,\s*$'), '') // Trailing comma
        .replaceAll(RegExp(r'\s+'), ' ') // Multiple spaces
        .trim();
  }

  /// Fetch address with proper loading/error states
  Future<void> _fetchAddress() async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      await _getAddressFromCoordinates(
        _currentPosition.latitude,
        _currentPosition.longitude,
      );
    } catch (e) {
      debugPrint('Address fetch error: $e');
      if (mounted) {
        setState(() {
          _errorMessage = 'Failed to load address';
        });
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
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
            color: Colors.black.withAlpha(25),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: [
            // Google Map
            GoogleMap(
              initialCameraPosition: CameraPosition(
                target: _currentPosition,
                zoom: 15,
              ),
              markers: {
                Marker(
                  markerId: const MarkerId('location'),
                  position: _currentPosition,
                  icon: BitmapDescriptor.defaultMarkerWithHue(
                    widget.markerColor != null
                        ? BitmapDescriptor.hueRed
                        : BitmapDescriptor.hueBlue,
                  ),
                ),
              },
              myLocationEnabled: false,
              myLocationButtonEnabled: false,
              zoomControlsEnabled: false,
              mapToolbarEnabled: false,
              onMapCreated: (controller) {
                _mapController = controller;
                _updateMapLocation();
              },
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
                  color: colorScheme.surface.withOpacity(0.95),
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(16),
                    bottomRight: Radius.circular(16),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlpha(25),
                      blurRadius: 8,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      widget.titleText ?? 'Selected Location',
                      textAlign: TextAlign.center,
                      style: textTheme.bodySmall!.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 8),
                    // Coordinates
                    Text(
                      'Lat: ${_currentPosition.latitude.toStringAsFixed(5)} | '
                      'Long: ${_currentPosition.longitude.toStringAsFixed(5)}',
                      textAlign: TextAlign.center,
                      style: textTheme.bodySmall!.copyWith(
                        color: colorScheme.primaryContainer,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 6),
                    // Address display
                    if (_address != null)
                      Text(
                        _address!,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodyMedium!.copyWith(
                          color: colorScheme.primaryContainer,
                          fontWeight: FontWeight.w500,
                          height: 1.3,
                        ),
                      )
                    else if (_errorMessage != null)
                      Text(
                        _errorMessage!,
                        textAlign: TextAlign.center,
                        style: textTheme.bodySmall!.copyWith(
                          color: colorScheme.error,
                          fontStyle: FontStyle.italic,
                        ),
                      )
                    else if (_isLoading)
                      Text(
                        'Loading address...',
                        textAlign: TextAlign.center,
                        style: textTheme.bodySmall!.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
            ),

            // Refresh button
            if (widget.showRefreshButton && !_isLoading)
              Positioned(
                top: 16,
                right: 16,
                child: Material(
                  color: colorScheme.surface,
                  borderRadius: BorderRadius.circular(24),
                  elevation: 3,
                  child: InkWell(
                    onTap: _fetchAddress,
                    borderRadius: BorderRadius.circular(24),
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
                    color: Colors.black.withAlpha(50),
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
