import 'package:dms_app/l10n/app_localizations.dart';
import 'package:dms_app/models/visit_end_response.dart';
import 'package:dms_app/models/visit_info.dart';
import 'package:dms_app/models/visit_plan_state.dart';
import 'package:dms_app/pages/vistiplan/area_in_visit.dart';
import 'package:dms_app/pages/vistiplan/create_visit.dart';
import 'package:dms_app/pages/vistiplan/in_visit.dart';
import 'package:dms_app/pages/vistiplan/visit_summary.dart';
import 'package:dms_app/providers/auth_provider.dart';
import 'package:dms_app/providers/visit_provider.dart';
import 'package:dms_app/utils/animated_route.dart';
import 'package:dms_app/utils/phone_dialer_opener.dart';
import 'package:dms_app/widgets/app_button.dart';
import 'package:dms_app/widgets/app_snackbar.dart';
import 'package:dms_app/widgets/google_map_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

class DashboardVisitPlan extends ConsumerWidget {
  const DashboardVisitPlan({super.key});

  Widget _locationCart(
    BuildContext context,
    WidgetRef ref,
    ColorScheme colorScheme,
    TextTheme textTheme,
    Visit? visit,
  ) {
    if (visit == null) return SizedBox.shrink();

    LatLng? location =
        (visit.partnerInfo?.partnerLat != null &&
            visit.partnerInfo?.partnerLong != null &&
            visit.partnerInfo?.partnerLat != 0 &&
            visit.partnerInfo?.partnerLong != 0)
        ? LatLng(
            visit.partnerInfo!.partnerLat!,
            visit.partnerInfo!.partnerLong!,
          )
        : null;

    final action = visitStatus[visit.status] ?? defaultVisitStatusAction;
    final isLoading = ref.watch(visitActionLoadingProvider(visit.id!));
    AppLocalizations appText = AppLocalizations.of(context)!;
    final String? shopName;
    final String? visitTypeLabel;
    final String? address;
    final Icon icon;

    if (visit.visitTargetType == VisitTargetType.partner) {
      shopName = visit.partnerInfo?.partnerShopName;
      visitTypeLabel = "Partner Visit";
      address = visit.partnerInfo?.partnerShopAddress;
      icon = Icon(Icons.handshake, size: 18, color: colorScheme.tertiaryFixed);
    } else {
      shopName = visit.postcodeName;
      visitTypeLabel = "Area Visit";
      address = "${visit.postcodeName ?? ''}, ${visit.districtName ?? ''}"
          .trim();
      icon = Icon(Icons.public, size: 18, color: colorScheme.tertiaryFixed);
    }

    return IntrinsicWidth(
      child: Container(
        constraints: BoxConstraints(minWidth: 185, maxWidth: 225),
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: colorScheme.secondaryFixedDim.withAlpha((.2 * 255).round()),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: colorScheme.primary.withAlpha((0.1 * 255).round()),
                      shape: BoxShape.circle,
                    ),
                    child: icon,
                  ),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      shopName ?? appText.unknownShop,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodyLarge!.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 5),
              Text(
                address ?? appText.addressNotAvailable,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodySmall!.copyWith(
                  color: colorScheme.tertiaryFixed.withAlpha(
                    (0.5 * 255).round(),
                  ),
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  InkWell(
                    onTap: () {
                      openDialer(visit.partnerInfo?.partnerPhone ?? "0000");
                    },
                    child: Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: colorScheme.secondary.withAlpha(
                          (.4 * 255).round(),
                        ),
                      ),
                      child: Icon(
                        Icons.call,
                        color: colorScheme.secondary,
                        size: 20,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  InkWell(
                    onTap: () async {
                      if (location != null) {
                        await MapLauncher.openMap(location);
                      } else {
                        CustomSnackBar.showWarning(
                          context,
                          "No location configured",
                        );
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: colorScheme.secondary.withAlpha(
                          (.4 * 255).round(),
                        ),
                      ),
                      child: Icon(
                        Icons.near_me,
                        color: colorScheme.secondary,
                        size: 20,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  AppButton(
                    label: "",
                    height: 40,
                    width: 65,
                    icons: action.icon,
                    borderRadius: BorderRadius.circular(25),
                    textStyle: textTheme.bodyMedium!.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                    textColor: action.textColor,
                    bgColor: action.bgColor,
                    loading: isLoading,
                    loaderColor: action.textColor,
                    onPressed: () async {
                      ref
                              .read(
                                visitActionLoadingProvider(visit.id!).notifier,
                              )
                              .state =
                          true;
                      try {
                        if (visit.status == VisitStatus.approved ||
                            visit.status == VisitStatus.started) {
                          if (visit.visitTargetType ==
                                  VisitTargetType.partner &&
                              visit.status == VisitStatus.started &&
                              !ref.watch(visitPlanStateProvider).isCheckedIn) {
                            CustomSnackBar.showError(
                              context,
                              appText.visitPlanCaptureImage,
                            );
                            return;
                          }
                          final result = await action.callback(
                            visit.id!,
                            ref.read(authProvider).token,
                          );

                          if (result.isSuccess) {
                            CustomSnackBar.showSuccess(
                              context,
                              result.errorMessage ??
                                  action.successMessage ??
                                  "Action completed successfully",
                            );

                            if (action is VisitStatusAction<VisitEndResponse>) {
                              final VisitEndResponse response = result.data;
                              Navigator.of(context).push(
                                ScaleRoute(
                                  page: VisitStatusSummary(
                                    visit: visit,
                                    visitResponse: response,
                                  ),
                                ),
                              );
                            }
                            ref
                                .read(visitPlanStateProvider.notifier)
                                .update((state) => VisitPlanState.initial());
                          } else {
                            CustomSnackBar.showError(
                              context,
                              result.errorMessage ??
                                  action.failedMessage ??
                                  "Action failed",
                            );
                          }

                          ref.refresh(dashboardVisitListProvider);
                        } else {
                          await Navigator.of(context).push(
                            ScaleRoute(page: VisitStatusSummary(visit: visit)),
                          );
                        }
                      } catch (e) {
                        if (visit.status == VisitStatus.started ||
                            visit.status == VisitStatus.draft) {
                          CustomSnackBar.showError(
                            context,
                            action.failedMessage ?? "Action failed",
                          );
                        }
                      } finally {
                        ref
                                .read(
                                  visitActionLoadingProvider(
                                    visit.id!,
                                  ).notifier,
                                )
                                .state =
                            false;
                      }
                    },
                  ),
                  visit.status == VisitStatus.started
                      ? SizedBox(width: 10)
                      : SizedBox.shrink(),
                  visit.status == VisitStatus.started
                      ? Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: colorScheme.primary,
                          ),
                          child: InkWell(
                            onTap: () => {
                              visit.visitTargetType == VisitTargetType.partner
                                  ? Navigator.of(context).push(
                                      ScaleRoute(page: InVisit(visit: visit)),
                                    )
                                  : Navigator.of(context).push(
                                      ScaleRoute(
                                        page: AreaInVisit(visit: visit),
                                      ),
                                    ),
                            },
                            child: Icon(
                              Icons.directions_walk,
                              color: colorScheme.surface,
                            ),
                          ),
                        )
                      : SizedBox.shrink(),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeData = Theme.of(context);
    final colorScheme = themeData.colorScheme;
    final textTheme = themeData.textTheme;
    AppLocalizations appText = AppLocalizations.of(context)!;
    final visitResponseAsync = ref.watch(dashboardVisitListProvider);

    return visitResponseAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, st) => Center(
        child: Text(
          appText.failedToLoadVisitPlans,
          style: textTheme.bodyLarge!.copyWith(color: colorScheme.error),
        ),
      ),
      data: (data) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: data.items.isEmpty
            ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.event_available_outlined,
                      size: 48,
                      color: colorScheme.tertiaryFixed.withAlpha(
                        (0.6 * 255).round(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      appText.noVisitPlansForToday,
                      style: textTheme.titleMedium!.copyWith(
                        fontWeight: FontWeight.w600,
                        color: colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      appText.enjoyAFreeDayOr,
                      style: textTheme.bodySmall!.copyWith(
                        color: colorScheme.tertiaryFixed,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          ScaleRoute(page: VisitPlanCreate()),
                        );
                      },
                      child: Text(
                        " ${appText.createNewVisitPlan}",
                        style: textTheme.bodySmall!.copyWith(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.w800,
                          decoration: TextDecoration.underline,
                          decorationColor: colorScheme.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              )
            : Row(
                children: data.items
                    .map(
                      (visit) => Padding(
                        padding: const EdgeInsets.only(right: 12),
                        child: _locationCart(
                          context,
                          ref,
                          colorScheme,
                          textTheme,
                          visit,
                        ),
                      ),
                    )
                    .toList(),
              ),
      ),
    );
  }
}
