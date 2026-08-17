import 'package:dms_app/utils/phone_dialer_opener.dart';
import 'package:dms_app/widgets/app_button.dart';
import 'package:dms_app/widgets/app_snackbar.dart';
import 'package:dms_app/widgets/google_map_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

class SecondaryPartnerInfo extends ConsumerWidget {
  final String shopName;
  final String address;
  final Color btnColor;
  final String? phone;
  final String role;
  final LatLng? location;
  final VoidCallback? onPressed;

  const SecondaryPartnerInfo({
    super.key,
    required this.shopName,
    required this.address,
    required this.btnColor,
    this.phone,
    required this.role,
    this.location,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ColorScheme colorScheme = Theme.of(context).colorScheme;
    TextTheme textTheme = Theme.of(context).textTheme;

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
                        style: textTheme.bodyMedium!.copyWith(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        address,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall!.copyWith(
                          color: colorScheme.secondaryFixedDim,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: () => openDialer(phone ?? "0000"),
                  icon: Icon(
                    Icons.phone_outlined,
                    color: colorScheme.tertiaryFixed,
                  ),
                  constraints: const BoxConstraints(),
                  padding: const EdgeInsets.all(8),
                ),
                const SizedBox(width: 10),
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
                  child: _circleIcon(Icons.near_me, colorScheme),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: AppButton(
              label: "Select $role",
              bgColor: btnColor,
              onPressed: onPressed,
              height: 40,
              borderRadius: BorderRadius.circular(22),
            ),
          ),
        ],
      ),
    );
  }

  Widget _circleIcon(IconData icon, ColorScheme colorScheme) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: colorScheme.tertiaryFixed.withAlpha((.3 * 255).round()),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: colorScheme.onTertiaryContainer, size: 20),
    );
  }
}
