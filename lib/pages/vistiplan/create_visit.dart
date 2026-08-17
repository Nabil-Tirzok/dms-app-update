import 'package:dms_app/l10n/app_localizations.dart';
import 'package:dms_app/models/area.dart';
import 'package:dms_app/models/auth_info.dart';
import 'package:dms_app/models/district.dart';
import 'package:dms_app/models/partner.dart';
import 'package:dms_app/models/visit_info.dart';
import 'package:dms_app/models/visit_purpose.dart';
import 'package:dms_app/pages/partner_create/potential_items.dart';
import 'package:dms_app/providers/address_provider.dart';
import 'package:dms_app/providers/auth_provider.dart';
import 'package:dms_app/providers/partnerlist_provider.dart';
import 'package:dms_app/providers/visit_provider.dart';
import 'package:dms_app/repositories/visit_repo.dart';
import 'package:dms_app/utils/constants.dart';
import 'package:dms_app/widgets/app_button.dart';
import 'package:dms_app/widgets/app_snackbar.dart';
import 'package:dms_app/widgets/app_time_picker.dart';
import 'package:dms_app/widgets/date_picker.dart';
import 'package:dms_app/widgets/dropdown_widget.dart';
import 'package:dms_app/widgets/reload.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';

class VisitPlanCreate extends ConsumerStatefulWidget {
  const VisitPlanCreate({super.key});

  @override
  ConsumerState<VisitPlanCreate> createState() => _VisitPlanCreateState();
}

class _VisitPlanCreateState extends ConsumerState<VisitPlanCreate> {
  String? _selectedRole;
  TimeOfDay? _selectedTime;
  DateTime? _selectedVisitDate;
  PartnerDetailedInfo? _selectedPartner;
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _visitPriorityController =
      TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  final TextEditingController districtController = TextEditingController();
  final TextEditingController areaController = TextEditingController();
  VisitTargetType _visitTargetType = VisitTargetType.partner;

  final Set<int> _selectedPurposeIds = {};

