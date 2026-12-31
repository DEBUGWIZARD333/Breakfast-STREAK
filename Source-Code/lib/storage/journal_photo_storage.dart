import 'dart:io';

import 'package:path_provider/path_provider.dart';

class JournalPhotoStorage {
  const JournalPhotoStorage({this.rootDirectory});

  static const int maxBytes = 5 * 1024 * 1024;
  static const Set<String> allowedExtensions = {
    '.jpg',
    '.jpeg',
    '.png',
    '.webp',
    '.heic',
  };

  final Directory? rootDirectory;

  static void validate({required String fileName, required int byteLength}) {
    final dotIndex = fileName.lastIndexOf('.');
    final ext = dotIndex == -1 ? '' : fileName.substring(dotIndex).toLowerCase();
    if (!allowedExtensions.contains(ext)) {
      throw const FormatException(
        'Unsupported image type. Please choose a JPG, PNG, WebP, or HEIC photo.',
      );
    }
    if (byteLength <= 0) {
      throw const FormatException('The selected image file is empty.');
    }
    if (byteLength > maxBytes) {
      throw const FormatException(
        'Image is too large. Please choose a photo under 5 MB.',
      );
    }
  }

  Future<String> savePhoto({
    required String entryId,
    required String sourcePath,
  }) async {
    final sourceFile = File(sourcePath);
    if (!await sourceFile.exists()) {
      throw const FormatException('The selected photo could not be found.');
    }

    final bytes = await sourceFile.readAsBytes();
    validate(fileName: sourcePath, byteLength: bytes.length);

    final dotIndex = sourcePath.lastIndexOf('.');
    final ext = sourcePath.substring(dotIndex).toLowerCase();
    final baseDir = rootDirectory ?? await getApplicationDocumentsDirectory();
    final photoDir = Directory('${baseDir.path}/journal_photos');
    if (!await photoDir.exists()) {
      await photoDir.create(recursive: true);
    }

    final targetFile = File('${photoDir.path}/$entryId$ext');
    await targetFile.writeAsBytes(bytes, flush: true);
    return targetFile.path;
  }

  Future<void> deletePhoto(String? path) async {
    if (path == null || path.isEmpty) return;
    final file = File(path);
    if (await file.exists()) {
      await file.delete();
    }
  }
}
