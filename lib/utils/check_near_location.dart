import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

Future<NearInfo> isUserNearLocation({
  required double locationLat,
  required double locationLng,
  double allowedDistanceInMeters = 100,
}) async {
  LocationPermission permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied ||
      permission == LocationPermission.deniedForever) {
    permission = await Geolocator.requestPermission();
    if (permission != LocationPermission.always &&
        permission != LocationPermission.whileInUse) {
      return NearInfo(latitude: 0, longitude: 0, isNear: false);
    }
  }

  final position = await Geolocator.getCurrentPosition(
    locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
  );

  final distance = const Distance().as(
    LengthUnit.Meter,
    LatLng(position.latitude, position.longitude),
    LatLng(locationLat, locationLng),
  );

  return NearInfo(
    latitude: position.latitude,
    longitude: position.longitude,
    isNear: distance <= allowedDistanceInMeters,
  );
}

class NearInfo {
  final double latitude;
  final double longitude;
  final bool isNear;

  NearInfo({
    required this.latitude,
    required this.longitude,
    required this.isNear,
  });
}
