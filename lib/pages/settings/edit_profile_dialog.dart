import 'dart:io';

import 'package:dms_app/l10n/app_localizations.dart';
import 'package:dms_app/repositories/settings_repo.dart';
import 'package:dms_app/utils/image_converter.dart';
import 'package:dms_app/utils/pick_image.dart';
import 'package:dms_app/widgets/app_avatar.dart';
import 'package:dms_app/widgets/app_button.dart';
import 'package:dms_app/widgets/app_snackbar.dart';
import 'package:dms_app/widgets/image_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class EditProfileDialog extends StatefulWidget {
  final String currentName;
  final String imageUrl;
  final String token;
  final ColorScheme colorScheme;
  final TextTheme textTheme;

  const EditProfileDialog({
    super.key,
    required this.currentName,
    required this.imageUrl,
    required this.token,
    required this.colorScheme,
    required this.textTheme,
  });

  @override
  State<EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<EditProfileDialog> {
  late TextEditingController _nameController;
  XFile? _localImage;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.currentName);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    AppLocalizations appText = AppLocalizations.of(context)!;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      backgroundColor: widget.colorScheme.surface,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              appText.editProfile,
              style: widget.textTheme.headlineMedium!.copyWith(
                color: widget.colorScheme.onSecondaryContainer,
                fontSize: 20,
              ),
            ),
            const SizedBox(height: 20),

            // AVATAR SECTION
            Stack(
              children: [
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: widget.colorScheme.primary.withAlpha(
                        (0.2 * 255).round(),
                      ),
                    ),
                  ),
                  child: ClipOval(
                    child: _localImage != null
                        ? Image.file(File(_localImage!.path), fit: BoxFit.cover)
                        : AuthenticatedUserAvatar(
                            avatarUrl: widget.imageUrl,
                            token: widget.token,
                            size: 100,
                          ),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: GestureDetector(
                    onTap: _openImagePicker,
                    child: CircleAvatar(
                      radius: 18,
                      backgroundColor: widget.colorScheme.primary,
                      child: const Icon(
                        Icons.camera_alt,
                        size: 16,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),
            TextField(
              controller: _nameController,
              style: widget.textTheme.bodyMedium!.copyWith(
                color: widget.colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
              decoration: InputDecoration(
                labelText: "Name",
                labelStyle: widget.textTheme.bodySmall!.copyWith(
                  color: widget.colorScheme.secondaryFixedDim,
                ),
                filled: true,
                fillColor: widget.colorScheme.surfaceContainer,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 25),

            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(
                      appText.cancel,
                      style: TextStyle(
                        color: widget.colorScheme.secondaryFixedDim,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: AppButton(
                    label: appText.saveChanges,
                    height: 45,
                    borderRadius: BorderRadius.circular(10),
                    loading: _isLoading,
                    onPressed: () async {
                      setState(() => _isLoading = true);
                      String? imageBase64;
                      if (_localImage != null) {
                        try {
                          imageBase64 = await imageToBase64(_localImage!);
                        } catch (e) {
                          CustomSnackBar.showError(
                            context,
                            "Failed to process the selected image.",
                          );
                          setState(() => _isLoading = false);
                          return;
                        }
                      }

                      final result = await SettingsRepo().updateProfile(
                        token: widget.token,
                        name: _nameController.text,
                        imageFile: imageBase64,
                      );

                      Navigator.pop(context, result.isSuccess);
                      if (result.isSuccess) {
                        CustomSnackBar.showSuccess(
                          context,
                          "Profile updated successfully.",
                        );
                      } else {
                        CustomSnackBar.showError(
                          context,
                          result.errorMessage ?? "Failed to update profile.",
                        );
                      }
                      setState(() => _isLoading = false);
                    },
                    bgColor: widget.colorScheme.primary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _openImagePicker() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        return AppImagePicker(
          onActionSelected: (action) async {
            final file = await imagePickUtils(action: action);
            if (!mounted) return;

            if (file == null) return;

            setState(() => _localImage = file);
          },
        );
      },
    );
  }
}
