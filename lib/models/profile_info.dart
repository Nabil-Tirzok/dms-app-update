import 'package:dms_app/utils/json_parse.dart';

class ProfileInfo {
  final int? id;
  final String? login;
  final String? name;
  final String? email;
  final String? appRole;
  final String? nidNumber;
  final String? birthCertificateNumber;
  final String? tinNumber;
  final String? profileImage;

  ProfileInfo({
    this.id,
    this.login,
    this.name,
    this.email,
    this.appRole,
    this.nidNumber,
    this.birthCertificateNumber,
    this.tinNumber,
    this.profileImage,
  });

  factory ProfileInfo.fromJson(Map<String, dynamic>? json) {
    if (json == null) return ProfileInfo();
    return ProfileInfo(
      id: JsonParse.asInt(json['id'], 'id', json),
      login: JsonParse.asString(json['login'], 'login', json),
      name: JsonParse.asString(json['name'], 'name', json),
      email: JsonParse.asString(json['email'], 'email', json),
      appRole: JsonParse.asString(json['app_role'], 'app_role', json),
      nidNumber: JsonParse.asString(json['nid_number'], 'nid_number', json),
      birthCertificateNumber: JsonParse.asString(
        json['birth_certificate_number'],
        'birth_certificate_number',
        json,
      ),
      tinNumber: JsonParse.asString(json['tin_number'], 'tin_number', json),
      profileImage: JsonParse.asString(
        json['profile_image'],
        'profile_image',
        json,
      ),
    );
  }
}
