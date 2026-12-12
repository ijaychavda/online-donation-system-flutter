import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';

class StorageService {
  final FirebaseStorage storage;

  StorageService(this.storage);

  Future<String> uploadFile({
    required File file,
    required String path,
  }) async {
    final ref = storage.ref().child(path);
    final uploadTask = await ref.putFile(file);
    return uploadTask.ref.getDownloadURL();
  }
}
