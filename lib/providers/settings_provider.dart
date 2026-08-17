import 'package:dms_app/providers/auth_provider.dart';
import 'package:dms_app/repositories/settings_repo.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final settingsRepoProvider = Provider((ref) => SettingsRepo());

final profileInfoProvider = FutureProvider((ref) async {
  final api = ref.read(settingsRepoProvider);
  final auth = ref.watch(authProvider);
  return api.getProfileInfo(auth.token);
});
