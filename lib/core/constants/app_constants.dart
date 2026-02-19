class AppConstants {
  // Database
  static const String databaseName = 'secure_vault.db';
  static const int databaseVersion = 1;
  static const String accountsTable = 'accounts';

  // Backup
  static const String backupFileExtension = '.svbackup';
  static const String backupFileName = 'secure_vault_backup';

  // Encryption
  static const String encryptionKey = 'encryption_key';
  static const String encryptionIv = 'encryption_iv';

  // Biometric
  static const String biometricEnabled = 'biometric_enabled';

  // Sorting
  static const String sortByName = 'name';
  static const String sortByDate = 'date';
  static const String sortByCategory = 'category';

  // Categories
  static const List<String> categories = [
    'All',
    'Social Media',
    'Email',
    'Banking',
    'Work',
    'Shopping',
    'Entertainment',
    'Other',
  ];
}
