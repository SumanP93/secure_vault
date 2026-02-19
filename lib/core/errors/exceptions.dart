class DatabaseException implements Exception {
  final String message;
  const DatabaseException(this.message);
}

class EncryptionException implements Exception {
  final String message;
  const EncryptionException(this.message);
}

class BiometricException implements Exception {
  final String message;
  const BiometricException(this.message);
}

class FileException implements Exception {
  final String message;
  const FileException(this.message);
}