  List<int> getSelectedPurposes() {
    return _selectedPurposeIds.toList();
  }

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _visitPriorityController.dispose();
    _notesController.dispose();
    districtController.dispose();
    areaController.dispose();
    super.dispose();
  }

  void _showSelectTypeSnack() {
    if (!mounted) return;

    CustomSnackBar.showWarning(context, "Please select Partner Type first.");
  }

  bool _validateAndSubmit() {
    if (_visitTargetType == VisitTargetType.partner &&
        _selectedPartner == null) {
      CustomSnackBar.showWarning(context, "Please select a partner.");
      return false;
    }

    if (_visitTargetType == VisitTargetType.area) {
      final selectedDistrict = ref.read(selectedDistrictProvider);
      final selectedArea = ref.read(selectedAreaProvider);

      if (selectedDistrict == null || selectedDistrict.isEmpty) {
        CustomSnackBar.showWarning(context, "Please select a district.");
        return false;
      }
      if (selectedArea == null || selectedArea.isEmpty) {
        CustomSnackBar.showWarning(context, "Please select an area.");
        return false;
      }
    }

    if (_selectedVisitDate == null) {
      CustomSnackBar.showWarning(context, "Please select a visit date.");
      return false;
    }

    if (_selectedTime == null) {
      CustomSnackBar.showWarning(context, "Please select expected time.");
      return false;
    }

    final purposes = getSelectedPurposes();
    if (purposes.isEmpty) {
      CustomSnackBar.showWarning(
        context,
        "Please select at least one visit purpose.",
      );
      return false;
    }

    if (_visitPriorityController.text.trim().isEmpty) {
      CustomSnackBar.showWarning(context, "Please select visit priority.");
      return false;
    }

    return true;
  }

  void _switchToPartner() {
    setState(() {
      _visitTargetType = VisitTargetType.partner;
    });

    districtController.clear();
    areaController.clear();
    ref.read(selectedDistrictProvider.notifier).state = null;
    ref.read(selectedAreaProvider.notifier).state = null;
  }

  void _switchToArea() {
    setState(() {
      _visitTargetType = VisitTargetType.area;
      _selectedRole = null;
      _searchController.clear();
      _selectedPartner = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final themeData = Theme.of(context);
    final colorScheme = themeData.colorScheme;
    final textTheme = themeData.textTheme;
    AppLocalizations appText = AppLocalizations.of(context)!;

    final visitPurposeAsync = ref.watch(visitPurposesProvider);
    final AsyncValue<List<District>> districtAsync = ref.watch(
      districtProvider,
    );
    final String? selectedDistrict = ref.watch(selectedDistrictProvider);

    // Only watch areaProvider when we have a selected district
    final AsyncValue<List<Area>>? areaAsync =
        (selectedDistrict == null || selectedDistrict.isEmpty)
        ? null
        : ref.watch(areaProvider(selectedDistrict));

    // Keep text controller in sync with provider state (useful when navigating back etc.)
    if (selectedDistrict != null &&
        districtController.text != selectedDistrict) {
      districtController.text = selectedDistrict;
    }

    final dropDownItems = [
      DropdownMenuItem(
        value: UserRole.dealer.value,
        child: Text(
          UserRole.dealer.displayName,
          style: textTheme.bodySmall!.copyWith(
            color: colorScheme.onSecondaryContainer,
          ),
        ),
      ),
      DropdownMenuItem(
        value: UserRole.retailer.value,
        child: Text(
          UserRole.retailer.displayName,
          style: textTheme.bodySmall!.copyWith(
            color: colorScheme.onSecondaryContainer,
          ),
        ),
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          appText.createVisit,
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
        child: SafeArea(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildTypeToggle(colorScheme, textTheme),

                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  transitionBuilder:
                      (Widget child, Animation<double> animation) {
                        return FadeTransition(
                          opacity: animation,
                          child: SizeTransition(
                            sizeFactor: animation,
                            axisAlignment: -1.0,
                            child: child,
                          ),
                        );
                      },
                  child: _visitTargetType == VisitTargetType.partner
                      ? _buildPartnerBasedView(
                          colorScheme,
                          textTheme,
                          appText,
                          dropDownItems,
                        )
                      : _buildAreaBasedView(
                          colorScheme,
                          textTheme,
                          appText,
                          districtAsync,
                          areaAsync,
                          selectedDistrict,
                        ),
                ),
                SizedBox(height: 15),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          DatePicker(
                            title: Text(
                              appText.visitDate,
                              style: textTheme.bodyMedium!.copyWith(
                                color: colorScheme.onSecondaryContainer,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            dateFormat: Constants.ddMMMYYYYSpaceDateFormat,
                            onDateSelected: (value) =>
                                _selectedVisitDate = value,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(width: 10),

                    Expanded(
                      child: TimePicker(
                        title: Text(
                          appText.expectedTime,
                          style: textTheme.bodyMedium!.copyWith(
                            color: colorScheme.onSecondaryContainer,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        onTimeSelected: (t) {
                          setState(() {
                            _selectedTime = t;
                          });
                        },
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 15),
                Text(
                  appText.visitPurpose,
                  style: textTheme.bodyMedium!.copyWith(
                    color: colorScheme.onSecondaryContainer,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                SizedBox(height: 5),

                _getVisitPurposeWidget(
                  colorScheme,
                  textTheme,
                  visitPurposeAsync,
                ),

                SizedBox(height: 15),

                Text(
                  appText.priority,
                  style: textTheme.bodyMedium!.copyWith(
                    color: colorScheme.onSecondaryContainer,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                SizedBox(height: 5),

                SizedBox(
                  height: 48,
                  child: PotentialSelector(
                    items: ["High", "Medium", "Low"],
                    backgroundColor: colorScheme.surface,
                    selectedBgColor: colorScheme.primary.withAlpha(
                      (.15 * 255).round(),
                    ),
                    controller: _visitPriorityController,
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),

                SizedBox(height: 15),

                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      appText.notes,
                      style: textTheme.bodyMedium!.copyWith(
                        color: colorScheme.onSecondaryContainer,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    SizedBox(width: 7),

                    Text(
                      appText.optional,
                      style: textTheme.bodyMedium!.copyWith(
                        color: colorScheme.secondaryFixedDim,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 7),

                TextFormField(
                  minLines: 2,
                  maxLines: 3,
                  keyboardType: TextInputType.multiline,
                  style: TextStyle(color: colorScheme.tertiaryFixed),
                  controller: _notesController,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: colorScheme.surface,
                    hintText: "Add any additional context for this visit...",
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
                  ),
                ),

                SizedBox(height: 20),

                AppButton(
                  label: appText.saveVisitPlan,
                  onPressed: () async {
                    if (!_validateAndSubmit()) return;

                    try {
                      await VisitRepo().createVisit(
                        visitTargetType: _visitTargetType,
                        partnerId: _selectedPartner?.id!,
                        partnerType: _selectedPartner?.appRole?.value,
                        districtId: int.tryParse(
                          ref.read(selectedDistrictProvider) ?? '',
                        ),
                        postcodeId: int.tryParse(
                          ref.read(selectedAreaProvider) ?? '',
                        ),
                        visitDate: _selectedVisitDate!,
                        expectedTime: _selectedTime!,
                        visitPurpose: getSelectedPurposes(),
                        priority: _visitPriorityController.text.trim(),
                        notes: _notesController.text,
                        token: ref.read(authProvider).token,
                      );
                      CustomSnackBar.showSuccess(
                        context,
                        "Visit plan created successfully.",
                      );

                      ref.invalidate(visitSummaryProvider);
                      ref.invalidate(dashboardVisitListProvider);
                      Navigator.of(context).pop(true);
                    } catch (e) {
                      if (!mounted) return;
                      CustomSnackBar.showError(
                        context,
                        "Failed to create visit plan. Please try again.",
                      );
                      return;
                    }
                  },
                  bgColor: colorScheme.primary,
                  borderRadius: BorderRadius.circular(25),
                  icon: Icons.save,
                ),

                SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _getVisitPurposeWidget(
    ColorScheme colorScheme,
    TextTheme textTheme,
    AsyncValue apiAsync,
  ) {
    // graceful handling of provider states
    return apiAsync.when(
      loading: () => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: Center(
          child: SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(),
          ),
        ),
      ),
      error: (err, st) => Padding(
        padding: const EdgeInsets.all(12),
        child: Text(
          "Failed to load visit purposes",
          style: textTheme.bodySmall!.copyWith(
            color: colorScheme.onSecondaryContainer,
          ),
        ),
      ),
      data: (apiResult) {
        final dynamic result = apiResult;
        List<VisitPurpose> purposes = [];

        if (result is List<VisitPurpose>) {
          purposes = List.from(result);
        } else if (result != null) {
          final maybeList =
              (result.data ?? result.items ?? result.result ?? []);
          if (maybeList is List<VisitPurpose>) {
            purposes = List.from(maybeList);
          } else if (maybeList is List) {
            // If the parser returned raw maps and you need to map them, do so here.
            purposes = maybeList.whereType<VisitPurpose>().toList();
          }
        }

        // sort by id (nulls last)
        purposes.sort((a, b) {
          if (a.id == null && b.id == null) return 0;
          if (a.id == null) return 1;
          if (b.id == null) return -1;
          return a.id!.compareTo(b.id!);
        });

        if (purposes.isEmpty) {
          return Padding(
            padding: const EdgeInsets.all(12),
            child: Text(
              "No visit purposes found.",
              style: textTheme.bodySmall!.copyWith(
                color: colorScheme.onSecondaryContainer,
              ),
            ),
          );
        }

        return Wrap(
          spacing: 10,
          runSpacing: 8,
          children: purposes.map((purpose) {
            final id = purpose.id;
            final label =
                purpose.name ?? purpose.code ?? (id?.toString() ?? 'N/A');
            final isSelected = id != null && _selectedPurposeIds.contains(id);

            return InkWell(
              onTap: id == null
                  ? null
                  : () {
                      setState(() {
                        if (_selectedPurposeIds.contains(id)) {
                          _selectedPurposeIds.remove(id);
                        } else {
                          _selectedPurposeIds.add(id);
                        }
                      });
                    },
              borderRadius: BorderRadius.circular(20),
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(
                    color: isSelected
                        ? Colors.transparent
                        : colorScheme.secondaryFixedDim.withAlpha(
                            (.2 * 255).round(),
                          ),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlpha((0.08 * 255).round()),
                      blurRadius: 12,
                      spreadRadius: 1,
                      offset: const Offset(0, 6),
                    ),
                  ],
                  color: isSelected ? colorScheme.primary : colorScheme.surface,
                  borderRadius: BorderRadius.circular(20),
                ),
                padding: const EdgeInsets.symmetric(
                  vertical: 6,
                  horizontal: 12,
                ),
                child: Text(
                  label,
                  style: textTheme.bodyMedium!.copyWith(
                    color: isSelected
                        ? colorScheme.onPrimary
                        : colorScheme.onSecondaryContainer,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildTypeToggle(ColorScheme colorScheme, TextTheme textTheme) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      height: 45,
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(25),
        border: Border.all(
          color: colorScheme.outlineVariant.withAlpha((0.5 * 255).round()),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildToggleTab(
              title: "Partner Based",
              isSelected: _visitTargetType == VisitTargetType.partner,
              colorScheme: colorScheme,
              textTheme: textTheme,
              onTap: _switchToPartner,
            ),
          ),
          Expanded(
            child: _buildToggleTab(
              title: "Area Based",
              isSelected: _visitTargetType == VisitTargetType.area,
              colorScheme: colorScheme,
              textTheme: textTheme,
              onTap: _switchToArea,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildToggleTab({
    required String title,
    required bool isSelected,
    required ColorScheme colorScheme,
    required TextTheme textTheme,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: isSelected ? colorScheme.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(25),
        ),
        alignment: Alignment.center,
        child: Text(
          title,
          style: textTheme.bodyMedium!.copyWith(
            color: isSelected
                ? colorScheme.onPrimary
                : colorScheme.onSecondaryContainer,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildPartnerBasedView(
    ColorScheme colorScheme,
    TextTheme textTheme,
    AppLocalizations appText,
    List<DropdownMenuItem<String>> dropDownItems,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      key: const ValueKey('partner_view'), // Key is important for animation!
      children: [
        Text(
          appText.partnerType,
          style: textTheme.bodyMedium!.copyWith(
            color: colorScheme.onSecondaryContainer,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 10),
        DropdownButtonFormField2<String>(
          isExpanded: true,
          items: dropDownItems,
          onChanged: (value) {
            setState(() {
              _selectedRole = value;
              _selectedPartner = null;
              _searchController.clear();
            });
          },
          hint: Text(
            "Select Type",
            style: textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSecondaryContainer,
            ),
          ),
          style: textTheme.bodyMedium?.copyWith(
            color: colorScheme.onSurface,
            fontWeight: FontWeight.w500,
          ),
          decoration: InputDecoration(
            isDense: true,
            filled: true,
            fillColor: colorScheme.surface,
            contentPadding: EdgeInsets.zero,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(
                color: colorScheme.primary.withAlpha((0.5 * 255).round()),
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: colorScheme.outlineVariant),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(
                color: colorScheme.primary.withAlpha((.2 * 255).round()),
                width: 1.5,
              ),
            ),
          ),
          buttonStyleData: ButtonStyleData(
            height: 50,
            padding: const EdgeInsets.symmetric(horizontal: 5),
          ),
          iconStyleData: IconStyleData(
            icon: Icon(
              Icons.keyboard_arrow_down_rounded,
              color: colorScheme.primary,
            ),
          ),
          dropdownStyleData: DropdownStyleData(
            decoration: BoxDecoration(
              color: colorScheme.surface,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha((0.08 * 255).round()),
                  blurRadius: 15,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            offset: const Offset(0, -8),
            scrollbarTheme: ScrollbarThemeData(
              radius: const Radius.circular(40),
              thickness: WidgetStateProperty.all(6),
              thumbVisibility: WidgetStateProperty.all(true),
            ),
          ),
          menuItemStyleData: const MenuItemStyleData(
            height: 50,
            padding: EdgeInsets.symmetric(horizontal: 16),
          ),
        ),

        const SizedBox(height: 12),
        Text(
          appText.searchPartner,
          style: textTheme.bodyMedium!.copyWith(
            color: colorScheme.onSecondaryContainer,
            fontWeight: FontWeight.w600,
          ),
        ),

        const SizedBox(height: 5),

        TypeAheadField<PartnerDetailedInfo>(
          debounceDuration: const Duration(milliseconds: 1000),

          suggestionsCallback: (pattern) async {
            final query = pattern.trim();
            if (_selectedRole == null) {
              _showSelectTypeSnack();
              return <PartnerDetailedInfo>[];
            }

            if (query.isEmpty) {
              setState(() => _selectedPartner = null);
              return <PartnerDetailedInfo>[];
            }

            try {
              final authInfo = ref.read(authProvider);
              final repo = ref.read(distributorRepositoryProvider);

              final response = await repo.fetchDistributors(
                token: authInfo.token,
                name: query,
                appRole: _selectedRole,
              );

              return response.items;
            } catch (e) {
              return <PartnerDetailedInfo>[];
            }
          },

          itemBuilder: (context, partner) {
            return ListTile(
              leading: CircleAvatar(
                child: Text(
                  (partner.shopName?.isNotEmpty == true)
                      ? partner.shopName![0].toUpperCase()
                      : '?',
                ),
              ),
              title: Text(
                "${partner.name ?? 'N/A'}(${partner.shopName ?? 'N/A'})",
                style: textTheme.bodyMedium!.copyWith(
                  color: colorScheme.onSecondaryContainer,
                  overflow: TextOverflow.ellipsis,
                ),
                maxLines: 1,
              ),
              subtitle: partner.mobile != null
                  ? Text(
                      !partner.mobile!.startsWith('+880')
                          ? "+880-${partner.mobile!}"
                          : partner.mobile!,
                      style: textTheme.bodySmall!.copyWith(
                        color: colorScheme.onSecondaryContainer,
                      ),
                    )
                  : null,
            );
          },

          onSelected: (partner) {
            setState(() {
              _selectedPartner = partner;
              _searchController.text = partner.shopName ?? '';
            });
          },

          builder: (context, textController, focusNode) {
            if (textController.text != _searchController.text) {
              textController.value = _searchController.value;
            }

            return TextField(
              controller: _searchController,
              focusNode: focusNode,
              decoration: InputDecoration(
                hintText: 'Search Partner by Name',
                prefixIcon: Padding(
                  padding: const EdgeInsets.only(left: 12.0, right: 8.0),
                  child: Icon(Icons.search, color: colorScheme.primary),
                ),
                suffixIcon: _searchController.text.isEmpty
                    ? null
                    : GestureDetector(
                        onTap: () {
                          setState(() {
                            _searchController.clear();
                            _selectedPartner = null;
                          });
                          focusNode.unfocus();
                        },
                        child: Padding(
                          padding: const EdgeInsets.only(right: 12.0),
                          child: Icon(
                            Icons.clear,
                            color: colorScheme.onSurface,
                          ),
                        ),
                      ),
                filled: true,
                fillColor: Theme.of(context).colorScheme.surface,
                contentPadding: const EdgeInsets.symmetric(
                  vertical: 14,
                  horizontal: 12,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: colorScheme.outlineVariant),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(
                    color: colorScheme.primary,
                    width: 1.2,
                  ),
                ),
              ),
              style: textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSecondaryContainer,
              ),
              onChanged: (s) {
                setState(() {});
              },
            );
          },

          // when nothing found
          emptyBuilder: (context) {
            if (_selectedRole == null) {
              return Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  appText.selectPartnerTypeFirst,
                  style: textTheme.bodySmall!.copyWith(
                    color: colorScheme.onSecondaryContainer,
                  ),
                ),
              );
            }
            return Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                appText.noPartnersFound,
                style: textTheme.bodySmall!.copyWith(
                  color: colorScheme.onSecondaryContainer,
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildAreaBasedView(
    ColorScheme colorScheme,
    TextTheme textTheme,
    AppLocalizations appText,
    AsyncValue<List<District>> districtAsync,
    AsyncValue<List<Area>>? areaAsync,
    String? selectedDistrict,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      key: const ValueKey('area_view'), // Key is important for animation!
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              width: 100,
              child: Text(
                appText.district,
                style: TextStyle(
                  color: colorScheme.onSecondaryContainer,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            districtAsync.when(
              loading: () => const Expanded(
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (err, st) => Expanded(
                child: Row(
                  children: [
                    Text(
                      appText.failedToLoadData,
                      style: TextStyle(color: colorScheme.error),
                    ),
                    SizedBox(width: 5),
                    Reload(onTap: () => ref.refresh(districtProvider)),
                  ],
                ),
              ),
              data: (districts) {
                final districtItems = districts
                    .map(
                      (district) => DropdownItem(
                        label: district.name,
                        mark: district.id.toString(),
                      ),
                    )
                    .toList();
                return Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SearchableDropdownField(
                        items: districtItems,
                        controller: districtController,
                        hint: appText.selectDistrict,
                        textStyle: textTheme.bodySmall!.copyWith(
                          color: colorScheme.tertiaryFixed,
                          fontWeight: FontWeight.w600,
                        ),
                        colorScheme: colorScheme,
                        height: 50,
                        onChanged: (value) {
                          final prev = ref.read(selectedDistrictProvider);
                          if (prev == value?.mark) return;
                          ref.read(selectedDistrictProvider.notifier).state =
                              value?.mark;
                          areaController.clear();
                          ref.read(selectedAreaProvider.notifier).state = null;
                        },
                        bgColor: colorScheme.surface,
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),

        SizedBox(height: 10),

        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              width: 100,
              child: Text(
                appText.areaZone,
                style: TextStyle(
                  color: colorScheme.onSecondaryContainer,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (selectedDistrict == null || selectedDistrict.isEmpty)
              Expanded(
                child: SearchableDropdownField(
                  items: [],
                  controller: areaController,
                  hint: appText.selectZone,
                  colorScheme: colorScheme,
                  height: 50,
                  enabled: false,
                  onTapDisabled: () => CustomSnackBar.showError(
                    context,
                    "Please select a District first",
                  ),
                ),
              )
            else
              Expanded(
                child: areaAsync!.when(
                  loading: () => const Expanded(
                    child: Center(child: CircularProgressIndicator()),
                  ),
                  error: (err, st) => Row(
                    children: [
                      Text(
                        appText.failedToLoadAreas,
                        style: TextStyle(color: colorScheme.error),
                      ),
                      SizedBox(width: 8),
                      Reload(
                        onTap: () =>
                            ref.refresh(areaProvider(selectedDistrict)),
                      ),
                    ],
                  ),
                  data: (areas) {
                    final areaItems = areas
                        .map(
                          (area) => DropdownItem(
                            label: '${area.upazila} - ${area.postCode}',
                            mark: area.id.toString(),
                          ),
                        )
                        .toList();
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SearchableDropdownField(
                          items: areaItems,
                          controller: areaController,
                          hint: appText.selectZone,
                          textStyle: textTheme.bodySmall!.copyWith(
                            color: colorScheme.tertiaryFixed,
                            fontWeight: FontWeight.w600,
                          ),
                          colorScheme: colorScheme,
                          height: 50,
                          bgColor: colorScheme.surface,
                          onChanged: (value) {
                            ref.read(selectedAreaProvider.notifier).state =
                                value?.mark;
                          },
                        ),
                      ],
                    );
                  },
                ),
              ),
          ],
        ),
      ],
    );
  }
}
