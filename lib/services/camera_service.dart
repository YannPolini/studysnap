import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:mime/mime.dart';
import 'package:permission_handler/permission_handler.dart';

class StudyPhoto {
  final Uint8List bytes;
  final String mimeType;
  const StudyPhoto(this.bytes, this.mimeType);
}

class PhotoException implements Exception {
  final String message;
  const PhotoException(this.message);
}

class CameraService {
  final _picker = ImagePicker();

  Future<StudyPhoto?> pick(ImageSource source) async {
    if (source == ImageSource.camera) {
      final status = await Permission.camera.request();
      if (!status.isGranted) {
        throw PhotoException(status.isPermanentlyDenied
            ? 'Enable camera access in Android settings, or choose Gallery or Text.'
            : 'Camera access is needed to take a photo. You can also choose Gallery or Text.');
      }
    }
    final file = await _picker.pickImage(
        source: source,
        maxWidth: 2400,
        maxHeight: 2400,
        imageQuality: 88,
        requestFullMetadata: false);
    return file == null ? null : _read(file);
  }

  // Android can reclaim the app while the external picker is open.
  Future<StudyPhoto?> recover() async {
    final result = await _picker.retrieveLostData();
    if (result.exception != null) throw result.exception!;
    final files = result.files;
    return files == null || files.isEmpty ? null : _read(files.first);
  }

  Future<StudyPhoto> _read(XFile file) async {
    if (await file.length() > 10 * 1024 * 1024) {
      throw const PhotoException('Choose a smaller image (up to 10 MB).');
    }
    final bytes = await file.readAsBytes();
    final mime = lookupMimeType(file.name, headerBytes: bytes);
    if (bytes.isEmpty ||
        !{'image/png', 'image/jpeg', 'image/webp'}.contains(mime)) {
      throw const PhotoException('Choose a JPEG, PNG or WebP photo.');
    }
    return StudyPhoto(bytes, mime!);
  }
}
