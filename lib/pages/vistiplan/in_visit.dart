import 'dart:async';

import 'package:dms_app/l10n/app_localizations.dart';
import 'package:dms_app/models/visit_end_response.dart';
import 'package:dms_app/models/visit_info.dart';
import 'package:dms_app/models/visit_plan_state.dart';
import 'package:dms_app/pages/collection/collection_list.dart';
import 'package:dms_app/pages/delivery/delivery_list.dart';
import 'package:dms_app/pages/order/select_partner.dart';
import 'package:dms_app/pages/vistiplan/distributor_stock_list.dart';
import 'package:dms_app/providers/auth_provider.dart';
import 'package:dms_app/providers/delivery_provider.dart';
import 'package:dms_app/providers/stock_provider.dart';
import 'package:dms_app/providers/visit_provider.dart';
import 'package:dms_app/repositories/visit_repo.dart';
import 'package:dms_app/utils/animated_route.dart';
import 'package:dms_app/utils/api_response_handler.dart';
import 'package:dms_app/utils/check_near_location.dart';
import 'package:dms_app/utils/image_converter.dart';
import 'package:dms_app/utils/intl_utils.dart';
import 'package:dms_app/utils/json_parse.dart';
import 'package:dms_app/utils/phone_dialer_opener.dart';
import 'package:dms_app/utils/pick_image.dart';
import 'package:dms_app/widgets/app_button.dart';
import 'package:dms_app/widgets/app_snackbar.dart';
import 'package:dms_app/widgets/google_map_utils.dart';
import 'package:dms_app/widgets/rounded_cached_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

class InVisit extends ConsumerStatefulWidget {
  final Visit visit;
  const InVisit({super.key, required this.visit});

  @override
  ConsumerState<InVisit> createState() => _InVisitState();
}

