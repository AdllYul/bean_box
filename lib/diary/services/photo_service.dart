import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

enum CameraAccess { granted, denied, permanentlyDenied }

/// Camera / gallery access and photo files.
class PhotoService {
  final ImagePicker _picker = ImagePicker();

  /// Android: CAMERA is declared in AndroidManifest.xml, so the app must
  /// hold it at runtime before opening the camera.
  /// iOS: image_picker shows the system prompt itself, using the text
  /// from NSCameraUsageDescription.
  Future<CameraAccess> ensureCameraPermission() async {
    if (!Platform.isAndroid) return CameraAccess.granted;

    final status = await Permission.camera.request();
    if (status.isGranted) return CameraAccess.granted;
    if (status.isPermanentlyDenied) return CameraAccess.permanentlyDenied;
    return CameraAccess.denied;
  }

  /// Opens the camera or the gallery. Returns null if the user cancels.
  /// The photo is compressed: JPEG quality 80, at most 1080 px wide.
  Future<XFile?> pick(ImageSource source) {
    return _picker.pickImage(
      source: source,
      imageQuality: 80,
      maxWidth: 1080,
    );
  }

  /// Android can kill our app while the camera app is open (low memory).
  /// This returns the photo that was taken before that happened.
  Future<XFile?> retrieveLostPhoto() async {
    if (!Platform.isAndroid) return null;
    final response = await _picker.retrieveLostData();
    if (response.isEmpty) return null;
    return response.file;
  }

  /// image_picker returns a file in a temporary/cache folder that the OS
  /// may clean. Copy it into the app's documents folder to keep it.
  Future<String> savePermanently(XFile photo, String id) async {
    final docs = await getApplicationDocumentsDirectory();
    final folder = Directory('${docs.path}/diary_photos');
    await folder.create(recursive: true);

    final name = photo.name;
    final extension = name.contains('.') ? name.split('.').last : 'jpg';
    final path = '${folder.path}/$id.$extension';
    await photo.saveTo(path);
    return path;
  }

  Future<void> deletePhoto(String path) async {
    final file = File(path);
    if (await file.exists()) await file.delete();
  }
}
