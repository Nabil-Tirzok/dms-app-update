import 'package:dms_app/l10n/app_localizations.dart';
import 'package:dms_app/models/picking.dart';
import 'package:dms_app/pages/delivery/delivery_success.dart';
import 'package:dms_app/providers/auth_provider.dart';
import 'package:dms_app/providers/delivery_provider.dart';
import 'package:dms_app/repositories/delivery_repo.dart';
import 'package:dms_app/utils/animated_route.dart';
import 'package:dms_app/utils/intl_utils.dart';
import 'package:dms_app/widgets/app_button.dart';
import 'package:dms_app/widgets/app_snackbar.dart';
import 'package:dms_app/widgets/multi_image_picker.dart';
import 'package:dms_app/widgets/static_location_display.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

class ProofOfDelivery extends ConsumerStatefulWidget {
  const ProofOfDelivery({super.key});

  @override
  ConsumerState<ProofOfDelivery> createState() => _ProofOfDeliveryState();
}

class _ProofOfDeliveryState extends ConsumerState<ProofOfDelivery> {
  List<XFile> imageList = [];

  @override
  Widget build(BuildContext context) {
    final themeData = Theme.of(context);
    final colorScheme = themeData.colorScheme;
    final textTheme = themeData.textTheme;
    AppLocalizations appText = AppLocalizations.of(context)!;
    final DeliveryRepo deliveryRepo = DeliveryRepo();
    final deliveryState = ref.read(deliveryStateProvider);
    final deliveryStateNotifier = ref.read(deliveryStateProvider.notifier);
    final authInfo = ref.read(authProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          appText.proofOfDelivery,
          style: textTheme.headlineMedium!.copyWith(
            color: colorScheme.primary,
            fontSize: 18,
          ),
        ),
        backgroundColor: themeData.scaffoldBackgroundColor,
        leadingWidth: 56,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: colorScheme.primary),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      backgroundColor: themeData.scaffoldBackgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        appText.photoEvidence,
                        style: textTheme.bodyLarge!.copyWith(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 15),
                      MultiImagePicker(
                        onImagesChanged: (images) {
                          setState(() {
                            imageList = images;
                          });
                        },
                        maxImages: 5,
                        height: 100,
                        width: 100,
                        addIcon: Icons.add_a_photo,
                        backgroundColor: colorScheme.surface,
                        borderColor: colorScheme.secondaryFixedDim,
                        imageBorderColor: Colors.transparent,
                        strokeWidth: 5,
                        iconColor: colorScheme.secondary,
                      ),
                      const SizedBox(height: 20),
                      Text(
                        appText.deliveryLocation,
                        style: textTheme.bodyLarge!.copyWith(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 10),
                      (deliveryState.partner?.latitude != null &&
                              deliveryState.partner?.longitude != null)
                          ? StaticLocationDisplay(
                              latitude: deliveryState.partner!.latitude!,
                              longitude: deliveryState.partner!.longitude!,
                              height: 300,
                              width: double.infinity,
                            )
                          : Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  // Icon container
                                  Container(
                                    padding: const EdgeInsets.all(18),
                                    decoration: BoxDecoration(
                                      color: colorScheme.secondaryFixedDim
                                          .withAlpha(30),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      Icons.location_off,
                                      color: colorScheme.secondaryFixedDim,
                                      size: 36,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  // Text
                                  Text(
                                    appText.locationNotConfigured,
                                    textAlign: TextAlign.center,
                                    style: textTheme.bodyLarge!.copyWith(
                                      color: colorScheme.secondaryFixedDim,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 0.2,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    appText
                                        .pleaseSetLocationToSeeDeliveryAddress,
                                    textAlign: TextAlign.center,
                                    style: textTheme.bodySmall!.copyWith(
                                      color: colorScheme.secondaryFixedDim
                                          .withAlpha(160),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),

              AppButton(
                label: "Mark as Delivered",
                onPressed: () async {
                  await deliveryStateNotifier.addAttachment(imageList);

                  final updatedState = ref.read(deliveryStateProvider);

                  final res = await deliveryRepo.deliveryValidate(
                    token: authInfo.token,
                    deliveryStateInfo: updatedState,
                  );

                  if (!mounted) return;

                  if (res.isSuccess == true && res.data != null) {
                    final data = res.data as Map<String, dynamic>;

                    CustomSnackBar.showSuccess(
                      context,
                      "Delivered successfully!",
                    );

                    Navigator.of(context).pushReplacement(
                      FadeRoute(
                        page: DeliveryCompleted(
                          orderId: data['reference'],
                          shopName: updatedState.partner?.shopName,
                          status: PickingStatus.fromValue(data['state']),
                          deliveryTime: data["validated_at"] != null
                              ? IntlUtils.parseDateFromString(
                                  data["validated_at"],
                                )
                              : null,
                          deliveryLines: updatedState.deliveryLines,
                        ),
                      ),
                    );
                  } else {
                    CustomSnackBar.showError(
                      context,
                      res.errorMessage ?? "Delivery failed",
                    );

                    Navigator.of(context).popUntil((route) => route.isFirst);
                  }

                  if (mounted) {
                    deliveryStateNotifier.reset();
                  }
                },
                bgColor: colorScheme.primary,
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