class _InVisitState extends ConsumerState<InVisit> {
  late Duration? duration;
  late Timer _timer;
  late DateTime? startTime;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    startTime = JsonParse.asDateTime(widget.visit.startTime, "", {});
    duration = IntlUtils.getRoundedDuration(startTime);
    _timer = Timer.periodic(Duration(minutes: 1), (timer) {
      setState(() {
        duration = IntlUtils.getRoundedDuration(startTime);
      });
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeData = Theme.of(context);
    final colorScheme = themeData.colorScheme;
    final textTheme = themeData.textTheme;
    AppLocalizations appText = AppLocalizations.of(context)!;
    final visitPlanState = ref.watch(visitPlanStateProvider);
    final hasNotes =
        visitPlanState.notes != null && visitPlanState.notes!.isNotEmpty;
    final isCheckedIn = visitPlanState.isCheckedIn;

    String display = "";
    if (duration != null) {
      if (duration!.inHours > 0) {
        display = "${duration!.inHours}h ${duration!.inMinutes % 60}m";
      } else {
        display = "${duration!.inMinutes}m";
      }
    }

    LatLng? location =
        (widget.visit.partnerInfo?.partnerLat != null &&
            widget.visit.partnerInfo?.partnerLong != null &&
            widget.visit.partnerInfo?.partnerLat != 0 &&
            widget.visit.partnerInfo?.partnerLong != 0)
        ? LatLng(
            widget.visit.partnerInfo!.partnerLat!,
            widget.visit.partnerInfo!.partnerLong!,
          )
        : null;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          appText.inVisit,
          style: textTheme.headlineMedium!.copyWith(
            color: colorScheme.primary,
            fontSize: 18,
          ),
        ),
        backgroundColor: themeData.scaffoldBackgroundColor,
        leadingWidth: 56,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: colorScheme.primary),
          onPressed: () => {Navigator.of(context).pop()},
        ),
      ),
      backgroundColor: themeData.scaffoldBackgroundColor,
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsetsGeometry.symmetric(
            horizontal: 12,
            vertical: 5,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  RoundedCachedImage(
                    imageUrl: widget.visit.partnerInfo?.image ?? "",
                    width: 60,
                    height: 60,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.visit.partnerInfo?.partnerShopName ??
                              appText.unknownShop,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodyLarge!.copyWith(
                            color: colorScheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: 2),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.location_on,
                              size: 14,
                              color: colorScheme.secondaryFixedDim,
                            ),
                            SizedBox(width: 2),
                            Text(
                              widget.visit.partnerInfo?.partnerShopAddress ??
                                  appText.unknownAddress,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.bodySmall!.copyWith(
                                color: colorScheme.secondaryFixedDim,
                              ),
                            ),
                          ],
                        ),

                        SizedBox(height: 5),

                        Row(
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.green.shade300.withAlpha(
                                  (.2 * 255).round(),
                                ),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  width: 1.4,
                                  color: Colors.green.withAlpha(
                                    (.1 * 255).round(),
                                  ),
                                ),
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    height: 7,
                                    width: 7,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Colors.green,
                                    ),
                                  ),
                                  SizedBox(width: 4),
                                  Text(
                                    "${appText.onSite} (< $display)",
                                    style: textTheme.bodySmall!.copyWith(
                                      color: Colors.green.shade900,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(width: 5),

                            Text(
                              "${appText.started} ${IntlUtils.formatHhMmAmPm(startTime)}",
                              style: textTheme.bodySmall!.copyWith(
                                color: colorScheme.secondaryFixedDim,
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              SizedBox(height: 15),

              Row(
                children: [
                  Expanded(
                    child: AppButton(
                      label: appText.call,
                      onPressed: () {
                        openDialer(
                          widget.visit.partnerInfo?.partnerPhone ?? "0000",
                        );
                      },
                      icon: Icons.call,
                      textColor: colorScheme.primary,
                      textStyle: textTheme.bodyMedium!.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      bgColor: colorScheme.surface,
                      borderRadius: BorderRadius.circular(25),
                      height: 40,
                    ),
                  ),

                  SizedBox(width: 10),

                  Expanded(
                    child: AppButton(
                      label: appText.navigate,
                      textColor: colorScheme.primary,
                      textStyle: textTheme.bodyMedium!.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      onPressed: () async {
                        if (location != null) {
                          await MapLauncher.openMap(location);
                        } else {
                          CustomSnackBar.showWarning(
                            context,
                            "No location configured",
                          );
                        }
                      },
                      icon: Icons.near_me,
                      bgColor: colorScheme.surface,
                      borderRadius: BorderRadius.circular(25),
                      height: 40,
                    ),
                  ),
                ],
              ),

              SizedBox(height: 10),

              Container(
                height: 2.2,
                width: double.infinity,
                margin: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.grey.withAlpha(0),
                      Colors.grey.withAlpha((0.4 * 255).round()),
                      Colors.grey.withAlpha(0),
                    ],
                    stops: const [0.0, 0.5, 1.0],
                  ),
                ),
              ),

              Text(
                appText.visitActions,
                style: textTheme.bodyLarge!.copyWith(
                  color: colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),

              SizedBox(height: 10),

              Row(
                children: [
                  Expanded(
                    child: _buildAction(
                      label: appText.takeOrder,
                      icon: Icons.shopping_cart,
                      onTap: () {
                        Navigator.of(
                          context,
                        ).push(FadeRoute(page: PrimaryOrderPartnerList()));
                      },
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: _buildAction(
                      label: appText.collectPayment,
                      icon: Icons.payments,
                      onTap: () {
                        Navigator.of(
                          context,
                        ).push(ScaleRoute(page: CollectionList()));
                      },
                    ),
                  ),
                ],
              ),

              SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: _buildAction(
                      label: appText.checkStock,
                      icon: Icons.inventory,
                      onTap: () {
                        if (widget.visit.partnerInfo?.partnerId == null) {
                          CustomSnackBar.showWarning(
                            context,
                            "Distributor information not available",
                          );
                          return;
                        }
                        ref
                            .read(distributorWiseStockFilter.notifier)
                            .update(
                              (state) => state.copyWith(
                                distributorId:
                                    widget.visit.partnerInfo?.partnerId,
                              ),
                            );
                        Navigator.of(context).push(
                          ScaleRoute(
                            page: DistributorInventory(showBackButton: true),
                          ),
                        );
                      },
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: _buildAction(
                      label: appText.makeDelivery,
                      icon: Icons.local_shipping,
                      onTap: () {
                        ref.read(deliveryStateProvider.notifier).reset();
                        Navigator.of(
                          context,
                        ).push(FadeRoute(page: DeliveryList()));
                      },
                    ),
                  ),
                ],
              ),

              SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: _buildAction(
                      label: hasNotes ? appText.editNotes : appText.addNotes,
                      icon: hasNotes
                          ? Icons.edit_document
                          : Icons.edit_note_sharp,
                      isActive: hasNotes,
                      onTap: () {
                        _showNotesModal(context);
                      },
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: _buildAction(
                      label: isCheckedIn
                          ? appText.photoCaptured
                          : appText.capturePhoto,
                      icon: isCheckedIn ? Icons.check_circle : Icons.camera_alt,
                      isActive: isCheckedIn,
                      onTap: () async {
                        final partner = widget.visit.partnerInfo;

                        if (partner?.partnerLat == null ||
                            partner?.partnerLong == null) {
                          CustomSnackBar.showWarning(
                            context,
                            "Shop location not available",
                          );
                          return;
                        }

                        final isNearInfo = await isUserNearLocation(
                          locationLat: partner!.partnerLat!,
                          locationLng: partner.partnerLong!,
                          allowedDistanceInMeters: 75,
                        );

                        if (!isNearInfo.isNear) {
                          CustomSnackBar.showWarning(
                            context,
                            "You must be near the shop to capture a photo",
                          );
                          return;
                        }

                        final file = await imagePickUtils(
                          action: ImagePickAction.camera,
                        );

                        if (file != null) {
                          String imageData = await imageToBase64(file);
                          try {
                            ApiResult<Map<String, dynamic>> result =
                                await VisitRepo().checkIn(
                                  id: widget.visit.id!,
                                  token: ref.read(authProvider).token,
                                  imageData: imageData,
                                  imageName: file.name,
                                  latitude: isNearInfo.latitude,
                                  longitude: isNearInfo.longitude,
                                );
                            if (result.isSuccess) {
                              ref
                                  .read(visitPlanStateProvider.notifier)
                                  .update(
                                    (state) =>
                                        state.copyWith(isCheckedIn: true),
                                  );
                              CustomSnackBar.showSuccess(
                                context,
                                "Shop check in successful",
                              );
                            } else {
                              CustomSnackBar.showError(
                                context,
                                result.errorMessage ?? "Failed to check in",
                              );
                            }
                          } catch (e) {
                            CustomSnackBar.showError(
                              context,
                              "Failed to check in",
                            );
                          }
                        }
                      },
                    ),
                  ),
                ],
              ),

              SizedBox(height: 15),

              AppButton(
                label: appText.endVisit,
                onPressed: () async {
                  try {
                    setState(() {
                      isLoading = true;
                    });
                    if (widget.visit.visitTargetType ==
                            VisitTargetType.partner &&
                        !visitPlanState.isCheckedIn) {
                      CustomSnackBar.showError(
                        context,
                        appText.visitPlanCaptureImage,
                      );
                      return;
                    }
                    ApiResult<VisitEndResponse> response = await VisitRepo()
                        .endVisit(
                          widget.visit.id!,
                          ref.read(authProvider).token,
                          visitPlanState.notes,
                        );

                    if (response.isSuccess) {
                      Navigator.of(context).pop();
                      ref.read(visitListProvider.notifier).reset();
                      ref
                          .read(visitPlanStateProvider.notifier)
                          .update((state) => VisitPlanState.initial());
                      ref.invalidate(dashboardVisitListProvider);
                      CustomSnackBar.showSuccess(
                        context,
                        "Visit ended successfully",
                      );
                    } else {
                      CustomSnackBar.showError(
                        context,
                        response.errorMessage ?? "Failed to end visit",
                      );
                    }
                  } finally {
                    setState(() {
                      isLoading = false;
                    });
                    ref
                        .read(visitPlanStateProvider.notifier)
                        .update((state) => VisitPlanState.initial());
                  }
                },
                loading: isLoading,
                loaderColor: colorScheme.primary,
                bgColor: colorScheme.primary,
                borderRadius: BorderRadius.circular(25),
              ),

              SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  void _showNotesModal(BuildContext context) {
    final currentNotes = ref.read(visitPlanStateProvider).notes ?? '';
    final noteController = TextEditingController(text: currentNotes);
    final theme = Theme.of(context);
    AppLocalizations appText = AppLocalizations.of(context)!;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Container(
          decoration: BoxDecoration(
            color: theme.scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
          ),
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    appText.visitNotes,
                    style: theme.textTheme.headlineSmall!.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 15),
              TextField(
                controller: noteController,
                minLines: 3,
                maxLines: 5,
                autofocus: true,
                style: theme.textTheme.bodyMedium!.copyWith(
                  color: theme.colorScheme.primary,
                ),
                decoration: InputDecoration(
                  hintText: "Enter summary, observations or next steps...",
                  filled: true,
                  fillColor: theme.colorScheme.surface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: theme.colorScheme.primary),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              AppButton(
                label: "Save Note",
                icon: Icons.check,
                bgColor: theme.colorScheme.primary,
                borderRadius: BorderRadius.circular(15),
                onPressed: () {
                  ref
                      .read(visitPlanStateProvider.notifier)
                      .update(
                        (state) =>
                            state.copyWith(notes: noteController.text.trim()),
                      );
                  Navigator.pop(context);
                  CustomSnackBar.showSuccess(context, "Note saved locally");
                },
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAction({
    required String label,
    required IconData icon,
    required VoidCallback onTap,
    bool isActive = false,
  }) {
    final themeData = Theme.of(context);
    final colorScheme = themeData.colorScheme;
    final textTheme = themeData.textTheme;

    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 8),
        decoration: BoxDecoration(
          color: isActive
              ? colorScheme.primary.withAlpha((0.15 * 255).round())
              : colorScheme.tertiaryFixedDim.withAlpha((.8 * 255).round()),
          borderRadius: BorderRadius.circular(25),
          border: isActive
              ? Border.all(
                  color: colorScheme.primary.withAlpha(100),
                  width: 1.5,
                )
              : null,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha((0.02 * 255).round()),
              blurRadius: 8,
              spreadRadius: 1,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 9),
              decoration: BoxDecoration(
                color: isActive ? colorScheme.primary : colorScheme.surface,
                borderRadius: const BorderRadius.horizontal(
                  left: Radius.circular(22),
                  right: Radius.circular(22),
                ),
              ),
              child: Icon(
                icon,
                color: isActive ? colorScheme.onPrimary : colorScheme.primary,
                size: 25,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              label,
              style: textTheme.bodySmall!.copyWith(
                color: colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
