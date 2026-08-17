import 'dart:convert';

import 'package:image_picker/image_picker.dart';

Future<String> imageToBase64(XFile file) async {
  final bytes = await file.readAsBytes();
  return base64Encode(bytes);
}
