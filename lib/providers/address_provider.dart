import 'package:dms_app/models/area.dart';
import 'package:dms_app/models/district.dart';
import 'package:dms_app/providers/auth_provider.dart';
import 'package:dms_app/repositories/address_repo.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

final addressProvider = Provider((ref) => AddressRepo());
final selectedDistrictProvider = StateProvider<String?>((ref) => null);
final selectedAreaProvider = StateProvider<String?>((ref) => null);

final districtProvider = FutureProvider<List<District>>((ref) async {
  final api = ref.read(addressProvider);
  final auth = ref.read(authProvider);
  return api.getDistricts(auth.token);
});

final areaProvider = FutureProvider.family<List<Area>, String>((
  ref,
  districtId,
) async {
  if (districtId.isEmpty) return [];
  final api = ref.read(addressProvider);
  final auth = ref.read(authProvider);
  return api.getArea(auth.token, districtId);
});
