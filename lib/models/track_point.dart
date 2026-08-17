class LocationPoint {
  final double latitude;
  final double longitude;
  final int timestamp;

  LocationPoint({
    required this.latitude,
    required this.longitude,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() {
    return {'lat': latitude, 'long': longitude};
  }

  factory LocationPoint.fromJson(Map<String, dynamic> json, int timestamp) {
    return LocationPoint(
      latitude: json['lat'],
      longitude: json['long'],
      timestamp: timestamp,
    );
  }

  Map<String, dynamic> toStorageJson() {
    return {'lat': latitude, 'long': longitude, 'timestamp': timestamp};
  }

  factory LocationPoint.fromStorageJson(Map<String, dynamic> json) {
    return LocationPoint(
      latitude: json['lat'],
      longitude: json['long'],
      timestamp: json['timestamp'],
    );
  }
}
