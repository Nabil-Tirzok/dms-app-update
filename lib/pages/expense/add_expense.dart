import 'dart:io';

import 'package:dms_app/l10n/app_localizations.dart';
import 'package:dms_app/providers/auth_provider.dart';
import 'package:dms_app/providers/expense_provider.dart';
import 'package:dms_app/repositories/expense_repo.dart';
import 'package:dms_app/utils/api_response_handler.dart';
import 'package:dms_app/utils/pick_image.dart';
import 'package:dms_app/widgets/app_button.dart';
import 'package:dms_app/widgets/app_dropdown_field.dart';
import 'package:dms_app/widgets/app_snackbar.dart';
import 'package:dms_app/widgets/app_text_field.dart';
import 'package:dms_app/widgets/date_picker.dart';
import 'package:dms_app/widgets/image_picker.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

class CreateExpense extends ConsumerStatefulWidget {
  const CreateExpense({super.key});

  @override
  ConsumerState<CreateExpense> createState() => _CreateExpenseState();
}

class _CreateExpenseState extends ConsumerState<CreateExpense> {
  // Track visual error state for fields that don't natively use FormState validation borders
  bool _nameHasError = false;
  bool _typeHasError = false;
  bool _amountHasError = false;
  bool _dateHasError = false;
  bool _descriptionHasError = false;
  bool _evidenceHasError = false;

  XFile? _photoEvidence;
  String? _selectedExpenseType;
  DateTime? _selectedExpenseDate;
  bool _isLoading = false;

  final TextEditingController _expenseNameController = TextEditingController();
  final TextEditingController _expenseAmountController =
      TextEditingController();
  final TextEditingController _expenseDescriptionController =
      TextEditingController();

  final ImagePicker _picker = ImagePicker();
  final ExpenseRepo _expenseRepo = ExpenseRepo();

  Future<void> _showImageSourcePicker(BuildContext context) async {
    showModalBottomSheet(
      context: context,
      builder: (bottomSheetContext) => AppImagePicker(
        onActionSelected: (action) async {
          final ImageSource source = action == ImagePickAction.camera
              ? ImageSource.camera
              : ImageSource.gallery;

          final XFile? pickedFile = await _picker.pickImage(
            source: source,
            imageQuality: 85,
          );

          if (pickedFile != null) {
            setState(() {
              _photoEvidence = pickedFile;
              _evidenceHasError = false; // Clear error upon selection
            });
          }
        },
      ),
    );
  }

  // 1. Change to Future<void>
  Future<void> _submitForm() async {
    // 1. Dismiss standard layout keyboards
    FocusScope.of(context).unfocus();

    // 2. Compute live validation parameters synchronously
    final expenseName = _expenseNameController.text.trim();
    final expenseAmountText = _expenseAmountController.text.trim();
    final expenseDescription = _expenseDescriptionController.text.trim();

    // Try parsing values to verify correctness
    final int? parsedType = int.tryParse(_selectedExpenseType ?? '');
    final double? parsedAmount = double.tryParse(expenseAmountText);

    setState(() {
      _nameHasError = expenseName.isEmpty;
      _typeHasError = parsedType == null;
      _amountHasError = expenseAmountText.isEmpty || parsedAmount == null;
      _dateHasError = _selectedExpenseDate == null;
      _evidenceHasError = _photoEvidence == null;
      _descriptionHasError = false;
      _isLoading = true;
    });

    // 3. Aggregate results
    final bool isFormValid =
        !_nameHasError &&
        !_typeHasError &&
        !_amountHasError &&
        !_dateHasError &&
        !_descriptionHasError &&
        !_evidenceHasError;

    final appText = AppLocalizations.of(context)!;

    if (isFormValid) {
      CustomSnackBar.showInfo(
        context,
        appText.processingExpenseSubmission,
        showCloseIcon: true,
        duration: const Duration(milliseconds: 500),
      );

      ApiResult<Map<String, dynamic>> response = await _expenseRepo
          .addNewExpense(
            token: ref.read(authProvider).token,
            expenseName: expenseName,
            expenseType: parsedType!,
            expenseAmount: parsedAmount!,
            expenseDate: _selectedExpenseDate!,
            expenseDescription: expenseDescription,
            expenseEvidence: _photoEvidence!,
          );

      if (response.isSuccess) {
        CustomSnackBar.showSuccess(
          context,
          appText.expenseAddedSuccessfully,
          showCloseIcon: true,
          duration: const Duration(seconds: 4),
        );

        if (mounted) {
          ref.invalidate(expenseListProvider);
          ref.invalidate(expenseSummaryProvider);
          Navigator.of(context).pop();
        }
        return;
      }

      CustomSnackBar.showError(
        context,
        appText.failedToCreateExpenseSuccessfully,
        showCloseIcon: true,
        duration: const Duration(seconds: 4),
      );
    } else {
      CustomSnackBar.showError(
        context,
        appText.completeAllHighlightedSection,
        showCloseIcon: true,
      );
    }

    setState(() {
      _isLoading = false;
    });
  }

