import 'dart:convert';
import 'dart:io';
import 'package:sqflite/sqflite.dart' hide DatabaseException;
import 'package:sqflite_common_ffi/sqflite_ffi.dart' hide DatabaseException;

import 'package:path/path.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/errors/exceptions.dart';
import '../../../core/utils/encryption_helper.dart';
import '../../models/account_model.dart';

abstract class AccountLocalDataSource {
  Future<List<AccountModel>> getAllAccounts();
  Future<AccountModel> getAccountById(String id);
  Future<void> addAccount(AccountModel account);
  Future<void> updateAccount(AccountModel account);
  Future<void> deleteAccount(String id);
  Future<String> backupAccounts();
  Future<void> restoreAccounts(String backupData);
  Future<List<AccountModel>> searchAccounts(String query);
}

class AccountLocalDataSourceImpl implements AccountLocalDataSource {
  Database? _database;
  final EncryptionHelper _encryptionHelper;

  AccountLocalDataSourceImpl(this._encryptionHelper);

  // Initialize database
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    try {
      if (Platform.isWindows || Platform.isLinux) {
        sqfliteFfiInit();
        databaseFactory = databaseFactoryFfi;
      }

      final dbPath = await getDatabasesPath();
      final path = join(dbPath, AppConstants.databaseName);

      return await openDatabase(
        path,
        version: AppConstants.databaseVersion,
        onCreate: _onCreate,
        onUpgrade: _onUpgrade,
      );
    } catch (e) {
      throw DatabaseException('Failed to initialize database: $e');
    }
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE ${AppConstants.accountsTable} (
        id TEXT PRIMARY KEY,
        icon TEXT NOT NULL,
        website_name TEXT NOT NULL,
        username TEXT NOT NULL,
        password TEXT NOT NULL,
        category TEXT,
        mobile TEXT,
        description TEXT,
        url TEXT,
        custom_fields TEXT,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL
      )
    ''');

    // Create indexes for better search performance
    await db.execute('''
      CREATE INDEX idx_website_name ON ${AppConstants.accountsTable}(website_name)
    ''');

    await db.execute('''
      CREATE INDEX idx_category ON ${AppConstants.accountsTable}(category)
    ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Handle database upgrades here
  }

  @override
  Future<List<AccountModel>> getAllAccounts() async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query(AppConstants.accountsTable, orderBy: 'updated_at DESC');

      return maps.map((map) {
        final decryptedMap = _decryptAccountData(map);
        return AccountModel.fromJson(decryptedMap);
      }).toList();
    } catch (e) {
      throw DatabaseException('Failed to get accounts: $e');
    }
  }

  @override
  Future<AccountModel> getAccountById(String id) async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        AppConstants.accountsTable,
        where: 'id = ?',
        whereArgs: [id],
      );

      if (maps.isEmpty) {
        throw DatabaseException('Account not found');
      }

      final decryptedMap = _decryptAccountData(maps.first);
      return AccountModel.fromJson(decryptedMap);
    } catch (e) {
      throw DatabaseException('Failed to get account: $e');
    }
  }

  @override
  Future<void> addAccount(AccountModel account) async {
    try {
      final db = await database;
      final encryptedData = _encryptAccountData(account.toJson());

      await db.insert(AppConstants.accountsTable, encryptedData, conflictAlgorithm: ConflictAlgorithm.replace);
    } catch (e) {
      throw DatabaseException('Failed to add account: $e');
    }
  }

  @override
  Future<void> updateAccount(AccountModel account) async {
    try {
      final db = await database;
      final encryptedData = _encryptAccountData(account.toJson());

      await db.update(AppConstants.accountsTable, encryptedData, where: 'id = ?', whereArgs: [account.id]);
    } catch (e) {
      throw DatabaseException('Failed to update account: $e');
    }
  }

  @override
  Future<void> deleteAccount(String id) async {
    try {
      final db = await database;
      await db.delete(AppConstants.accountsTable, where: 'id = ?', whereArgs: [id]);
    } catch (e) {
      throw DatabaseException('Failed to delete account: $e');
    }
  }

  @override
  Future<String> backupAccounts() async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query(AppConstants.accountsTable, orderBy: 'updated_at DESC');
      final accounts = maps.map((map) {
        return AccountModel.fromJson(map);
      }).toList(); //await getAllAccounts();

      final backupData = {
        'version': AppConstants.databaseVersion,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
        'accounts': accounts, //accounts.map((account) => account.toJson()).toList(),
      };

      return jsonEncode(backupData);
    } catch (e) {
      throw DatabaseException('Failed to backup accounts: $e');
    }
  }

  @override
  Future<void> restoreAccounts(String backupData) async {
    try {
      final decoded = jsonDecode(backupData) as Map<String, dynamic>;
      final accountsList = decoded['accounts'] as List;

      final db = await database;

      // Start transaction
      await db.transaction((txn) async {
        // Clear existing data
        await txn.delete(AppConstants.accountsTable);

        // Insert backup data
        for (var accountJson in accountsList) {
          //final account = AccountModel.fromJson(accountJson as Map<String, dynamic>);
          //final encryptedData = _encryptAccountData(account.toJson());
          await txn.insert(AppConstants.accountsTable, accountJson); //encryptedData);
        }
      });
    } catch (e) {
      throw DatabaseException('Failed to restore accounts: $e');
    }
  }

  @override
  Future<List<AccountModel>> searchAccounts(String query) async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query(AppConstants.accountsTable, orderBy: 'updated_at DESC');

      // Decrypt and filter
      final accounts = maps.map((map) {
        final decryptedMap = _decryptAccountData(map);
        return AccountModel.fromJson(decryptedMap);
      }).toList();

      final lowerQuery = query.toLowerCase();
      return accounts.where((account) {
        return account.websiteName.toLowerCase().contains(lowerQuery) ||
            account.username.toLowerCase().contains(lowerQuery) ||
            (account.category?.toLowerCase().contains(lowerQuery) ?? false) ||
            (account.description?.toLowerCase().contains(lowerQuery) ?? false);
      }).toList();
    } catch (e) {
      throw DatabaseException('Failed to search accounts: $e');
    }
  }

  // Encrypt sensitive fields
  Map<String, dynamic> _encryptAccountData(Map<String, dynamic> data) {
    return {
      ...data,
      'password': _encryptionHelper.encryptData(data['password'] as String),
      'username': _encryptionHelper.encryptData(data['username'] as String),
      'mobile': data['mobile'] != null ? _encryptionHelper.encryptData(data['mobile'] as String) : null,
    };
  }

  // Decrypt sensitive fields
  Map<String, dynamic> _decryptAccountData(Map<String, dynamic> data) {
    return {
      ...data,
      'password': _encryptionHelper.decryptData(data['password'] as String),
      'username': _encryptionHelper.decryptData(data['username'] as String),
      'mobile': data['mobile'] != null ? _encryptionHelper.decryptData(data['mobile'] as String) : null,
    };
  }
}
