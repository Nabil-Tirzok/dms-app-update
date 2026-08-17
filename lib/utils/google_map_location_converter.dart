import 'package:latlong2/latlong.dart' as ll;
import 'package:google_maps_flutter/google_maps_flutter.dart' as gmap;

gmap.LatLng toGoogleLatLng(ll.LatLng p) {
  return gmap.LatLng(p.latitude, p.longitude);
}