  @override
  void dispose() {
    _expenseNameController.dispose();
    _expenseAmountController.dispose();
    _expenseDescriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeData = Theme.of(context);
    final colorScheme = themeData.colorScheme;
    final textTheme = themeData.textTheme;
    final appText = AppLocalizations.of(context)!;
    final expenseTypesAsync = ref.watch(expenseTypesProvider);

    return Scaffold(
      backgroundColor: themeData.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          appText.addExpense,
          style: textTheme.titleMedium!.copyWith(
            color: colorScheme.primary,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: themeData.colorScheme.primary),
          onPressed: () => Navigator.of(context).pop(),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        behavior: HitTestBehavior.opaque,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 8.0,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  // --- EXPENSE NAME FIELD ---
                  boxContainer(
                    context: context,
                    hasError: _nameHasError,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        formLabel(
                          appText.expenseName,
                          true,
                          textTheme.bodySmall!.copyWith(
                            color: colorScheme.secondaryFixedDim,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),

                        AppTextField(
                          hint: "e.g., Client Lunch, Office Supplies",
                          height: 45,
                          controller: _expenseNameController,
                          hintColor: colorScheme.secondaryFixedDim,
                          textColor: colorScheme.onSecondaryContainer,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return ''; // Returns error border status
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // --- EXPENSE TYPE DROPDOWN ---
                  boxContainer(
                    context: context,
                    hasError: _typeHasError,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        formLabel(
                          appText.expenseType,
                          true,
                          textTheme.bodySmall!.copyWith(
                            color: colorScheme.secondaryFixedDim,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        expenseTypesAsync.when(
                          data: (result) {
                            final expenseTypes = result.data;

                            if (expenseTypes == null || expenseTypes.isEmpty) {
                              return AppDropdownField<String>(
                                hint: appText.selectExpenseType,
                                value: null,
                                items: const [],
                                onChanged: null,
                                enabled: false,
                              );
                            }

                            return AppDropdownField<String>(
                              hint: appText.selectExpenseType,
                              value: _selectedExpenseType,
                              selectedTextStyle: textTheme.bodyMedium!.copyWith(
                                color: colorScheme.onSecondaryContainer,
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return '';
                                }
                                return null;
                              },
                              items: expenseTypes.map((e) {
                                return DropdownMenuItem<String>(
                                  value: e.id.toString(),
                                  child: Text(
                                    e.name!,
                                    style: textTheme.bodyMedium!.copyWith(
                                      color: colorScheme.secondaryFixedDim,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                );
                              }).toList(),
                              onChanged: (value) {
                                setState(() {
                                  _selectedExpenseType = value;
                                });
                              },
                            );
                          },
                          loading: () =>
                              Center(child: const CircularProgressIndicator()),
                          error: (error, stack) => Center(
                            child: Text(appText.failedToLoadReturnSummary),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  boxContainer(
                    context: context,
                    hasError: _amountHasError,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        formLabel(
                          appText.expenseAmount,
                          true,
                          textTheme.bodySmall!.copyWith(
                            color: colorScheme.secondaryFixedDim,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        AppTextField(
                          hint: "0.0",
                          hintColor: colorScheme.secondaryFixedDim,
                          textColor: colorScheme.onSecondaryContainer,
                          height: 45,
                          controller: _expenseAmountController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r'^\d*\.?\d*'),
                            ),
                          ],
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return '';
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // --- DATE PICKER CONTAINER WITH TARGETED ERROR BORDER ---
                  boxContainer(
                    context: context,
                    hasError: _dateHasError,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        DatePicker(
                          title: Text(
                            appText.expenseDate,
                            style: textTheme.bodySmall!.copyWith(
                              color: colorScheme.secondaryFixedDim,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          isMandatory: true,
                          datePickertextStyle: textTheme.bodySmall!.copyWith(
                            color: colorScheme.secondaryFixedDim,
                            fontWeight: FontWeight.w700,
                          ),
                          onDateSelected: (value) {
                            setState(() {
                              _selectedExpenseDate = value;
                              _dateHasError = false;
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // --- DESCRIPTION FIELD ---
                  boxContainer(
                    context: context,
                    hasError: _descriptionHasError,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        formLabel(
                          appText.expenseDescription,
                          true,
                          textTheme.bodySmall!.copyWith(
                            color: colorScheme.secondaryFixedDim,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          minLines: 2,
                          maxLines: 3,
                          keyboardType: TextInputType.multiline,
                          style: textTheme.bodyMedium!.copyWith(
                            color: colorScheme.onSecondaryContainer,
                          ),
                          controller: _expenseDescriptionController,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Description cannot be empty';
                            }
                            return null;
                          },
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: colorScheme.surface,
                            hintText: appText.expenseAdditionalNotes,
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
                            // Added explicit error border handling configuration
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
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // --- PHOTO EVIDENCE CONTAINER WITH TARGETED ERROR BORDER ---
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 20,
                    ),
                    decoration: BoxDecoration(
                      color: colorScheme.primary,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _evidenceHasError
                            ? Colors.redAccent
                            : Colors.transparent,
                        width: _evidenceHasError ? 2.5 : 0,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withAlpha((0.1 * 255).round()),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: _photoEvidence == null
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    appText.expenseEvidence,
                                    style: textTheme.bodyLarge!.copyWith(
                                      color: colorScheme.surface,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const Text(
                                    ' *',
                                    style: TextStyle(
                                      color: Colors.red,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                appText.addExpenseEvidence,
                                style: textTheme.bodySmall!.copyWith(
                                  color: colorScheme.secondaryFixedDim,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 12),
                              AppButton(
                                label: appText.capturePhoto,
                                icons: const Icon(
                                  Icons.camera_alt_outlined,
                                  size: 25,
                                ),
                                textColor: colorScheme.onSecondaryContainer,
                                textStyle: textTheme.bodyMedium!.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                                width: 200,
                                borderRadius: BorderRadius.circular(30),
                                bgColor: colorScheme.secondary,
                                onPressed: () async {
                                  FocusManager.instance.primaryFocus?.unfocus();

                                  // Wait until keyboard is completely dismissed
                                  await Future.delayed(
                                    const Duration(milliseconds: 100),
                                  );

                                  if (!mounted) return;

                                  _showImageSourcePicker(context);
                                },
                              ),
                            ],
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    appText.expenseEvidence,
                                    style: textTheme.bodyLarge!.copyWith(
                                      color: colorScheme.surface,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.delete_outline,
                                      color: Colors.white,
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        _photoEvidence = null;
                                      });
                                    },
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Stack(
                                children: [
                                  DottedBorder(
                                    options: RoundedRectDottedBorderOptions(
                                      dashPattern: const [6, 3],
                                      strokeWidth: 1.5,
                                      color: colorScheme.secondary,
                                      radius: const Radius.circular(8),
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: Image.file(
                                        File(_photoEvidence!.path),
                                        height: 160,
                                        width: double.infinity,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    bottom: 8,
                                    right: 8,
                                    child: CircleAvatar(
                                      backgroundColor: Colors.black.withAlpha(
                                        150,
                                      ),
                                      child: IconButton(
                                        icon: const Icon(
                                          Icons.camera_alt,
                                          color: Colors.white,
                                          size: 20,
                                        ),
                                        onPressed: () =>
                                            _showImageSourcePicker(context),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                  ),
                  const SizedBox(height: 24),

                  // --- SUBMIT ACTION BUTTON ---
                  AppButton(
                    label: appText.submitExpense,
                    bgColor: colorScheme.primary,
                    icon: Icons.play_arrow,
                    borderRadius: BorderRadius.circular(12),
                    onPressed: _submitForm, // Connected the validation function
                    loading: _isLoading,
                    loaderColor: colorScheme.primary,
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget boxContainer({
    required Widget child,
    required BuildContext context,
    bool hasError = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      width: double.infinity,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: hasError
              ? Colors.red
              : Colors.transparent, // Displays red card framework outline
          width: hasError ? 1.5 : 0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha((0.1 * 255).round()),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget formLabel(String text, bool isMandatory, TextStyle style) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(text, style: style),
        if (isMandatory)
          const Text(
            ' *',
            style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
          ),
      ],
    );
  }
}
