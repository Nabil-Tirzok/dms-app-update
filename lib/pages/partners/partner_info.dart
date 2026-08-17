import 'package:dms_app/l10n/app_localizations.dart';
import 'package:dms_app/models/auth_info.dart';
import 'package:dms_app/utils/constants.dart';
import 'package:dms_app/utils/intl_utils.dart';
import 'package:dms_app/services/location_service.dart';
import 'package:dms_app/utils/phone_dialer_opener.dart';
import 'package:dms_app/widgets/app_snackbar.dart';
import 'package:dms_app/widgets/google_map_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

class SinglePartnerPageInfo extends ConsumerWidget {
  final String shopName;
  final String address;
  final Color btnColor;
  final String? phone;
  final String? phone2;
  final UserRole role;
  final LatLng? location;
  final LocationService? locationService;
  final double? totalDueAmount;
  final DateTime? lastPaymentDate;

  final VoidCallback? onPressed;

  const SinglePartnerPageInfo({
    super.key,
    required this.shopName,
    required this.address,
    required this.btnColor,
    this.phone,
    this.phone2,
    required this.role,
    this.location,
    this.totalDueAmount,
    this.lastPaymentDate,
    this.locationService,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ColorScheme colorScheme = Theme.of(context).colorScheme;
    TextTheme textTheme = Theme.of(context).textTheme;
    AppLocalizations appText = AppLocalizations.of(context)!;

    final roleName = role.displayName.toUpperCase();
    final color = UserRole.getRoleColor(role);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        border: Border.all(
          width: .7,
          color: colorScheme.secondaryFixedDim.withAlpha((.2 * 255).round()),
        ),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        shopName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodyLarge!.copyWith(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Row(
                        children: [
                          Icon(
                            Icons.location_on,
                            color: colorScheme.secondaryFixedDim,
                            size: 16,
                          ),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Text(
                              address,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.bodySmall!.copyWith(
                                color: colorScheme.secondaryFixedDim,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: color.withAlpha((.2 * 255).round()),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    roleName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodySmall!.copyWith(
                      color: color,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 5),
          Padding(
            padding: const EdgeInsets.only(left: 8),
            child: Row(
              children: [
                _summaryCart(
                  Text(
                    appText.outstandingCapital,
                    style: textTheme.bodySmall!.copyWith(
                      color: colorScheme.secondaryFixedDim,
                    ),
                  ),
                  Text(
                    "৳${IntlUtils.formatIndian(totalDueAmount ?? 0)}",
                    style: textTheme.bodyLarge!.copyWith(
                      color: Colors.red.shade700,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  colorScheme,
                ),
                SizedBox(width: 15),
                SizedBox(
                  height: 35,
                  child: VerticalDivider(
                    thickness: .2,
                    width: 1,
                    color: colorScheme.secondaryFixedDim,
                  ),
                ),
                const SizedBox(width: 15),
                _summaryCart(
                  Text(
                    appText.lastPayment,
                    style: textTheme.bodySmall!.copyWith(
                      color: colorScheme.secondaryFixedDim,
                    ),
                  ),
                  Text(
                    IntlUtils.formatHumanReadableTimeFromString(
                          lastPaymentDate,
                          Constants.ddMMYYYYDateFormat,
                        ) ??
                        "--:--",
                    style: textTheme.bodyLarge!.copyWith(
                      color: colorScheme.onSecondaryContainer,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  colorScheme,
                ),
              ],
            ),
          ),

          const SizedBox(height: 5),

          Divider(thickness: .2, color: colorScheme.secondaryFixedDim),

          const SizedBox(height: 5),
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () => openDialer(phone ?? "0000"),
                  child: _buildButton(
                    Icons.phone,
                    Colors.green.shade800,
                    "Call",
                  ),
                ),
              ),
              const SizedBox(width: 5),
              Expanded(
                child: InkWell(
                  onTap: () => openDialer(phone2 ?? "0000"),
                  child: _buildButton(
                    Icons.phone,
                    Colors.green.shade800,
                    "Alt.",
                  ),
                ),
              ),
              const SizedBox(width: 5),
              Expanded(
                child: GestureDetector(
                  onTap: () async {
                    if (location != null) {
                      await MapLauncher.openMap(location!);
                    } else {
                      CustomSnackBar.showWarning(
                        context,
                        "No location configured",
                      );
                    }
                  },
                  child: _buildButton(
                    Icons.directions,
                    Colors.blue.shade800,
                    "Go",
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildButton(IconData icon, Color color, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(25),
        color: color.withAlpha((.1 * 255).round()),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryCart(Text label, Text value, ColorScheme colorScheme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [label, SizedBox(height: 5), value],
    );
  }
}
