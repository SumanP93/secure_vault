import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:crypto/crypto.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../constants/app_constants.dart';
import '../errors/exceptions.dart';

class EncryptionHelper {
  final FlutterSecureStorage _secureStorage;
  encrypt.Key? _key;
  encrypt.IV? _iv;

  EncryptionHelper(this._secureStorage);

  // Initialize or retrieve encryption key
  Future<void> initialize() async {
    try {
      String? keyString = await _secureStorage.read(key: AppConstants.encryptionKey);
      String? ivString = await _secureStorage.read(key: AppConstants.encryptionIv);

      if (keyString == null || ivString == null) {
        // Generate new key and IV
        _key = encrypt.Key.fromSecureRandom(32);
        _iv = encrypt.IV.fromSecureRandom(16);

        await _secureStorage.write(key: AppConstants.encryptionKey, value: base64Encode(_key!.bytes));
        await _secureStorage.write(key: AppConstants.encryptionIv, value: base64Encode(_iv!.bytes));
      } else {
        _key = encrypt.Key(base64Decode(keyString));
        _iv = encrypt.IV(base64Decode(ivString));
      }
    } catch (e) {
      throw EncryptionException('Failed to initialize encryption: $e');
    }
  }

  // Encrypt data
  String encryptData(String plainText) {
    try {
      if (_key == null || _iv == null) {
        throw EncryptionException('Encryption not initialized');
      }

      final encrypter = encrypt.Encrypter(encrypt.AES(_key!));
      final encrypted = encrypter.encrypt(plainText, iv: _iv);
      return encrypted.base64;
    } catch (e) {
      throw EncryptionException('Encryption failed: $e');
    }
  }

  // Decrypt data
  String decryptData(String encryptedText) {
    try {
      if (_key == null || _iv == null) {
        throw EncryptionException('Encryption not initialized');
      }

      final encrypter = encrypt.Encrypter(encrypt.AES(_key!));
      final decrypted = encrypter.decrypt64(encryptedText, iv: _iv);
      return decrypted;
    } catch (e) {
      throw EncryptionException('Decryption failed: $e');
    }
  }

  // Hash password (for additional security)
  String hashPassword(String password) {
    final bytes = utf8.encode(password);
    final hash = sha256.convert(bytes);
    return hash.toString();
  }

  // Generate secure random string
  String generateSecureRandom(int length) {
    final random = Random.secure();
    final values = List<int>.generate(length, (i) => random.nextInt(256));
    return base64Encode(values);
  }
}
