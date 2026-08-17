import 'package:dio/dio.dart';
import 'package:dms_app/api/api_client.dart';
import 'package:dms_app/models/area.dart';
import 'package:dms_app/models/district.dart';
import 'package:dms_app/utils/constants.dart';

class AddressRepo {
  Future<List<District>> getDistricts(String token) async {
    final res = await ApiClient.get(
      Constants.districtEndPoint,
      options: Options(headers: {"Authorization": "Bearer $token"}),
    );
    List<District> districts = (res.data['data'] as List)
        .map((json) => District.fromJson(json))
        .toList();
    return districts;
  }

  Future<List<Area>> getArea(String token, String districtId) async {
    final res = await ApiClient.get(
      '${Constants.areaEndPoint}?district_id=$districtId',
      options: Options(headers: {"Authorization": "Bearer $token"}),
    );

    List<Area> areas = (res.data['data'] as List)
        .map((json) => Area.fromJson(json))
        .toList();

    return areas;
  }
}
