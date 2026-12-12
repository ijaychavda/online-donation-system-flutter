import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class HubImageService {
  final ImagePicker _picker = ImagePicker();

  Future<String?> pickImage({required ImageSource source}) async {
    final picked = await _picker.pickImage(
      source: source,
      maxWidth: 1800,
      imageQuality: 88,
    );
    if (picked == null) return null;

    final root = await getApplicationDocumentsDirectory();
    final folder = Directory(p.join(root.path, 'donation_hub_images'));
    if (!await folder.exists()) {
      await folder.create(recursive: true);
    }
    final extension = p.extension(picked.path).isEmpty
        ? '.jpg'
        : p.extension(picked.path).toLowerCase();
    final destination = p.join(
      folder.path,
      'hub_${DateTime.now().millisecondsSinceEpoch}$extension',
    );
    await File(picked.path).copy(destination);
    return destination;
  }
}
