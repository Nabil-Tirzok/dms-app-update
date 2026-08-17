import 'dart:io';
import 'package:dms_app/utils/pick_image.dart';
import 'package:dms_app/widgets/image_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:dotted_border/dotted_border.dart';

class DottedCameraButton extends StatefulWidget {
  final Function(XFile?) onImagePicked;

  const DottedCameraButton({super.key, required this.onImagePicked});

  @override
  State<DottedCameraButton> createState() => _DottedCameraButtonState();
}

class _DottedCameraButtonState extends State<DottedCameraButton> {
  XFile? _image;

  void _openPicker(BuildContext context) {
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

            if (file == null) {
              widget.onImagePicked(null);
              return;
            }

            setState(() => _image = file);
            widget.onImagePicked(file);
          },
        );
      },
    );
  }

  void _remove() {
    setState(() => _image = null);
    widget.onImagePicked(null);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: () => _openPicker(context),
      child: Stack(
        children: [
          DottedBorder(
            options: RoundedRectDottedBorderOptions(
              dashPattern: const [6, 3],
              strokeWidth: 1.5,
              color: colorScheme.secondary,
              radius: const Radius.circular(25),
            ),
            child: Container(
              height: 40,
              width: 60,
              decoration: BoxDecoration(
                color: colorScheme.tertiaryFixedDim,
                borderRadius: BorderRadius.circular(25),
              ),
              child: _image == null
                  ? Icon(
                      Icons.camera_alt_outlined,
                      color: colorScheme.tertiaryFixed,
                    )
                  : ClipRRect(
                      borderRadius: BorderRadius.circular(25),
                      child: Image.file(File(_image!.path), fit: BoxFit.cover),
                    ),
            ),
          ),

          if (_image != null)
            Positioned(
              top: -4,
              right: -4,
              child: InkWell(
                onTap: _remove,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: colorScheme.error,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.close,
                    size: 14,
                    color: colorScheme.onError,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
