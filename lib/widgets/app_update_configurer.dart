import 'dart:io';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class UpgradeDialog {
  // 1. Made static by adding 'static' and removing the private underscore '_'
  // so it can be called from other files using: UpgradeDialog.showUpdateDialog(...)
  static void showUpdateDialog(
    BuildContext context,
    String currentVersion,
    String requiredVersion,
  ) {
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: const Color(0xFF473472).withAlpha((0.45 * 255).round()),
      builder: (context) => PopScope(
        canPop: false,
        child: Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          clipBehavior: Clip.hardEdge,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // ── Header ──────────────────────────────────────
              Container(
                width: double.infinity,
                color: const Color(0xFF473472),
                padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
                child: Column(
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(
                          0xFF87BAC3,
                        ).withAlpha((0.25 * 255).round()),
                      ),
                      child: Center(
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Color(0xFF87BAC3),
                          ),
                          child: const Icon(
                            Icons.refresh_rounded,
                            color: Colors.white,
                            size: 22,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Update Required',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'A newer version is available',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 12,
                        color: Color(0x9987BAC3),
                      ),
                    ),
                  ],
                ),
              ),

              // ── Body ────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
                child: Column(
                  children: [
                    // Version comparison row
                    Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFFEDEFF5),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      child: Row(
                        children: [
                          _versionChip(
                            'Current',
                            currentVersion,
                            const Color(0xFF87BAC3),
                          ),
                          const Expanded(
                            child: Icon(
                              Icons.arrow_forward,
                              size: 16,
                              color: Color(0xFFC1CADD),
                            ),
                          ),
                          _versionChip(
                            'Required',
                            requiredVersion,
                            const Color(0xFF473472),
                            alignRight: true,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Bullets
                    ...[
                      'New features and performance enhancements',
                      'Older versions are no longer supported',
                    ].map(
                      (text) => Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Padding(
                              padding: EdgeInsets.only(top: 5),
                              child: CircleAvatar(
                                radius: 3,
                                backgroundColor: Color(0xFF87BAC3),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                text,
                                style: const TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF53629E),
                                  height: 1.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const Divider(height: 1, color: Color(0xFFE9F3F4)),

              // ── Footer ──────────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 20),
                child: Column(
                  children: [
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () async {
                          const String androidUrl =
                              "https://play.google.com/store/apps/details?id=com.tirzok.tirzokdms";

                          const String iosUrl =
                              "https://apps.apple.com/app/id6782628049";

                          Uri storeUri;

                          // 2. Select the correct link based on the running ecosystem
                          if (Platform.isAndroid) {
                            storeUri = Uri.parse(androidUrl);
                          } else if (Platform.isIOS) {
                            storeUri = Uri.parse(iosUrl);
                          } else {
                            return; // Fallback for Web/Windows/Mac desktop instances
                          }

                          // 3. Launch the native external application store engine wrapper
                          try {
                            if (await canLaunchUrl(storeUri)) {
                              await launchUrl(
                                storeUri,
                                mode: LaunchMode
                                    .externalApplication, // Crucial: Forces system to open PlayStore/AppStore app directly
                              );
                            } else {
                              throw 'Could not launch URL link targeting platform store.';
                            }
                          } catch (e) {
                            debugPrint("Store Redirection Error: $e");
                          }
                        },
                        icon: const Icon(Icons.system_update_rounded, size: 18),
                        label: const Text(
                          'Update Now',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF473472),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          elevation: 0,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(
                          Icons.lock_outline,
                          size: 13,
                          color: Color(0xFFC1CADD),
                        ),
                        SizedBox(width: 4),
                        Text(
                          'App is locked until update is done',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 11,
                            color: Color(0xFF87BAC3),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 2. Made this helper static too, keeping it private '_' so it is only usable inside this class
  static Widget _versionChip(
    String label,
    String version,
    Color valueColor, {
    bool alignRight = false,
  }) {
    return Column(
      crossAxisAlignment: alignRight
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 11,
            color: Color(0xFF87BAC3),
            fontWeight: FontWeight.w500,
            letterSpacing: 0.6,
          ),
        ),
        Text(
          version,
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}
