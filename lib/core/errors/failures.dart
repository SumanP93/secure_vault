abstract class Failure {
  final String message;
  const Failure(this.message);
}

class DatabaseFailure extends Failure {
  const DatabaseFailure(super.message);
}

class EncryptionFailure extends Failure {
  const EncryptionFailure(super.message);
}

class BiometricFailure extends Failure {
  const BiometricFailure(super.message);
}

class FileFailure extends Failure {
  const FileFailure(super.message);
}

class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}
