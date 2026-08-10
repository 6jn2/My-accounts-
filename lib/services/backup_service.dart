import 'dart:io';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:file_picker/file_picker.dart';
import 'package:share_plus/share_plus.dart';
import 'package:sqflite/sqflite.dart';
import '../database/database_helper.dart';
import '../utils/constants.dart';

class BackupService {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  /// Create a backup of the database
  Future<String?> createBackup() async {
    try {
      // Get the current database path
      final dbPath = await getDatabasesPath();
      final sourcePath = join(dbPath, DatabaseConstants.databaseName);
      
      // Check if database exists
      if (!await File(sourcePath).exists()) {
        throw Exception('Database file not found');
      }

      // Get the downloads directory (or documents for iOS)
      Directory? targetDir;
      if (Platform.isAndroid) {
        targetDir = await getExternalStorageDirectory();
      } else if (Platform.isIOS) {
        targetDir = await getApplicationDocumentsDirectory();
      } else if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
        targetDir = await getDownloadsDirectory();
      }

      if (targetDir == null) {
        throw Exception('Could not access storage directory');
      }

      // Create backup filename with timestamp
      final timestamp = DateTime.now().toIso8601String().replaceAll(':', '-').split('.')[0];
      final backupFileName = 'accounts_backup_$timestamp.db';
      final backupPath = join(targetDir.path, backupFileName);

      // Copy database file
      await File(sourcePath).copy(backupPath);

      return backupPath;
    } catch (e) {
      rethrow;
    }
  }

  /// Restore database from a backup file
  Future<bool> restoreBackup(String backupFilePath) async {
    try {
      // Check if backup file exists
      final backupFile = File(backupFilePath);
      if (!await backupFile.exists()) {
        throw Exception('ملف النسخة الاحتياطية غير موجود');
      }

      // Validate it's a SQLite file (starts with "SQLite format 3")
      final bytes = await backupFile.openRead(0, 16).first;
      final header = String.fromCharCodes(bytes.take(15));
      if (!header.startsWith('SQLite format 3')) {
        throw Exception('الملف المختار ليس نسخة احتياطية صحيحة');
      }

      // Close current database connection
      await _dbHelper.close();

      // Get the database path
      final dbPath = await getDatabasesPath();
      final targetPath = join(dbPath, DatabaseConstants.databaseName);

      // Delete existing database
      if (await File(targetPath).exists()) {
        await File(targetPath).delete();
      }

      // Copy backup file to database location
      await backupFile.copy(targetPath);

      // Re-initialize the database connection
      await _dbHelper.database;

      return true;
    } catch (e) {
      // Try to re-open DB even if restore failed
      try { await _dbHelper.database; } catch (_) {}
      rethrow;
    }
  }

  /// Pick a backup file for restoration
  Future<String?> pickBackupFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['db'],
        allowCompression: false,
        dialogTitle: 'اختر ملف النسخة الاحتياطية',
      );

      if (result != null && result.files.isNotEmpty) {
        final path = result.files.first.path;
        if (path != null && path.isNotEmpty) {
          return path;
        }
      }

      return null;
    } catch (e) {
      rethrow;
    }
  }

  /// Share backup file
  Future<void> shareBackup(String backupFilePath) async {
    try {
      if (!await File(backupFilePath).exists()) {
        throw Exception('Backup file not found');
      }

      await Share.shareXFiles(
        [XFile(backupFilePath)],
        subject: 'نسخة احتياطية - تطبيق إدارة الحسابات',
      );
    } catch (e) {
      rethrow;
    }
  }

  /// Get list of existing backups
  Future<List<FileSystemEntity>> getExistingBackups() async {
    try {
      Directory? targetDir;
      if (Platform.isAndroid) {
        targetDir = await getExternalStorageDirectory();
      } else if (Platform.isIOS) {
        targetDir = await getApplicationDocumentsDirectory();
      } else if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
        targetDir = await getDownloadsDirectory();
      }

      if (targetDir == null) {
        return [];
      }

      final files = targetDir.listSync();
      return files.where((file) => 
        file.path.endsWith('.db') && 
        file.path.contains('accounts_backup_')
      ).toList();
    } catch (e) {
      return [];
    }
  }
}
