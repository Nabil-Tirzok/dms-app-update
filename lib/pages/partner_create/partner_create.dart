import 'package:dms_app/l10n/app_localizations.dart';
import 'package:dms_app/models/area.dart';
import 'package:dms_app/pages/applayout/main_applayout.dart';
import 'package:dms_app/pages/partner_create/approle_selector.dart';
import 'package:dms_app/pages/partner_create/potential_items.dart';
import 'package:dms_app/providers/address_provider.dart';
import 'package:dms_app/providers/auth_provider.dart';
import 'package:dms_app/repositories/partner_repo.dart';
import 'package:dms_app/utils/animated_route.dart';
import 'package:dms_app/utils/image_converter.dart';
import 'package:dms_app/services/location_service.dart';
import 'package:dms_app/widgets/app_button.dart';
import 'package:dms_app/widgets/app_snackbar.dart';
import 'package:dms_app/widgets/app_text_field.dart';
import 'package:dms_app/widgets/current_location_map.dart';
import 'package:dms_app/widgets/dotted_image_button.dart';
import 'package:dms_app/widgets/dropdown_widget.dart';
import 'package:dms_app/widgets/reload.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

class AddPartner extends ConsumerStatefulWidget {
  const AddPartner({super.key});

  @override
  ConsumerState<AddPartner> createState() => _AddPartnerState();
}

class _AddPartnerState extends ConsumerState<AddPartner> {
  final locationService = LocationService();
  Position? _currentPosition;
  final Map<String, TextEditingController> controllers = {
    "appRole": TextEditingController(),
    "shopName": TextEditingController(),
    "ownerName": TextEditingController(),
    "email": TextEditingController(),
    "phone": TextEditingController(),
    "addtionalPhone": TextEditingController(),
    "shopAddress": TextEditingController(),
    "district": TextEditingController(),
    "area": TextEditingController(),
    "potential": TextEditingController(),
    "profileImage": TextEditingController(),
    "nidNumber": TextEditingController(),
    "nidImage": TextEditingController(),
    "bcImage": TextEditingController(),
    "tinImage": TextEditingController(),
    "tradeImage": TextEditingController(),
    "otherImage": TextEditingController(),
    "profileImageFilename": TextEditingController(),
    "nidImageFilename": TextEditingController(),
    "bcImageFilename": TextEditingController(),
    "tinImageFilename": TextEditingController(),
    "tradeImageFilename": TextEditingController(),
    "otherImageFilename": TextEditingController(),
  };
  final PartnerRepo partnerRepo = PartnerRepo();
  bool _isLoading = false;

  /// field specific error messages shown under corresponding fields
  final Map<String, String?> fieldErrors = {};

  @override
  void initState() {
    super.initState();

    // Add listeners to clear field errors when user edits corresponding fields
    controllers.forEach((key, controller) {
      // capture key for closure
      final k = key;
      controller.addListener(() {
        if (fieldErrors[k] != null) {
          setState(() {
            fieldErrors[k] = null;
          });
        }
      });
    });
  }

  @override
  void dispose() {
    controllers.values.forEach((c) => c.dispose());
    super.dispose();
  }

  Map<String, dynamic> buildPartnerPayload() {
    return {
      "name": controllers["ownerName"]!.text.trim(),
      "email": controllers["email"]!.text.trim(),
      "mobile": '880${controllers["phone"]!.text.trim()}',
      "additional_contact": '880${controllers["addtionalPhone"]!.text.trim()}',
      "nid_number": controllers["nidNumber"]!.text.trim(),
      "district_id": int.tryParse(ref.read(selectedDistrictProvider) ?? ''),
      "postcode_id": int.tryParse(ref.read(selectedAreaProvider) ?? ''),
      "potential": controllers["potential"]!.text,
      "depot_type": controllers["appRole"]!.text,
      "address": controllers["shopAddress"]!.text,
      "shop_name": controllers["shopName"]!.text,
      // use 0.0 fallback (shouldn't happen because we validate location)
      "latitude": _currentPosition?.latitude ?? 0.0,
      "longitude": _currentPosition?.longitude ?? 0.0,
      "profile_image": controllers["profileImage"]!.text.isEmpty
          ? null
          : controllers["profileImage"]!.text,
      "nid_image": controllers["nidImage"]!.text.isEmpty
          ? null
          : controllers["nidImage"]!.text,
      "birth_certificate_image": controllers["bcImage"]!.text.isEmpty
          ? null
          : controllers["bcImage"]!.text,
      "tin_image": controllers["tinImage"]!.text.isEmpty
          ? null
          : controllers["tinImage"]!.text,
      "trade_license_image": controllers["tradeImage"]!.text.isEmpty
          ? null
          : controllers["tradeImage"]!.text,
      "other_image": controllers["otherImage"]!.text.isEmpty
          ? null
          : controllers["otherImage"]!.text,
      "profile_image_filename": controllers["profileImageFilename"]!.text,
      "nid_image_filename": controllers["nidImageFilename"]!.text,
      "birth_certificate_image_filename": controllers["bcImageFilename"]!.text,
      "tin_image_filename": controllers["tinImageFilename"]!.text,
      "trade_license_image_filename": controllers["tradeImageFilename"]!.text,
      "other_image_filename": controllers["otherImageFilename"]!.text,
    };
  }

