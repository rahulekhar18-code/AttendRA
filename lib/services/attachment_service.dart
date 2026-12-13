import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import '../data/models/attachment.dart';

class AttachmentService {
  final ImagePicker _imagePicker = ImagePicker();
  final Uuid _uuid = const Uuid();

  Future<Directory> _getAttachmentsDir() async {
    final appDir = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(appDir.path, 'attachments'));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  Future<Attachment?> pickFromGallery(String lectureInstanceId) async {
    final xfile = await _imagePicker.pickImage(source: ImageSource.gallery);
    if (xfile == null) return null;
    return _persistFile(lectureInstanceId, xfile.path, xfile.name, 'image');
  }

  Future<Attachment?> pickFromCamera(String lectureInstanceId) async {
    final xfile = await _imagePicker.pickImage(source: ImageSource.camera);
    if (xfile == null) return null;
    return _persistFile(lectureInstanceId, xfile.path, xfile.name, 'image');
  }

  Future<Attachment?> pickDocument(String lectureInstanceId) async {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'png', 'jpg', 'jpeg', 'webp'],
    );
    if (files.isEmpty) return null;
    final picked = files.first;
    if (picked.path == null) return null;
    final ext = p.extension(picked.name).toLowerCase();
    final type = ext == '.pdf' ? 'pdf' : 'image';
    return _persistFile(lectureInstanceId, picked.path!, picked.name, type);
  }

  Future<Attachment> _persistFile(
    String lectureInstanceId,
    String sourcePath,
    String originalName,
    String fileType,
  ) async {
    final dir = await _getAttachmentsDir();
    final id = _uuid.v4();
    final safeName = '${id}_${p.basename(originalName)}';
    final destPath = p.join(dir.path, safeName);
    final sourceFile = File(sourcePath);
    final copied = await sourceFile.copy(destPath);
    final size = await copied.length();

    return Attachment(
      id: id,
      lectureInstanceId: lectureInstanceId,
      fileName: originalName,
      filePath: copied.path,
      fileType: fileType,
      fileSizeBytes: size,
      createdAt: DateTime.now().toIso8601String(),
    );
  }

  Future<void> deleteLocalFile(String filePath) async {
    final file = File(filePath);
    if (await file.exists()) {
      await file.delete();
    }
  }
}
