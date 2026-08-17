class Area {
  final int id;
  final String upazila;
  final String upazilaBn;
  final String postOffice;
  final String postOfficeBn;
  final String postCode;
  final String postCodeBn;

  Area({
    required this.id,
    required this.upazila,
    required this.upazilaBn,
    required this.postOffice,
    required this.postOfficeBn,
    required this.postCode,
    required this.postCodeBn,
  });

  factory Area.fromJson(Map<String, dynamic> json) => Area(
    id: json['id'] ?? 0,
    upazila: json['upazila'] ?? '',
    upazilaBn: json['upazila_bn'] ?? '',
    postOffice: json['postOffice'] ?? '',
    postOfficeBn: json['postOffice_bn'] ?? '',
    postCode: json['postCode'] ?? '',
    postCodeBn: json['postCode_bn'] ?? '',
  );
}
