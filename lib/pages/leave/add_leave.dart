import 'package:dms_app/l10n/app_localizations.dart';
import 'package:dms_app/models/leave_types.dart';
import 'package:dms_app/providers/auth_provider.dart';
import 'package:dms_app/providers/leave_provider.dart';
import 'package:dms_app/repositories/leave_repo.dart';
import 'package:dms_app/utils/constants.dart';
import 'package:dms_app/widgets/app_button.dart';
import 'package:dms_app/widgets/app_dropdown_field.dart';
import 'package:dms_app/widgets/app_snackbar.dart';
import 'package:dms_app/widgets/app_text_field.dart';
import 'package:dms_app/widgets/date_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AddLeave extends ConsumerStatefulWidget {
  const AddLeave({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _AddLeaveState();
}

class _AddLeaveState extends ConsumerState<AddLeave> {
  final _formKey = GlobalKey<FormState>();

  LeaveTypeModel? _selectedLeaveType;
  DateTime? _selectedStartLeaveDate;
  DateTime? _selectedEndLeaveDate;
  bool _enableHalfDay = false;
  String? _selectedHalfDayType; // Tracks 'First Half' or 'Second Half'
  bool _isLoading = false; // Loading state to prevent duplicate submissions

  final TextEditingController _leaveNameController = TextEditingController();
  final TextEditingController _leaveDescriptionController =
      TextEditingController();

  final LeaveRepo _leaveRepo = LeaveRepo();

  @override
  void dispose() {
    _leaveDescriptionController.dispose();
    _leaveNameController.dispose();
    super.dispose();
  }

  void _submitApplication() async {
    if (_isLoading) return; // Block multiple simultaneous submissions

    // 1. Validate Form Fields (Name & Description TextFields)
    final isFormValid = _formKey.currentState?.validate() ?? false;

    // 2. Validate Leave Type
    if (_selectedLeaveType == null || _selectedLeaveType!.id == null) {
      CustomSnackBar.showError(
        context,
        'Please select a leave category',
        showCloseIcon: true,
      );
      return;
    }

    // 3. Validate Start Date
    if (_selectedStartLeaveDate == null) {
      CustomSnackBar.showError(
        context,
        'Please select a start date',
        showCloseIcon: true,
      );
      return;
    }

    // 4. Validate End Date OR Half Day Slot
    if (!_enableHalfDay) {
      if (_selectedEndLeaveDate == null) {
        CustomSnackBar.showError(
          context,
          'Please select an end date',
          showCloseIcon: true,
        );
        return;
      }

      if (_selectedEndLeaveDate!.isBefore(_selectedStartLeaveDate!)) {
        CustomSnackBar.showError(
          context,
          'End date cannot be earlier than start date',
          showCloseIcon: true,
        );
        return;
      }
    } else {
      // Validate Half Day Selection
      if (_selectedHalfDayType == null) {
        CustomSnackBar.showError(
          context,
          'Please select First Half or Second Half',
          showCloseIcon: true,
        );
        return;
      }
    }

    // 5. Final check for Form validation
    if (!isFormValid) return;

    setState(() => _isLoading = true);

    final finalEndDate = _enableHalfDay
        ? _selectedStartLeaveDate!
        : _selectedEndLeaveDate!;

    String? amOrPm;
    if (_enableHalfDay) {
      amOrPm = _selectedHalfDayType == "First Half" ? "am" : "pm";
    }

    try {
      final token = ref.read(authProvider).token;

      final apiResponse = await _leaveRepo.addLeave(
        token: token,
        holidayStatusId: _selectedLeaveType!.id!,
        dateFrom: _selectedStartLeaveDate!,
        dateTo: finalEndDate,
        name: _leaveNameController.text.trim(),
        description: _leaveDescriptionController.text.trim(),
        requestDateFromPeriod: amOrPm,
        requestUnitHalf: _enableHalfDay,
      );

      // Guard async context check
      if (!mounted) return;

      if (apiResponse.isSuccess) {
        CustomSnackBar.showSuccess(
          context,
          'Application submitted successfully!',
        );
        // Refresh summary cards
        ref.invalidate(leaveListProvider);
        ref.invalidate(leaveTypesProvider);
        Navigator.of(context).pop();
      } else {
        CustomSnackBar.showError(
          context,
          apiResponse.errorMessage ??
              "Failed to apply for leave, please Try again later",
        );
      }
    } catch (e) {
      if (!mounted) return;
      CustomSnackBar.showError(
        context,
        'An unexpected error occurred. Please try again.',
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeData = Theme.of(context);
    final colorScheme = themeData.colorScheme;
    final textTheme = themeData.textTheme;
    AppLocalizations appText = AppLocalizations.of(context)!;
    final leaveTypesProviderAsync = ref.watch(leaveTypesProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          appText.yourVisits,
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
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 15),
          child: GestureDetector(
            onTap: () => FocusScope.of(context).unfocus(),
            behavior: HitTestBehavior.opaque,
            child: SingleChildScrollView(
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Summary Cards
                    leaveTypesProviderAsync.when(
                      data: (result) {
                        final leaveTypes = result.data;
                        if (leaveTypes == null || leaveTypes.isEmpty) {
                          return const SizedBox.shrink();
                        }
                        const List<Color> leaveProgressColors = [
                          Color(0xFFEC5513),
                          Color(0xFF3B82F6),
                          Color(0xFF3DB981),
                          Color(0xFF8B5CF6),
                          Color(0xFFF59E0B),
                        ];

                        return SizedBox(
                          height: 70,
                          child: ListView.separated(
                            shrinkWrap: true,
                            scrollDirection: Axis.horizontal,
                            physics: const AlwaysScrollableScrollPhysics(),
                            itemCount: leaveTypes.length,
                            separatorBuilder: (context, index) =>
                                const SizedBox(width: 8),
                            itemBuilder: (context, index) {
                              final leaveType = leaveTypes[index];
                              final progressColor =
                                  leaveProgressColors[index %
                                      leaveProgressColors.length];
                              return summaryContainer(
                                title: leaveType.name,
                                remainingDays: leaveType.remainingLeaves,
                                bgColor: progressColor,
                                themeData: themeData,
                                appText: appText,
                              );
                            },
                          ),
                        );
                      },
                      loading: () =>
                          const Center(child: CircularProgressIndicator()),
                      error: (error, stack) => Center(
                        child: Text(appText.failedToLoadReturnSummary),
                      ),
                    ),

                    const SizedBox(height: 15),

                    // Leave Name Header
                    Text(
                      appText.leaveName,
                      style: textTheme.bodySmall!.copyWith(
                        color: colorScheme.onSecondaryContainer,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    const SizedBox(height: 5),

                    // Leave Name Field
                    AppTextField(
                      hint: 'Leave Name',
                      textColor: colorScheme.onSecondaryContainer,
                      hintColor: colorScheme.secondaryFixedDim,
                      controller: _leaveNameController,
                      fillColor: colorScheme.surface,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Name cannot be empty';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 15), // Spacing added
                    // Leave Type Header
                    Text(
                      appText.leaveType,
                      style: textTheme.bodySmall!.copyWith(
                        color: colorScheme.onSecondaryContainer,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    const SizedBox(height: 5),

                    // Leave Type Dropdown
                    leaveTypesProviderAsync.when(
                      data: (result) {
                        final leaveTypes = result.data;

                        if (leaveTypes == null || leaveTypes.isEmpty) {
                          return AppDropdownField<LeaveTypeModel>(
                            hint: appText.selectLeaveCategory,
                            value: null,
                            items: const [],
                            onChanged: null,
                            enabled: false,
                          );
                        }

                        return AppDropdownField<LeaveTypeModel>(
                          hint: appText.selectLeaveCategory,
                          value: _selectedLeaveType,
                          fillColor: colorScheme.surface,
                          selectedTextStyle: textTheme.bodyMedium!.copyWith(
                            color: colorScheme.onSecondaryContainer,
                          ),
                          validator: (value) {
                            if (value == null) {
                              return '';
                            }
                            return null;
                          },
                          items: leaveTypes.map((e) {
                            return DropdownMenuItem<LeaveTypeModel>(
                              value: e,
                              child: Text(
                                e.name ?? '',
                                style: textTheme.bodyMedium!.copyWith(
                                  color: colorScheme.secondaryFixedDim,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              _selectedLeaveType = value;
                            });
                          },
                        );
                      },
                      loading: () =>
                          const Center(child: CircularProgressIndicator()),
                      error: (error, stack) => Center(
                        child: Text(appText.failedToLoadReturnSummary),
                      ),
                    ),

                    const SizedBox(height: 15),

                    // Date Pickers
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: DatePicker(
                            title: Text(
                              appText.startDate,
                              style: textTheme.bodySmall!.copyWith(
                                color: colorScheme.onSecondaryContainer,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            height: 50,
                            placeHolder: Text(
                              "mm/dd/yyyy",
                              style: textTheme.bodySmall!.copyWith(
                                color: colorScheme.onSecondaryContainer,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            dateFormat: Constants.mmDdYyyyDateFormat,
                            onDateSelected: (value) {
                              setState(() {
                                _selectedStartLeaveDate = value;
                              });
                            },
                          ),
                        ),

                        const SizedBox(width: 10),

                        // End Date is visually disabled when Half-Day is active
                        Expanded(
                          child: Opacity(
                            opacity: _enableHalfDay ? 0.4 : 1.0,
                            child: IgnorePointer(
                              ignoring: _enableHalfDay,
                              child: DatePicker(
                                title: Text(
                                  appText.endDate,
                                  style: textTheme.bodySmall!.copyWith(
                                    color: colorScheme.onSecondaryContainer,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                height: 50,
                                placeHolder: Text(
                                  _enableHalfDay ? "N/A" : "mm/dd/yyyy",
                                  style: textTheme.bodySmall!.copyWith(
                                    color: colorScheme.onSecondaryContainer,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                dateFormat: Constants.mmDdYyyyDateFormat,
                                onDateSelected: (value) {
                                  setState(() {
                                    _selectedEndLeaveDate = value;
                                  });
                                },
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 15),

                    // Half Day Switch & Options
                    Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 10,
                        horizontal: 12,
                      ),
                      decoration: BoxDecoration(
                        color: colorScheme.secondary.withAlpha(
                          (.2 * 255).round(),
                        ),
                        border: Border.all(
                          color: colorScheme.secondary.withAlpha(
                            (.3 * 255).round(),
                          ),
                          width: 1.3,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.watch_later_rounded,
                                    color: colorScheme.primary,
                                  ),
                                  const SizedBox(width: 10),
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        appText.applyForHalfDay,
                                        style: textTheme.bodySmall!.copyWith(
                                          color:
                                              colorScheme.onSecondaryContainer,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 5),
                                      Text(
                                        appText.deducthalfDaysFromBalance,
                                        style: textTheme.bodySmall!.copyWith(
                                          fontSize: 8,
                                          color: colorScheme.tertiaryFixed
                                              .withAlpha((.8 * 255).round()),
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              Transform.scale(
                                scale: .75,
                                child: Switch(
                                  value: _enableHalfDay,
                                  onChanged: (value) {
                                    setState(() {
                                      _enableHalfDay = value;
                                      if (_enableHalfDay) {
                                        _selectedEndLeaveDate = null;
                                        _selectedHalfDayType ??= 'First Half';
                                      } else {
                                        _selectedHalfDayType = null;
                                      }
                                    });
                                  },
                                ),
                              ),
                            ],
                          ),

                          // First Half / Second Half Choice Chips
                          if (_enableHalfDay) ...[
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  child: ChoiceChip(
                                    label: Center(
                                      child: Text(
                                        'First Half',
                                        style: textTheme.bodySmall!.copyWith(
                                          color:
                                              _selectedHalfDayType ==
                                                  'First Half'
                                              ? colorScheme.onPrimary
                                              : colorScheme.onSurface,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    selected:
                                        _selectedHalfDayType == 'First Half',
                                    selectedColor: colorScheme.primary,
                                    onSelected: (selected) {
                                      if (selected) {
                                        setState(() {
                                          _selectedHalfDayType = 'First Half';
                                        });
                                      }
                                    },
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: ChoiceChip(
                                    label: Center(
                                      child: Text(
                                        'Second Half',
                                        style: textTheme.bodySmall!.copyWith(
                                          color:
                                              _selectedHalfDayType ==
                                                  'Second Half'
                                              ? colorScheme.onPrimary
                                              : colorScheme.onSurface,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    selected:
                                        _selectedHalfDayType == 'Second Half',
                                    selectedColor: colorScheme.primary,
                                    onSelected: (selected) {
                                      if (selected) {
                                        setState(() {
                                          _selectedHalfDayType = 'Second Half';
                                        });
                                      }
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),

                    const SizedBox(height: 15),

                    // Reason Text Header
                    Text(
                      appText.reasonForLeave,
                      style: textTheme.bodySmall!.copyWith(
                        color: colorScheme.onSecondaryContainer,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    const SizedBox(height: 5),

                    // Reason TextFormField
                    TextFormField(
                      minLines: 4,
                      maxLines: 5,
                      keyboardType: TextInputType.multiline,
                      style: textTheme.bodyMedium!.copyWith(
                        color: colorScheme.onSecondaryContainer,
                      ),
                      controller: _leaveDescriptionController,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Description cannot be empty';
                        }
                        return null;
                      },
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: colorScheme.surface,
                        hintText: appText.brieflyExplainYourAbsence,
                        hintStyle: textTheme.bodyMedium!.copyWith(
                          color: colorScheme.secondaryFixedDim,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: colorScheme.tertiaryFixed.withAlpha(80),
                            width: 1.2,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: colorScheme.tertiaryFixed,
                            width: 2,
                          ),
                        ),
                        errorBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Colors.red,
                            width: 1.5,
                          ),
                        ),
                        focusedErrorBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Colors.red,
                            width: 2,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 15),

                    // Submit Button
                    AppButton(
                      label: appText.submitApplication,
                      bgColor: colorScheme.primary,
                      onPressed: _isLoading ? null : _submitApplication,
                      loading: _isLoading,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget summaryContainer({
    String? title,
    double? remainingDays,
    required Color bgColor,
    required ThemeData themeData,
    required AppLocalizations appText,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      width: 120,
      decoration: BoxDecoration(
        color: bgColor.withAlpha((0.1 * 255).round()),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: bgColor.withAlpha((.5 * 255).round()),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title ?? appText.unknown,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: themeData.textTheme.bodySmall!.copyWith(
              color: themeData.colorScheme.tertiaryFixed.withAlpha(
                (.9 * 255).round(),
              ),
            ),
          ),
          if (remainingDays != null) ...[
            const SizedBox(height: 4),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  remainingDays.toStringAsFixed(1),
                  style: themeData.textTheme.headlineSmall!.copyWith(
                    color: themeData.colorScheme.onSecondaryContainer,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 3),
                Text(
                  appText.days,
                  style: themeData.textTheme.bodySmall!.copyWith(
                    color: themeData.colorScheme.tertiaryFixed.withAlpha(
                      (.7 * 255).round(),
                    ),
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