  /// Returns true when all required fields are present; sets fieldErrors accordingly
  bool validateAll(AppLocalizations appText) {
    bool valid = true;
    fieldErrors.clear();

    // role
    if (controllers["appRole"]!.text.trim().isEmpty) {
      fieldErrors["appRole"] = appText.enterAppRole;
      valid = false;
    }

    // shop / partner name
    if (controllers["shopName"]!.text.trim().isEmpty) {
      fieldErrors["shopName"] = appText.enterShopName;
      valid = false;
    }

    // owner name
    if (controllers["ownerName"]!.text.trim().isEmpty) {
      fieldErrors["ownerName"] = appText.enterOwnerName;
      valid = false;
    }

    // email
    if (controllers["email"]!.text.trim().isEmpty) {
      fieldErrors["email"] = appText.enterEmail;
      valid = false;
    }

    // nid
    if (controllers["nidNumber"]!.text.trim().isEmpty) {
      fieldErrors["nidNumber"] = appText.enterNidNumber;
      valid = false;
    }

    // mobile
    final phone = controllers["phone"]!.text.trim();
    if (phone.isEmpty) {
      fieldErrors["phone"] = appText.enterPhoneEmpty;
      valid = false;
    } else {
      // basic length check (adjust as needed)
      if (phone.length != 10) {
        fieldErrors["phone"] = appText.enterPhoneInvalid;
        valid = false;
      }
    }

    // shop address
    if (controllers["shopAddress"]!.text.trim().isEmpty) {
      fieldErrors["shopAddress"] = appText.enterShopAddress;
      valid = false;
    }

    // district
    final selectedDistrict = ref.read(selectedDistrictProvider);
    if (selectedDistrict == null || selectedDistrict.isEmpty) {
      fieldErrors["district"] = appText.enterDistrict;
      valid = false;
    }

    // area/zone
    final selectedArea = ref.read(selectedAreaProvider);
    if (selectedArea == null || selectedArea.isEmpty) {
      fieldErrors["area"] = appText.enterArea;
      valid = false;
    }

    // current location
    if (_currentPosition == null) {
      fieldErrors["location"] = appText.enterLocation;
      valid = false;
    }

    // nid image
    if (controllers["nidImage"]!.text.trim().isEmpty) {
      fieldErrors["nidImage"] = appText.enterNidImage;
      valid = false;
    }

    setState(() {}); // update UI with fieldErrors
    return valid;
  }

