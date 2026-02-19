import 'dart:io';
import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:share_plus/share_plus.dart';
import '../constants/app_constants.dart';
import '../errors/exceptions.dart';

class FileHelper {
  // Create backup file
  Future<String> createBackupFile(String jsonData) async {
    try {
      // final directory = await getApplicationDocumentsDirectory();
      String filePath = '';
      if (Platform.isWindows || Platform.isLinux) {
        final directory = await getApplicationDocumentsDirectory();
        final timestamp = DateTime.now().millisecondsSinceEpoch;
        final fileName = '${AppConstants.backupFileName}_$timestamp${AppConstants.backupFileExtension}';
        final fileDirectory = '${directory.path}/SecureVault';

        if (!await Directory(fileDirectory).exists()) {
          await Directory(fileDirectory).create(recursive: true);
        }
        filePath = '$fileDirectory/$fileName';

        final file = File(filePath);
        await file.writeAsString(jsonData);

        print('File saved to: ${file.path}');
      }
      // Request permissions
      else if (await Permission.manageExternalStorage.request().isGranted) {
        // Construct the full path
        final String externalPath = '/storage/emulated/0/SecureVault';
        final Directory secureVaultDir = Directory(externalPath);

        // Create the directory if it doesn't exist
        if (!await secureVaultDir.exists()) {
          await secureVaultDir.create(recursive: true);
        }

        final timestamp = DateTime.now().millisecondsSinceEpoch;
        final fileName = '${AppConstants.backupFileName}_$timestamp${AppConstants.backupFileExtension}';
        filePath = '${secureVaultDir.path}/$fileName';

        final file = File(filePath);
        await file.writeAsString(jsonData);

        print('File saved to: ${file.path}');
      } else {
        print('External storage permission denied.');
      }
      return filePath;
    } catch (e) {
      throw FileException('Failed to create backup file: ${e.toString()}');
    }
  }

  // Share backup file
  Future<void> shareBackupFile(String filePath) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) {
        throw FileException('Backup file not found');
      }

      await Share.shareXFiles(
        [XFile(filePath)],
        subject: 'SecureVault Backup',
        text: 'SecureVault account backup file',
      );
    } catch (e) {
      throw FileException('Failed to share backup file: $e');
    }
  }

  // Pick backup file for restore
  Future<String?> pickBackupFile() async {
    try {
      // final result = await FilePicker.platform.pickFiles(
      //   type: FileType.custom,
      //   allowedExtensions: [AppConstants.backupFileExtension.replaceAll('.', '')],
      // );

      final result = await FilePicker.platform.pickFiles(
        type: FileType.any, // Allow any file type
      );

      if (result != null) {
        final allowedExtension = AppConstants.backupFileExtension.replaceAll('.', '');
        final filteredFiles = result.files.where((file) => file.extension == allowedExtension).toList();

        if (filteredFiles.isNotEmpty) {
          return filteredFiles.first.path;
        } else {
          return null; // No valid backup file selected
        }
      }

      // if (result != null && result.files.single.path != null) {
      //   return result.files.single.path;
      // }

      // return null;
    } catch (e) {
      throw FileException('Failed to pick backup file: $e');
    }
    return null;
  }

  // Read backup file
  Future<String> readBackupFile(String filePath) async {
    try {
      final file = File(filePath);

      if (!await file.exists()) {
        throw FileException('Backup file not found');
      }

      return await file.readAsString();
    } catch (e) {
      throw FileException('Failed to read backup file: $e');
    }
  }

  // Validate backup file
  bool validateBackupFile(String jsonData) {
    try {
      final decoded = jsonDecode(jsonData);

      if (decoded is! Map<String, dynamic>) {
        return false;
      }

      if (!decoded.containsKey('version') || !decoded.containsKey('accounts')) {
        return false;
      }

      return true;
    } catch (e) {
      return false;
    }
  }

  // Delete file
  Future<void> deleteFile(String filePath) async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      throw FileException('Failed to delete file: $e');
    }
  }
}
