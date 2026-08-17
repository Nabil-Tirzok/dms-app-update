import 'package:flutter/material.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:dms_app/widgets/app_update_configurer.dart'; // Ensure correct path to UpgradeDialog

class UpgradeService {
  static Future<bool> checkVersion(BuildContext context) async {
    final remoteConfig = FirebaseRemoteConfig.instance;

    try {
      // 1. Setup fetch settings
      await remoteConfig.setConfigSettings(
        RemoteConfigSettings(
          fetchTimeout: const Duration(seconds: 10),
          minimumFetchInterval: const Duration(minutes: 1),
        ),
      );

      // 2. Fetch the value from the dashboard
      await remoteConfig.fetchAndActivate();
      String minRequiredVersion = remoteConfig.getString(
        'min_available_version',
      );

      // 3. Get the version of the app currently installed
      PackageInfo packageInfo = await PackageInfo.fromPlatform();
      String currentInstalledVersion = packageInfo.version;

      // 4. Compare and block if necessary
      if (_isUpdateRequired(currentInstalledVersion, minRequiredVersion)) {
        UpgradeDialog.showUpdateDialog(
          context,
          currentInstalledVersion,
          minRequiredVersion,
        );
        return true; // ADDED: Returns true because the user is BLOCKED
      }
    } catch (e) {
      debugPrint("Firebase Remote Config Error: $e");
    }

    return false; // ADDED: Returns false because the user is safe to proceed
  }

  // Simple helper to compare versions (e.g. 1.0.0 vs 3.0.0)
  static bool _isUpdateRequired(String current, String required) {
    List<int> curItems = current.split('.').map(int.parse).toList();
    List<int> reqItems = required.split('.').map(int.parse).toList();

    for (int i = 0; i < reqItems.length; i++) {
      int curVal = i < curItems.length ? curItems[i] : 0;
      if (curVal < reqItems[i]) return true;
      if (curVal > reqItems[i]) return false;
    }
    return false;
  }
}