  @override
  Widget build(BuildContext context) {
    final themeData = Theme.of(context);
    final colorScheme = themeData.colorScheme;
    final textTheme = themeData.textTheme;
    AppLocalizations appText = AppLocalizations.of(context)!;
    final Border defaultBorder = Border.all(color: Colors.transparent);
    final Border selectedBorder = Border.all(
      color: colorScheme.primary,
      width: 2,
    );

    final districtAsync = ref.watch(districtProvider);
    final String? selectedDistrict = ref.watch(selectedDistrictProvider);
    final authInfo = ref.read(authProvider);

    // Only watch areaProvider when we have a selected district
    final AsyncValue<List<Area>>? areaAsync =
        (selectedDistrict == null || selectedDistrict.isEmpty)
        ? null
        : ref.watch(areaProvider(selectedDistrict));

    // Keep text controller in sync with provider state (useful when navigating back etc.)
    if (selectedDistrict != null &&
        controllers["district"]!.text != selectedDistrict) {
      controllers["district"]!.text = selectedDistrict;
    }

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(
        title: Text(
          appText.addPartner,
          style: textTheme.headlineMedium!.copyWith(
            color: colorScheme.primary,
            fontSize: 18,
          ),
        ),
        backgroundColor: colorScheme.surface,
        leadingWidth: 56,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: colorScheme.primary),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.only(left: 15, right: 15, bottom: 20),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    appText.createNewDealerOrRetailer,
                    style: textTheme.bodyMedium!.copyWith(
                      color: colorScheme.tertiaryFixed.withAlpha(
                        (.5 * 255).round(),
                      ),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 15),
                  Center(
                    child: Column(
                      children: [
                        ApproleSelector(
                          controller: controllers["appRole"]!,
                          defaultBorder: defaultBorder,
                          selectedBorder: selectedBorder,
                        ),
                        if (fieldErrors["appRole"] != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 6.0),
                            child: Text(
                              fieldErrors["appRole"]!,
                              style: TextStyle(
                                color: colorScheme.error,
                                fontSize: 12,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  SizedBox(height: 15),
                  Text(
                    appText.basicInformation,
                    style: textTheme.bodyLarge!.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 10),
                  Row(
                    children: [
                      Text(
                        appText.shopName,
                        style: TextStyle(
                          color: colorScheme.onSecondaryContainer,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(width: 3),
                      Text("*", style: TextStyle(color: Colors.red)),
                    ],
                  ),
                  SizedBox(height: 7),
                  AppTextField(
                    hint: "Enter partner's full name",
                    hintColor: colorScheme.tertiaryFixed.withAlpha(
                      (.2 * 255).round(),
                    ),
                    height: 40,
                    controller: controllers["shopName"]!,
                    borderRadius: 18,
                    focusedBorderColor: colorScheme.tertiaryFixed,
                    textColor: colorScheme.tertiaryFixed,
                  ),
                  if (fieldErrors["shopName"] != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 6.0),
                      child: Text(
                        fieldErrors["shopName"]!,
                        style: TextStyle(
                          color: colorScheme.error,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  SizedBox(height: 7),
                  Row(
                    children: [
                      Text(
                        appText.ownerName,
                        style: TextStyle(
                          color: colorScheme.onSecondaryContainer,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(width: 3),
                      Text("*", style: TextStyle(color: Colors.red)),
                    ],
                  ),
                  SizedBox(height: 7),
                  AppTextField(
                    hint: "Enter owner's name",
                    hintColor: colorScheme.tertiaryFixed.withAlpha(
                      (.2 * 255).round(),
                    ),
                    height: 40,
                    controller: controllers["ownerName"]!,
                    borderRadius: 18,
                    focusedBorderColor: colorScheme.tertiaryFixed,
                    textColor: colorScheme.tertiaryFixed,
                  ),
                  if (fieldErrors["ownerName"] != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 6.0),
                      child: Text(
                        fieldErrors["ownerName"]!,
                        style: TextStyle(
                          color: colorScheme.error,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  SizedBox(height: 7),
                  Row(
                    children: [
                      Text(
                        appText.email,
                        style: TextStyle(
                          color: colorScheme.onSecondaryContainer,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(width: 3),
                      Text("*", style: TextStyle(color: Colors.red)),
                    ],
                  ),
                  SizedBox(height: 7),
                  AppTextField(
                    hint: "Enter owner's email",
                    hintColor: colorScheme.tertiaryFixed.withAlpha(
                      (.2 * 255).round(),
                    ),
                    height: 40,
                    controller: controllers["email"]!,
                    borderRadius: 18,
                    focusedBorderColor: colorScheme.tertiaryFixed,
                    textColor: colorScheme.tertiaryFixed,
                  ),
                  if (fieldErrors["email"] != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 6.0),
                      child: Text(
                        fieldErrors["email"]!,
                        style: TextStyle(
                          color: colorScheme.error,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  SizedBox(height: 7),
                  Row(
                    children: [
                      Text(
                        appText.nid,
                        style: TextStyle(
                          color: colorScheme.onSecondaryContainer,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(width: 3),
                      Text("*", style: TextStyle(color: Colors.red)),
                    ],
                  ),
                  SizedBox(height: 7),
                  AppTextField(
                    hint: "Enter NID",
                    hintColor: colorScheme.tertiaryFixed.withAlpha(
                      (.2 * 255).round(),
                    ),
                    height: 40,
                    controller: controllers["nidNumber"]!,
                    borderRadius: 18,
                    focusedBorderColor: colorScheme.tertiaryFixed,
                    textColor: colorScheme.tertiaryFixed,
                  ),

                  if (fieldErrors["nidNumber"] != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 6.0),
                      child: Text(
                        fieldErrors["nidNumber"]!,
                        style: TextStyle(
                          color: colorScheme.error,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  SizedBox(height: 7),
                  Row(
                    children: [
                      Text(
                        appText.mobileNumber,
                        style: TextStyle(
                          color: colorScheme.onSecondaryContainer,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(width: 3),
                      Text("*", style: TextStyle(color: Colors.red)),
                    ],
                  ),
                  SizedBox(height: 7),
                  AppTextField(
                    hint: "171 234 5678",
                    prefixIcon: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "+880",
                          style: TextStyle(
                            color: colorScheme.tertiaryFixed,
                            fontWeight: FontWeight.w500,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                    height: 40,
                    hintColor: colorScheme.tertiaryFixed.withAlpha(
                      (.2 * 255).round(),
                    ),
                    controller: controllers["phone"]!,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(10),
                    ],
                    borderRadius: 18,
                    focusedBorderColor: colorScheme.tertiaryFixed,
                    textColor: colorScheme.tertiaryFixed,
                  ),
                  if (fieldErrors["phone"] != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 6.0),
                      child: Text(
                        fieldErrors["phone"]!,
                        style: TextStyle(
                          color: colorScheme.error,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  SizedBox(height: 12),
                  Text(
                    appText.additionalContactNumber,
                    style: TextStyle(
                      color: colorScheme.onSecondaryContainer,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 7),
                  AppTextField(
                    hint: "171 234 5678",
                    prefixIcon: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "+880",
                          style: TextStyle(
                            color: colorScheme.tertiaryFixed,
                            fontWeight: FontWeight.w500,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                    height: 40,
                    hintColor: colorScheme.tertiaryFixed.withAlpha(
                      (.2 * 255).round(),
                    ),
                    controller: controllers["addtionalPhone"]!,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(10),
                    ],
                    borderRadius: 18,
                    focusedBorderColor: colorScheme.tertiaryFixed,
                    textColor: colorScheme.tertiaryFixed,
                  ),
                  SizedBox(height: 12),
                  Text(
                    appText.addressDetails,
                    style: textTheme.bodyLarge!.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 10),
                  Row(
                    children: [
                      Text(
                        appText.shopAddress,
                        style: TextStyle(
                          color: colorScheme.onSecondaryContainer,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(width: 3),
                      Text("*", style: TextStyle(color: Colors.red)),
                    ],
                  ),
                  SizedBox(height: 9),
                  TextFormField(
                    minLines: 2,
                    maxLines: 3,
                    keyboardType: TextInputType.multiline,
                    style: TextStyle(color: colorScheme.tertiaryFixed),
                    controller: controllers["shopAddress"]!,
                    decoration: InputDecoration(
                      hintText: "Enter full shop address",
                      hintStyle: TextStyle(
                        color: colorScheme.tertiaryFixed.withAlpha(
                          (.2 * 255).round(),
                        ),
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
                  if (fieldErrors["shopAddress"] != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 6.0),
                      child: Text(
                        fieldErrors["shopAddress"]!,
                        style: TextStyle(
                          color: colorScheme.error,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  SizedBox(height: 15),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 100,
                        child: Row(
                          children: [
                            Text(
                              appText.district,
                              style: TextStyle(
                                color: colorScheme.onSecondaryContainer,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            SizedBox(width: 3),
                            Text("*", style: TextStyle(color: Colors.red)),
                          ],
                        ),
                      ),
                      SizedBox(width: 10),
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
                              Reload(
                                onTap: () => ref.refresh(districtProvider),
                              ),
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
                                  controller: controllers["district"]!,
                                  hint: appText.selectDistrict,
                                  colorScheme: colorScheme,
                                  height: 50,
                                  onChanged: (value) {
                                    final prev = ref.read(
                                      selectedDistrictProvider,
                                    );
                                    if (prev == value?.mark) return;
                                    ref
                                        .read(selectedDistrictProvider.notifier)
                                        .state = value
                                        ?.mark;
                                    controllers["area"]!.clear();
                                    ref
                                            .read(selectedAreaProvider.notifier)
                                            .state =
                                        null;

                                    // clear district error if any
                                    if (fieldErrors["district"] != null) {
                                      setState(() {
                                        fieldErrors["district"] = null;
                                      });
                                    }
                                    // also clear area error
                                    if (fieldErrors["area"] != null) {
                                      setState(() {
                                        fieldErrors["area"] = null;
                                      });
                                    }
                                  },
                                ),
                                if (fieldErrors["district"] != null)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 6.0),
                                    child: Text(
                                      fieldErrors["district"]!,
                                      style: TextStyle(
                                        color: colorScheme.error,
                                        fontSize: 12,
                                      ),
                                    ),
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
                        child: Row(
                          children: [
                            Text(
                              appText.areaZone,
                              style: TextStyle(
                                color: colorScheme.onSecondaryContainer,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            SizedBox(width: 3),
                            Text("*", style: TextStyle(color: Colors.red)),
                          ],
                        ),
                      ),
                      SizedBox(width: 10),
                      if (selectedDistrict == null || selectedDistrict.isEmpty)
                        Expanded(
                          child: SearchableDropdownField(
                            items: [],
                            controller: controllers["area"]!,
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
                                  onTap: () => ref.refresh(
                                    areaProvider(selectedDistrict),
                                  ),
                                ),
                              ],
                            ),
                            data: (areas) {
                              final areaItems = areas
                                  .map(
                                    (area) => DropdownItem(
                                      label:
                                          '${area.upazila} - ${area.postCode}',
                                      mark: area.id.toString(),
                                    ),
                                  )
                                  .toList();
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SearchableDropdownField(
                                    items: areaItems,
                                    controller: controllers["area"]!,
                                    hint: appText.selectZone,
                                    colorScheme: colorScheme,
                                    height: 50,
                                    onChanged: (value) {
                                      ref
                                          .read(selectedAreaProvider.notifier)
                                          .state = value
                                          ?.mark;

                                      if (fieldErrors["area"] != null) {
                                        setState(() {
                                          fieldErrors["area"] = null;
                                        });
                                      }
                                    },
                                  ),
                                  if (fieldErrors["area"] != null)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 6.0),
                                      child: Text(
                                        fieldErrors["area"]!,
                                        style: TextStyle(
                                          color: colorScheme.error,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                ],
                              );
                            },
                          ),
                        ),
                    ],
                  ),

                  SizedBox(height: 15),

                  InkWell(
                    onTap: () async {
                      final position = await locationService
                          .getCurrentPosition();
                      if (position != null) {
                        setState(() {
                          _currentPosition = position;
                          fieldErrors["location"] = null;
                        });
                      }
                    },
                    child: _currentPosition == null
                        ? Container(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color: colorScheme.tertiaryFixedDim,
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.location_searching,
                                  color: colorScheme.primary,
                                ),
                                SizedBox(width: 15),
                                Text(
                                  appText.useCurrentLocation,
                                  style: textTheme.bodyMedium!.copyWith(
                                    color: colorScheme.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                SizedBox(width: 3),
                                Text("*", style: TextStyle(color: Colors.red)),
                              ],
                            ),
                          )
                        : CompactLocationDisplay(
                            locationService: locationService,
                            height: 280,
                            width: double.infinity,
                            onMapLoaded: (mapLoaded) {},
                          ),
                  ),
                  if (fieldErrors["location"] != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 6.0),
                      child: Text(
                        fieldErrors["location"]!,
                        style: TextStyle(
                          color: colorScheme.error,
                          fontSize: 12,
                        ),
                      ),
                    ),

                  SizedBox(height: 20),
                  Text(
                    appText.businessInfo,
                    style: textTheme.bodyLarge!.copyWith(
                      color: colorScheme.primaryContainer,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 10),
                  Text(
                    appText.potential,
                    style: TextStyle(
                      color: colorScheme.onSecondaryContainer,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 8),
                  PotentialSelector(
                    items: ["A", "B", "C"],
                    borderRadius: BorderRadius.circular(20),
                    backgroundColor: colorScheme.secondaryFixed,
                    selectedBgColor: colorScheme.surface,
                    controller: controllers["potential"]!,
                    boxShadow: [
                      BoxShadow(
                        color: colorScheme.primary.withAlpha(
                          (0.25 * 255).round(),
                        ),
                        blurRadius: 8,
                        spreadRadius: 1,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                  SizedBox(height: 20),
                  Text(
                    appText.shopPhotoOptional,
                    style: textTheme.bodyLarge!.copyWith(
                      color: colorScheme.primaryContainer,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        "${appText.profileImage}:",
                        style: TextStyle(
                          color: colorScheme.onSecondaryContainer,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Spacer(),
                      DottedCameraButton(
                        onImagePicked: (image) async {
                          if (image != null) {
                            controllers["profileImage"]!.text =
                                await imageToBase64(image);
                            controllers["profileImageFilename"]!.text =
                                image.name;
                          } else {
                            controllers["profileImage"]!.clear();
                          }
                        },
                      ),
                    ],
                  ),
                  SizedBox(height: 15),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Row(
                        children: [
                          Text(
                            "${appText.nidImage}:",
                            style: TextStyle(
                              color: colorScheme.onSecondaryContainer,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(width: 3),
                          Text("*", style: TextStyle(color: Colors.red)),
                        ],
                      ),
                      Spacer(),
                      DottedCameraButton(
                        onImagePicked: (image) async {
                          if (image != null) {
                            controllers["nidImage"]!.text = await imageToBase64(
                              image,
                            );
                            controllers["nidImageFilename"]!.text = image.name;
                          } else {
                            controllers["nidImage"]!.clear();
                          }
                        },
                      ),
                    ],
                  ),
                  if (fieldErrors["nidImage"] != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 6.0),
                      child: Text(
                        fieldErrors["nidImage"]!,
                        style: TextStyle(
                          color: colorScheme.error,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  SizedBox(height: 15),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        "${appText.birthCertificateImage}:",
                        style: TextStyle(
                          color: colorScheme.onSecondaryContainer,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Spacer(),
                      DottedCameraButton(
                        onImagePicked: (image) async {
                          if (image != null) {
                            controllers["bcImage"]!.text = await imageToBase64(
                              image,
                            );
                            controllers["bcImageFilename"]!.text = image.name;
                          } else {
                            controllers["bcImage"]!.clear();
                          }
                        },
                      ),
                    ],
                  ),
                  SizedBox(height: 15),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        "${appText.tradeLicense}:",
                        style: TextStyle(
                          color: colorScheme.onSecondaryContainer,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Spacer(),
                      DottedCameraButton(
                        onImagePicked: (image) async {
                          if (image != null) {
                            controllers["tradeImage"]!.text =
                                await imageToBase64(image);
                            controllers["tradeImageFilename"]!.text =
                                image.name;
                          } else {
                            controllers["tradeImage"]!.clear();
                          }
                        },
                      ),
                    ],
                  ),
                  SizedBox(height: 15),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        "${appText.tin}:",
                        style: TextStyle(
                          color: colorScheme.onSecondaryContainer,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Spacer(),
                      DottedCameraButton(
                        onImagePicked: (image) async {
                          if (image != null) {
                            controllers["tinImage"]!.text = await imageToBase64(
                              image,
                            );
                            controllers["tinImageFilename"]!.text = image.name;
                          } else {
                            controllers["tinImage"]!.clear();
                          }
                        },
                      ),
                    ],
                  ),
                  SizedBox(height: 15),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        "${appText.otherImage}:",
                        style: TextStyle(
                          color: colorScheme.onSecondaryContainer,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Spacer(),
                      DottedCameraButton(
                        onImagePicked: (image) async {
                          if (image != null) {
                            controllers["otherImage"]!.text =
                                await imageToBase64(image);
                            controllers["otherImageFilename"]!.text =
                                image.name;
                          } else {
                            controllers["otherImage"]!.clear();
                          }
                        },
                      ),
                    ],
                  ),
                  Divider(),
                  SizedBox(height: 15),
                  AppButton(
                    label: appText.savePartner,
                    bgColor: colorScheme.primary,
                    icon: Icons.check_circle_outline,
                    borderRadius: BorderRadius.circular(30),
                    pressedTextColor: colorScheme.primaryContainer,
                    loaderColor: colorScheme.primary,
                    disabledBgColor: colorScheme.onSurface,
                    loading: _isLoading,
                    onPressed: () async {
                      if (!validateAll(appText)) {
                        return;
                      }

                      try {
                        setState(() {
                          _isLoading = true;
                        });

                        final response = await partnerRepo.savePartner(
                          buildPartnerPayload(),
                          authInfo.token,
                        );

                        if (response.isSuccess) {
                          CustomSnackBar.showSuccess(
                            context,
                            'Partner ${controllers["ownerName"]!.text} has been created successfully.',
                            duration: const Duration(seconds: 2),
                          );
                        } else {
                          CustomSnackBar.showError(
                            context,
                            response.errorMessage ??
                                "Failed to save partner. Please try again.",
                          );
                        }

                        await Future.delayed(const Duration(milliseconds: 500));
                        Navigator.of(context).pushReplacement(
                          FadeRoute(page: MainApplayout(initialIndex: 0)),
                        );
                      } finally {
                        setState(() {
                          _isLoading = false;
                        });
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
