import 'package:dms_app/utils/constants.dart';
import 'package:image_picker/image_picker.dart';

enum ImagePickAction { camera, gallery }

Future<XFile?> imagePickUtils({
  required ImagePickAction action,
  imageQuality = Constants.imageQuality,
  imageMaxHeight = Constants.imageMaxHeight,
  imageMaxWidth = Constants.imageMaxWidth,
  preferredCameraDevice = CameraDevice.rear,
}) async {
  return ImagePicker().pickImage(
    source: action == ImagePickAction.camera
        ? ImageSource.camera
        : ImageSource.gallery,
    imageQuality: imageQuality,
    maxHeight: imageMaxHeight,
    maxWidth: imageMaxWidth,
    preferredCameraDevice: preferredCameraDevice,
  );
}
