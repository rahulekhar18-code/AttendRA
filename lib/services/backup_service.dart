import 'dart:convert';
import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:sqflite/sqflite.dart';

import '../data/database/app_database.dart';

class BackupService {
  Future<File> createBackupZip() async {
    final dbPath = p.join(await getDatabasesPath(), AppDatabase.dbName);
    final appDir = await getApplicationDocumentsDirectory();
    final attachmentsDir = Directory(p.join(appDir.path, 'attachments'));
    final backupDir = Directory(p.join(appDir.path, 'backups'));
    if (!await backupDir.exists()) {
      await backupDir.create(recursive: true);
    }

    // Flush DB cleanly before archiving
    await AppDatabase.instance.close();

    final stamp = DateTime.now().millisecondsSinceEpoch;
    final zipPath = p.join(backupDir.path, 'AttendRA_Backup_$stamp.zip');
    final encoder = ZipFileEncoder()..create(zipPath);

    final dbFile = File(dbPath);
    if (await dbFile.exists()) {
      await encoder.addFile(dbFile, AppDatabase.dbName);
    }

    if (await attachmentsDir.exists()) {
      await encoder.addDirectory(attachmentsDir, includeDirName: true);
    }

    final meta = jsonEncode({
      'app': 'AttendRA',
      'version': 1,
      'createdAt': DateTime.now().toIso8601String(),
    });
    encoder.addArchiveFile(
      ArchiveFile('backup_meta.json', meta.length, utf8.encode(meta)),
    );

    await encoder.close();

    // Re-open DB for continued app usage
    await AppDatabase.instance.database;

    return File(zipPath);
  }

  Future<void> shareBackup(File zipFile) async {
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(zipFile.path)],
        subject: 'AttendRA Full Backup (.zip)',
      ),
    );
  }

  Future<bool> restoreBackupFromPicker() async {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['zip'],
    );
    if (files.isEmpty || files.first.path == null) return false;

    final zipFile = File(files.first.path!);
    final bytes = await zipFile.readAsBytes();
    final archive = ZipDecoder().decodeBytes(bytes);

    final dbPath = p.join(await getDatabasesPath(), AppDatabase.dbName);
    final appDir = await getApplicationDocumentsDirectory();

    await AppDatabase.instance.close();

    for (final file in archive) {
      if (!file.isFile) continue;
      final data = file.content as List<int>;
      if (file.name == AppDatabase.dbName) {
        final out = File(dbPath);
        await out.create(recursive: true);
        await out.writeAsBytes(data, flush: true);
      } else if (file.name.startsWith('attachments/')) {
        final out = File(p.join(appDir.path, file.name));
        await out.create(recursive: true);
        await out.writeAsBytes(data, flush: true);
      }
    }

    await AppDatabase.instance.database;
    return true;
  }
}
