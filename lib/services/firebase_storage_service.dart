import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

class FirebaseStorageService {
  FirebaseStorageService({FirebaseStorage? storage}) : _storage = storage ?? FirebaseStorage.instance;

  final FirebaseStorage _storage;

  Future<String> uploadXFile({
    required XFile file,
    required String path,
  }) async {
    final bytes = await file.readAsBytes();
    return _uploadBytes(
      bytes: bytes,
      path: path,
      fileName: file.name,
    );
  }

  Future<String> uploadPlatformFile({
    required PlatformFile file,
    required String path,
  }) async {
    final bytes = file.bytes;
    if (bytes == null) {
      throw StateError('Selected file data was not available. Please choose the file again.');
    }
    return _uploadBytes(
      bytes: bytes,
      path: path,
      fileName: file.name,
    );
  }

  Future<String> _uploadBytes({
    required Uint8List bytes,
    required String path,
    required String fileName,
  }) async {
    final ref = _storage.ref(path);
    final metadata = SettableMetadata(contentType: _contentType(fileName));
    await ref.putData(bytes, metadata);
    return ref.getDownloadURL();
  }

  String _contentType(String fileName) {
    final lower = fileName.toLowerCase();
    if (lower.endsWith('.png')) return 'image/png';
    if (lower.endsWith('.jpg') || lower.endsWith('.jpeg')) return 'image/jpeg';
    if (lower.endsWith('.pdf')) return 'application/pdf';
    return 'application/octet-stream';
  }
}
