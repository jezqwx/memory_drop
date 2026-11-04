import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

abstract class DropPhotoPicker {
  Future<Uint8List?> pick(ImageSource source);
  Future<Uint8List?> recoverLostPhoto();
}

class ImagePickerDropPhotoPicker implements DropPhotoPicker {
  ImagePickerDropPhotoPicker(this._picker);

  final ImagePicker _picker;

  @override
  Future<Uint8List?> pick(ImageSource source) async {
    final image = await _picker.pickImage(
      source: source,
      imageQuality: 70,
      maxWidth: 1024,
      maxHeight: 1024,
      requestFullMetadata: false,
    );
    return image?.readAsBytes();
  }

  @override
  Future<Uint8List?> recoverLostPhoto() async {
    final response = await _picker.retrieveLostData();
    return response.file?.readAsBytes();
  }
}

final dropPhotoPickerProvider = Provider<DropPhotoPicker>(
  (ref) => ImagePickerDropPhotoPicker(ImagePicker()),
);
