import 'dart:io';

import 'package:dms_app/l10n/app_localizations.dart';
import 'package:dms_app/models/visit_info.dart';
import 'package:dms_app/providers/auth_provider.dart';
import 'package:dms_app/providers/visit_provider.dart';
import 'package:dms_app/repositories/visit_repo.dart';
import 'package:dms_app/services/location_service.dart';
import 'package:dms_app/utils/api_response_handler.dart';
import 'package:dms_app/utils/image_converter.dart';
import 'package:dms_app/utils/pick_image.dart';
import 'package:dms_app/widgets/app_button.dart';
import 'package:dms_app/widgets/app_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

class AreaCheckInPage extends ConsumerStatefulWidget {
  final Visit visit;

  const AreaCheckInPage({super.key, required this.visit});

  @override
  ConsumerState<AreaCheckInPage> createState() => _CheckInPageState();
}

class _CheckInPageState extends ConsumerState<AreaCheckInPage> {
  final TextEditingController _notesController = TextEditingController();
  final TextEditingController _shopNameController = TextEditingController();
  final locationService = LocationService();
  File? _capturedImage;
  XFile? _pickedImage;
  bool _isLoading = false;

  @override
  void dispose() {
    _notesController.dispose();
    _shopNameController.dispose();
    super.dispose();
  }

  Future<void> _handleCaptureImage() async {
    final file = await imagePickUtils(action: ImagePickAction.camera);
    if (file != null) {
      setState(() {
        _capturedImage = File(file.path);
        _pickedImage = file;
      });
    }
  }

  Future<void> _handleCheckInSubmit() async {
    if (_pickedImage == null) {
      CustomSnackBar.showWarning(
        context,
        "Please capture a photo to check in.",
      );
      return;
    }

    final position = await locationService.getCurrentPosition();
    if (position == null) {
      CustomSnackBar.showError(
        context,
        "Unable to get location. Please ensure location services are enabled and permissions are granted.",
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      ApiResult<Map<String, dynamic>> result = await VisitRepo().checkIn(
        id: widget.visit.id!,
        token: ref.read(authProvider).token,
        imageData: await imageToBase64(_pickedImage!),
        imageName: _pickedImage!.name,
        latitude: position.latitude,
        longitude: position.longitude,
        notes: _notesController.text.isNotEmpty ? _notesController.text : null,
        shopName: _shopNameController.text.trim(),
      );
      if (result.isSuccess) {
        CustomSnackBar.showSuccess(context, "Check-in successful!");
        Navigator.of(context).pop();
        ref.read(areaVisitProvider.notifier).state++;
        ref.invalidate(dashboardVisitListProvider);
        ref.invalidate(visitHomeListProvider);
        ref.invalidate(visitSummaryProvider);
      } else {
        CustomSnackBar.showError(
          context,
          result.errorMessage ?? "Check-in failed. Please try again.",
        );
      }
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeData = Theme.of(context);
    final colorScheme = themeData.colorScheme;
    final textTheme = themeData.textTheme;
    final appText = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: themeData.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          appText.checkIn,
          style: textTheme.headlineMedium!.copyWith(
            color: colorScheme.primary,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new,
            size: 20,
            color: colorScheme.primary,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 5,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        appText.shopName,
                        style: textTheme.titleMedium!.copyWith(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _buildShopNameInput(colorScheme, textTheme, appText),
                      const SizedBox(height: 15),
                      Text(
                        appText.photoProof,
                        style: textTheme.titleMedium!.copyWith(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _buildImageCaptureArea(appText, colorScheme, textTheme),

                      const SizedBox(height: 15),

                      Text(
                        appText.visitNotes,
                        style: textTheme.titleMedium!.copyWith(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _buildNotesInput(colorScheme, textTheme, appText),
                    ],
                  ),
                ),
              ),
              AppButton(
                label: appText.submitCheckIn,
                icon: Icons.check_circle_outline,
                onPressed: _handleCheckInSubmit,
                loading: _isLoading,
                loaderColor: colorScheme.onPrimary,
                bgColor: colorScheme.primary,
                textColor: colorScheme.onPrimary,
                borderRadius: BorderRadius.circular(25),
                height: 55,
              ),

              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildShopNameInput(
    ColorScheme colorScheme,
    TextTheme textTheme,
    AppLocalizations appText,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha((0.02 * 255).round()),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: _shopNameController,
        style: textTheme.bodyMedium!.copyWith(
          color: colorScheme.primary,
          fontWeight: FontWeight.w600,
        ),
        decoration: InputDecoration(
          prefixIcon: Icon(
            Icons.storefront_rounded,
            color: colorScheme.primary,
          ),
          hintText: "Enter Shop Name",
          hintStyle: textTheme.bodyMedium!.copyWith(
            color: colorScheme.secondaryFixedDim.withAlpha((0.6 * 255).round()),
          ),
          filled: true,
          fillColor: colorScheme.surface,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 18,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20),
            borderSide: BorderSide(
              color: colorScheme.primary.withAlpha((0.5 * 255).round()),
              width: 1,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildImageCaptureArea(
    AppLocalizations appText,
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    return GestureDetector(
      onTap: _handleCaptureImage,
      child: Container(
        height: 200,
        width: double.infinity,
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: _capturedImage != null
                ? colorScheme.primary
                : colorScheme.outlineVariant,
            width: _capturedImage != null ? 2 : 1.5,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: _capturedImage != null
            ? Stack(
                fit: StackFit.expand,
                children: [
                  Image.file(_capturedImage!, fit: BoxFit.cover),
                  Container(
                    color: Colors.black.withAlpha((0.3 * 255).round()),
                    alignment: Alignment.center,
                    child: Icon(
                      Icons.camera_alt,
                      color: Colors.white.withAlpha((0.8 * 255).round()),
                      size: 40,
                    ),
                  ),
                ],
              )
            : Container(
                padding: const EdgeInsets.all(10),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: colorScheme.primary.withAlpha(
                          (0.1 * 255).round(),
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.camera_alt_outlined,
                        size: 32,
                        color: colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      appText.tapToCapturePhoto,
                      style: textTheme.bodyMedium!.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      appText.shopVisible,
                      style: textTheme.bodySmall!.copyWith(
                        color: colorScheme.secondaryFixedDim,
                      ),
                      maxLines: 2,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildNotesInput(
    ColorScheme colorScheme,
    TextTheme textTheme,
    AppLocalizations appText,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha((0.02 * 255).round()),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: _notesController,
        minLines: 4,
        maxLines: 6,
        style: textTheme.bodyMedium!.copyWith(color: colorScheme.primary),
        decoration: InputDecoration(
          hintText: appText.addAnyObservations,
          hintStyle: textTheme.bodyMedium!.copyWith(
            color: colorScheme.secondaryFixedDim.withAlpha((0.6 * 255).round()),
          ),
          filled: true,
          fillColor: colorScheme.surface,
          contentPadding: const EdgeInsets.all(16),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20),
            borderSide: BorderSide(
              color: colorScheme.primary.withAlpha((0.5 * 255).round()),
              width: 1,
            ),
          ),
        ),
      ),
    );
  }
}
