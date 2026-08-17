import 'package:dms_app/l10n/app_localizations.dart';
import 'package:dms_app/models/auth_info.dart';
import 'package:dms_app/utils/constants.dart';
import 'package:dms_app/utils/intl_utils.dart';
import 'package:dms_app/services/location_service.dart';
import 'package:dms_app/utils/phone_dialer_opener.dart';
import 'package:dms_app/widgets/app_button.dart';
import 'package:dms_app/widgets/app_snackbar.dart';
import 'package:dms_app/widgets/google_map_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

class CollectionPartnerInfo extends ConsumerWidget {
  final String name;
  final String shopName;
  final String address;
  final Color btnColor;
  final String? phone;
  final String role;
  final LatLng? location;
  final LocationService? locationService;
  final double? totalDueAmount;
  final DateTime? lastPaymentDate;

  final VoidCallback? onPressed;

  const CollectionPartnerInfo({
    super.key,
    required this.name,
    required this.shopName,
    required this.address,
    required this.btnColor,
    this.phone,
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

    UserRole? userRole = UserRole.fromValue(role);

    if (userRole == null) {
      return SizedBox.shrink();
    }

    String roleName = userRole.displayName;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.onSecondary,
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
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall!.copyWith(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.w600,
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
                    color: UserRole.getRoleColor(
                      userRole,
                    ).withAlpha((.15 * 255).round()),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    roleName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodySmall!.copyWith(
                      color: UserRole.getRoleColor(userRole),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 5),
          Row(
            children: [
              Expanded(
                child: _summaryCart(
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
              ),
              SizedBox(width: 5),
              Expanded(
                child: _summaryCart(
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
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              InkWell(
                onTap: () => openDialer(phone ?? "0000"),
                child: _circleIcon(Icons.phone, colorScheme),
              ),
              const SizedBox(width: 5),
              GestureDetector(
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
                child: _circleIcon(Icons.directions, colorScheme),
              ),
              const SizedBox(width: 5),
              Expanded(
                child: AppButton(
                  label: "${appText.select}  ➔",
                  bgColor: btnColor,
                  onPressed: onPressed,
                  height: 40,
                  borderRadius: BorderRadius.circular(22),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _circleIcon(IconData icon, ColorScheme colorScheme) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: colorScheme.secondaryFixedDim.withAlpha((.1 * 255).round()),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: colorScheme.primary, size: 20),
    );
  }

  Widget _summaryCart(Text label, Text value, ColorScheme colorScheme) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: colorScheme.secondaryFixedDim.withAlpha((.2 * 255).round()),
        borderRadius: BorderRadius.circular(35),
      ),
      child: Column(children: [label, SizedBox(height: 5), value]),
    );
  }
}
