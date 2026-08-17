import 'dart:io';
import 'package:dms_app/utils/constants.dart';
import 'package:dms_app/utils/pick_image.dart';
import 'package:dms_app/widgets/app_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:dotted_border/dotted_border.dart';

class MultiImagePicker extends StatefulWidget {
  final Function(List<XFile>) onImagesChanged;
  final int maxImages;
  final double height;
  final double width;
  final IconData addIcon;
  final Color? backgroundColor;
  final Color? borderColor;
  final Color? imageBorderColor;
  final Color? iconColor;
  final double borderRadius;
  final List<double>? dashPattern;
  final double strokeWidth;

  const MultiImagePicker({
    super.key,
    required this.onImagesChanged,
    this.maxImages = 10,
    this.height = 120,
    this.width = 120,
    this.addIcon = Icons.add_a_photo,
    this.backgroundColor,
    this.borderColor,
    this.imageBorderColor,
    this.iconColor,
    this.borderRadius = 12,
    this.dashPattern = const [8, 4],
    this.strokeWidth = 2,
  });

  @override
  State<MultiImagePicker> createState() => _MultiImagePickerState();
}

class _MultiImagePickerState extends State<MultiImagePicker> {
  final List<XFile> _selectedImages = [];

  void _pickImage(BuildContext context) {
    if (_selectedImages.length >= widget.maxImages) {
      CustomSnackBar.showWarning(
        context,
        'Maximum ${widget.maxImages} images allowed',
        duration: const Duration(seconds: 2),
      );
      return;
    }

    TextTheme appText = Theme.of(context).textTheme;
    ColorScheme colorScheme = Theme.of(context).colorScheme;

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Wrap(
              children: [
                ListTile(
                  leading: Icon(Icons.camera_alt, color: colorScheme.primary),
                  title: Text(
                    "Take Photo",
                    style: appText.bodyLarge!.copyWith(
                      color: colorScheme.primary,
                    ),
                  ),
                  onTap: () async {
                    Navigator.pop(context);
                    final file = await imagePickUtils(
                      action: ImagePickAction.camera,
                    );
                    if (file != null) {
                      setState(() => _selectedImages.add(file));
                      widget.onImagesChanged(_selectedImages);
                    }
                  },
                ),
                ListTile(
                  leading: Icon(
                    Icons.photo_library,
                    color: colorScheme.primary,
                  ),
                  title: Text(
                    "Choose from Gallery",
                    style: appText.bodyLarge!.copyWith(
                      color: colorScheme.primary,
                    ),
                  ),
                  onTap: () async {
                    Navigator.pop(context);
                    final file = await imagePickUtils(
                      action: ImagePickAction.gallery,
                    );
                    if (file != null) {
                      setState(() => _selectedImages.add(file));
                      widget.onImagesChanged(_selectedImages);
                    }
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _removeImage(int index) {
    setState(() => _selectedImages.removeAt(index));
    widget.onImagesChanged(_selectedImages);
    CustomSnackBar.showSuccess(
      context,
      'Image has been removed',
      duration: const Duration(seconds: 2),
    );
  }

  @override
  Widget build(BuildContext context) {
    ColorScheme colorScheme = Theme.of(context).colorScheme;

    return SizedBox(
      height: widget.height + 12,
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: GestureDetector(
              onTap: () => _pickImage(context),
              child: DottedBorder(
                options: RoundedRectDottedBorderOptions(
                  dashPattern: widget.dashPattern!,
                  strokeWidth: widget.strokeWidth,
                  color:
                      widget.borderColor ??
                      colorScheme.primary.withAlpha((0.5 * 255).round()),
                  radius: Radius.circular(widget.borderRadius),
                  padding: EdgeInsets.zero,
                ),
                child: Container(
                  height: widget.height,
                  width: widget.width,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(widget.borderRadius),
                    color:
                        widget.backgroundColor ??
                        colorScheme.primaryContainer.withAlpha(
                          (0.3 * 255).round(),
                        ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        widget.addIcon,
                        color: widget.iconColor ?? colorScheme.primary,
                        size: 32,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Add Photo',
                        style: Theme.of(context).textTheme.bodySmall!.copyWith(
                          color: widget.iconColor ?? colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Scrollable images to the right
          if (_selectedImages.isNotEmpty) const SizedBox(width: 12),

          if (_selectedImages.isNotEmpty)
            Expanded(
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.only(top: 6, bottom: 6, right: 10),
                itemCount: _selectedImages.length,
                separatorBuilder: (context, index) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  XFile image = _selectedImages[index];

                  return Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        height: widget.height + widget.strokeWidth,
                        width: widget.width + widget.strokeWidth,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(
                            widget.borderRadius,
                          ),
                          border: Border.all(
                            color:
                                widget.imageBorderColor ?? colorScheme.outline,
                            width: 1,
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(
                            widget.borderRadius,
                          ),
                          child: Image.file(
                            File(image.path),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      // Remove button
                      Positioned(
                        top: -6,
                        right: -6,
                        child: GestureDetector(
                          onTap: () => _removeImage(index),
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: colorScheme.error,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withAlpha(
                                    (0.2 * 255).round(),
                                  ),
                                  blurRadius: 4,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Icon(
                              Icons.close,
                              size: 16,
                              color: colorScheme.onError,
                            ),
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
    );
  }
}
