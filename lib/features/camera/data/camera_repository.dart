// lib\features\camera\data\camera_repository.dart
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_auth_app/features/location/data/location_repository.dart';
import 'package:flutter_auth_app/features/photo_club/data/schema/firestore_schema.dart';
import 'package:image_picker/image_picker.dart';
import 'package:logger/logger.dart';

// camera_repository.dart
abstract class ICameraRepository {
  /// Returns an absolute file path to the captured image,
  /// or null if the user cancels.
  Future<String?> capture();

  Future<void> uploadImageToFirestore(
    String path,
    LocationPoint location,
  ) async {}
}

class CameraRepository implements ICameraRepository {
  final ImagePicker _picker;
  final logger = Logger(printer: SimplePrinter());

  CameraRepository({ImagePicker? picker}) : _picker = picker ?? ImagePicker();

  @override
  Future<String?> capture() async {
    final file = await _picker.pickImage(source: ImageSource.camera);
    return file?.path; // null if cancelled
  }

  @override
  Future<void> uploadImageToFirestore(
    String path,
    LocationPoint location,
  ) async {
    try {
      final file = File(path);

      // double-check file exists before upload
      if (!await file.exists()) {
        throw Exception('File not found at path: $path');
      }

      // pick extension from file name
      final ext = file.path.split('.').last.toLowerCase();

      // create unique filename (timestamp)
      final filename = '${DateTime.now().millisecondsSinceEpoch}.$ext';

      // reference inside Firebase Storage bucket
      final ref = FirebaseStorage.instance.ref().child('uploads/$filename');

      // optional: set metadata so clients know the mime type
      final metadata = SettableMetadata(
        contentType: _getMimeType(ext),
        customMetadata: {
          'latitude': location.latitude.toString(),
          'longitude': location.longitude.toString(),
        },
      );

      // perform upload
      await ref.putFile(file, metadata);

      // (optional) get a download URL if you want to use it later
      final url = await ref.getDownloadURL();
      final fullMetadata = await ref.getMetadata();
      print('Full upload metadata: $fullMetadata');
      print('Upload successful. File available at: $url');
      print('About to write to Firestore');

      // Photo Club: persist metadata in Firestore using schema constants.
      // This runs after Storage succeeds so every upload has a matching doc.
      final uid = FirebaseAuth.instance.currentUser?.uid ?? 'anonymous';
      // Use doc().set() instead of add() so we control the id directly and avoid
      // relying on a returned DocumentReference from the plugin bridge.
      final docId = DateTime.now().millisecondsSinceEpoch.toString();
      await FirebaseFirestore.instance
          .collection(FirestoreCollections.photos)
          .doc(docId)
          .set({
            PhotoFields.groupId: PhotoClubDevDefaults.placeholderGroupId,
            PhotoFields.authorUserId: uid,
            PhotoFields.storagePath: ref.fullPath,
            PhotoFields.downloadUrl: url,
            PhotoFields.latitude: location.latitude,
            PhotoFields.longitude: location.longitude,
            PhotoFields.createdAt: FieldValue.serverTimestamp(),
          });
      // Proof of write: use this ID in Firebase Console → Firestore → photos
      print(
        'Firestore write OK: collection=${FirestoreCollections.photos} '
        'docId=$docId',
      );
    } catch (e, st) {
      logger.e('Upload failed: $e', error: e, stackTrace: st);
      rethrow;
    }
  }

  // quick utility for mime types
  String _getMimeType(String ext) {
    switch (ext) {
      case 'png':
        return 'image/png';
      case 'webp':
        return 'image/webp';
      case 'gif':
        return 'image/gif';
      default:
        return 'image/jpeg';
    }
  }
}
