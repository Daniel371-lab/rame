import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

class StorageService {
  static final StorageService _instance = StorageService._internal();
  factory StorageService() => _instance;
  StorageService._internal();

  final _storage = FirebaseStorage.instance;
  final _picker = ImagePicker();

  Future<String?> pickAndUploadProfilePhoto() async {
    try {
      final picked = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 80,
      );

      if (picked == null) return null;

      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) return null;

      final tempDir = await getTemporaryDirectory();
      final targetPath = '${tempDir.path}/profile_$uid.webp';

      final compressed = await FlutterImageCompress.compressAndGetFile(
        picked.path,
        targetPath,
        minWidth: 200,
        minHeight: 200,
        quality: 75,
        format: CompressFormat.jpeg,
      );

      if (compressed == null) return null;

      final ref = _storage.ref().child('profile_photos/$uid.webp');
      await ref.putFile(File(compressed.path));
      final url = await ref.getDownloadURL();
      return url;
    } catch (e) {
      return null;
    }
  }

  Future<void> deleteProfilePhoto() async {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) return;
      await _storage.ref().child('profile_photos/$uid.webp').delete();
    } catch (_) {}
  }
}