class District {
  final int id;
  final String name;
  final String bnName;
  final String lat;
  final String long;

  District({
    required this.id,
    required this.name,
    required this.bnName,
    required this.lat,
    required this.long,
  });

  factory District.fromJson(Map<String, dynamic> json) => District(
    id: json['id'],
    name: json['name'],
    bnName: json['bn_name'],
    lat: json['lat'],
    long: json['long'],
  );
}
