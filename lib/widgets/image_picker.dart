import 'package:dms_app/utils/pick_image.dart';
import 'package:flutter/material.dart';

class AppImagePicker extends StatelessWidget {
  final ValueChanged<ImagePickAction> onActionSelected;

  const AppImagePicker({super.key, required this.onActionSelected});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return SafeArea(
      child: Wrap(
        children: [
          ListTile(
            leading: Icon(Icons.camera_alt, color: colorScheme.primary),
            title: Text(
              "Take Photo",
              style: textTheme.bodyLarge!.copyWith(color: colorScheme.primary),
            ),
            onTap: () {
              Navigator.pop(context);
              onActionSelected(ImagePickAction.camera);
            },
          ),
          ListTile(
            leading: Icon(Icons.photo_library, color: colorScheme.primary),
            title: Text(
              "Choose from Gallery",
              style: textTheme.bodyLarge!.copyWith(color: colorScheme.primary),
            ),
            onTap: () {
              Navigator.pop(context);
              onActionSelected(ImagePickAction.gallery);
            },
          ),
        ],
      ),
    );
  }
}
