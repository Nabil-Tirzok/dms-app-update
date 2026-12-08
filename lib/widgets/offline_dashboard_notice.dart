import 'package:dms_app/l10n/app_localizations.dart';
import 'package:dms_app/utils/color_constants.dart';
import 'package:flutter/material.dart';

class OfflineDashboardNotice extends StatelessWidget {
  const OfflineDashboardNotice({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: ColorConstants.lightOfflineNoticeBackground,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(
            Icons.cloud_off_outlined,
            color: ColorConstants.lightOfflineNoticeForeground,
            size: 40,
          ),

          const SizedBox(width: 8),

          Expanded(
            child: Text(
              AppLocalizations.of(context)!.offlineDashboardMessage,
              style: textTheme.bodySmall?.copyWith(
                color: ColorConstants.lightOfflineNoticeForeground,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}