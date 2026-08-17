class CatalogInfo {
  final int id;
  final String name;
  final String? displayName;

  CatalogInfo({required this.id, required this.name, this.displayName});

  factory CatalogInfo.fromJson(Map<String, dynamic> json) {
    return CatalogInfo(
      id: json['id'],
      name: json['name'],
      displayName: json['display_name'],
    );
  }
}
