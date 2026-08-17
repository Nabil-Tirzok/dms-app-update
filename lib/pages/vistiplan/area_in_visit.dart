import 'dart:async';

import 'package:dms_app/l10n/app_localizations.dart';
import 'package:dms_app/models/visit_end_response.dart';
import 'package:dms_app/models/visit_info.dart';
import 'package:dms_app/models/visit_plan_state.dart';
import 'package:dms_app/pages/partner_create/partner_create.dart';
import 'package:dms_app/pages/vistiplan/area_check_in.dart';
import 'package:dms_app/providers/auth_provider.dart';
import 'package:dms_app/providers/visit_provider.dart';
import 'package:dms_app/repositories/visit_repo.dart';
import 'package:dms_app/utils/animated_route.dart';
import 'package:dms_app/utils/api_response_handler.dart';
import 'package:dms_app/utils/intl_utils.dart';
import 'package:dms_app/utils/json_parse.dart';
import 'package:dms_app/widgets/app_button.dart';
import 'package:dms_app/widgets/app_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AreaInVisit extends ConsumerStatefulWidget {
  final Visit visit;
  const AreaInVisit({super.key, required this.visit});

  @override
  ConsumerState<AreaInVisit> createState() => _AreaInVisitState();
}

class _AreaInVisitState extends ConsumerState<AreaInVisit> {
  late Duration? duration;
  late Timer _timer;
  late DateTime? startTime;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    startTime = JsonParse.asDateTime(widget.visit.startTime, "", {});
    duration = IntlUtils.getDurationWithSeconds(startTime);
    _timer = Timer.periodic(Duration(seconds: 1), (timer) {
      setState(() {
        duration = IntlUtils.getDurationWithSeconds(startTime);
      });
    });
    Future.microtask(() {
      if (widget.visit.shops != null && widget.visit.shops!.isNotEmpty) {
        ref.read(areaVisitProvider.notifier).state = widget.visit.shops!.length;
      }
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
    AppLocalizations appText = AppLocalizations.of(context)!;
    final visitPlanState = ref.watch(visitPlanStateProvider);
    final hasNotes =
        visitPlanState.notes != null && visitPlanState.notes!.isNotEmpty;

    String display = "";
    if (duration != null) {
      final hours = duration!.inHours;
      final minutes = duration!.inMinutes % 60;
      final seconds = duration!.inSeconds % 60;

      display =
          "${hours.toString().padLeft(2, '0')} : "
          "${minutes.toString().padLeft(2, '0')} : "
          "${seconds.toString().padLeft(2, '0')}";
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(
          appText.areaInVisit,
          style: themeData.textTheme.headlineMedium!.copyWith(
            color: themeData.colorScheme.primary,
            fontSize: 18,
          ),
        ),
        backgroundColor: themeData.scaffoldBackgroundColor,
        leadingWidth: 56,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: themeData.colorScheme.primary),
          onPressed: () => {Navigator.of(context).pop()},
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsetsGeometry.symmetric(
            horizontal: 15,
            vertical: 5,
          ),
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "${widget.visit.postcodeName ?? appText.unknown} ${appText.exploration}",
                        style: themeData.textTheme.bodyLarge!.copyWith(
                          color: themeData.colorScheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: 5),
                      Text(
                        "${appText.startedAt} ${IntlUtils.formatHhMmAmPm(startTime)}",
                        style: themeData.textTheme.bodySmall!.copyWith(
                          color: themeData.colorScheme.secondaryFixedDim,
                        ),
                      ),

                      SizedBox(height: 8),

                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 20,
                        ),
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: themeData.colorScheme.surface,
                          border: Border.all(
                            color: themeData.colorScheme.secondaryFixedDim
                                .withAlpha((.15 * 255).toInt()),
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text(
                              appText.visitDuration,
                              style: themeData.textTheme.bodySmall!.copyWith(
                                color: themeData.colorScheme.secondaryFixedDim,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              display,
                              style: themeData.textTheme.headlineLarge!
                                  .copyWith(
                                    color: themeData.colorScheme.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: 10),

                      InkWell(
                        onTap: () {
                          Navigator.of(
                            context,
                          ).push(ScaleRoute(page: AddPartner()));
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 25,
                          ),
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: themeData.colorScheme.surface,
                            border: Border.all(
                              color: themeData.colorScheme.secondaryFixedDim
                                  .withAlpha((.15 * 255).toInt()),
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: themeData.colorScheme.primary
                                      .withAlpha((.15 * 255).round()),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.people,
                                  color: themeData.colorScheme.primary,
                                ),
                              ),
                              SizedBox(height: 10),
                              Text(
                                appText.addNewPartner,
                                style: themeData.textTheme.bodySmall!.copyWith(
                                  color: themeData
                                      .colorScheme
                                      .onSecondaryContainer,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      SizedBox(height: 8),

                      Row(
                        children: [
                          Expanded(
                            child: _buildItems(
                              themeData,
                              hasNotes ? appText.editNotes : appText.addNotes,
                              hasNotes
                                  ? Icons.edit_document
                                  : Icons.edit_note_sharp,
                              () {
                                _showNotesModal(context);
                              },
                              hasNotes,
                            ),
                          ),
                          SizedBox(width: 5),
                          Expanded(
                            child: _buildItems(
                              themeData,
                              appText.checkIn,
                              Icons.camera_alt,
                              () {
                                Navigator.of(context).push(
                                  ScaleRoute(
                                    page: AreaCheckInPage(visit: widget.visit),
                                  ),
                                );
                              },
                              false,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 25,
                        ),
                        decoration: BoxDecoration(
                          color: themeData.colorScheme.secondary.withAlpha(
                            (.25 * 255).toInt(),
                          ),
                          border: Border.all(
                            color: themeData.colorScheme.secondaryFixedDim
                                .withAlpha((.15 * 255).toInt()),
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          children: [
                            Text(
                              ref
                                  .read(areaVisitProvider.notifier)
                                  .state
                                  .toString(),
                              style: themeData.textTheme.headlineMedium!
                                  .copyWith(
                                    color: themeData.colorScheme.primary,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                            SizedBox(height: 5),
                            Text(
                              appText.shopsVisited,
                              style: themeData.textTheme.bodyMedium!.copyWith(
                                color: themeData.colorScheme.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              AppButton(
                label: appText.endVisit,
                onPressed: () async {
                  try {
                    setState(() {
                      isLoading = true;
                    });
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
                      ref.invalidate(areaVisitProvider);
                      CustomSnackBar.showSuccess(
                        context,
                        "Visit ended successfully",
                      );
                      ref.invalidate(dashboardVisitListProvider);
                      ref.invalidate(visitHomeListProvider);
                      ref.invalidate(visitSummaryProvider);
                      ref
                          .read(visitPlanStateProvider.notifier)
                          .update((state) => VisitPlanState.initial());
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
                  }
                },
                loading: isLoading,
                loaderColor: themeData.colorScheme.primary,
                icon: Icons.stop_circle,
                bgColor: themeData.colorScheme.primary,
                borderRadius: BorderRadius.circular(12),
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
                    icon: Icon(Icons.close, color: theme.colorScheme.primary),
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
              const SizedBox(height: 15),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildItems(
    ThemeData themeData,
    String label,
    IconData icon,
    VoidCallback onTap,
    bool isActive,
  ) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 25),
        decoration: BoxDecoration(
          color: isActive
              ? themeData.colorScheme.primary.withAlpha((0.15 * 255).round())
              : themeData.colorScheme.surface,
          border: isActive
              ? Border.all(
                  color: themeData.colorScheme.primary.withAlpha(100),
                  width: 1.5,
                )
              : Border.all(
                  color: themeData.colorScheme.secondaryFixedDim.withAlpha(
                    (.15 * 255).toInt(),
                  ),
                ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: themeData.colorScheme.primary.withAlpha(
                  (.15 * 255).round(),
                ),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: themeData.colorScheme.primary),
            ),
            SizedBox(height: 10),
            Text(
              label,
              style: themeData.textTheme.bodySmall!.copyWith(
                color: themeData.colorScheme.onSecondaryContainer,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
