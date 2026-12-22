import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

export 'package:image_picker/image_picker.dart' show ImageSource, XFile;

/// El usuario negó el permiso de cámara.
class PhotoPermissionDenied implements Exception {
  const PhotoPermissionDenied();
}

/// Captura o elige una foto. Sobreescribible en tests (sin cámara).
abstract class PhotoPicker {
  /// null si el usuario cancela. Lanza [PhotoPermissionDenied] sin permiso.
  Future<XFile?> pick(ImageSource source);
}

class ImagePickerPhotoPicker implements PhotoPicker {
  ImagePickerPhotoPicker([ImagePicker? picker])
    : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  @override
  Future<XFile?> pick(ImageSource source) async {
    try {
      // Se limita el tamaño para acotar el peso de lo que se envía a la IA.
      return await _picker.pickImage(
        source: source,
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 85,
      );
    } on PlatformException catch (e) {
      if (e.code == 'camera_access_denied') throw const PhotoPermissionDenied();
      rethrow;
    }
  }
}

final photoPickerProvider = Provider<PhotoPicker>(
  (ref) => ImagePickerPhotoPicker(),
);
