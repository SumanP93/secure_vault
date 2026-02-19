import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/file_helper.dart';
import '../../domain/entities/account_entity.dart';
import '../../domain/usecases/add_account_usecase.dart';
import '../../domain/usecases/backup_accounts_usecase.dart';
import '../../domain/usecases/delete_account_usecase.dart';
import '../../domain/usecases/get_all_accounts_usecase.dart';
import '../../domain/usecases/restore_accounts_usecase.dart';
import '../../domain/usecases/update_account_usecase.dart';

enum AccountState { initial, loading, loaded, error }

class AccountProvider extends ChangeNotifier {
  final GetAllAccountsUseCase getAllAccountsUseCase;
  final AddAccountUseCase addAccountUseCase;
  final UpdateAccountUseCase updateAccountUseCase;
  final DeleteAccountUseCase deleteAccountUseCase;
  final BackupAccountsUseCase backupAccountsUseCase;
  final RestoreAccountsUseCase restoreAccountsUseCase;
  final FileHelper fileHelper;
  
  AccountProvider({
    required this.getAllAccountsUseCase,
    required this.addAccountUseCase,
    required this.updateAccountUseCase,
    required this.deleteAccountUseCase,
    required this.backupAccountsUseCase,
    required this.restoreAccountsUseCase,
    required this.fileHelper,
  });
  
  AccountState _state = AccountState.initial;
  List<AccountEntity> _accounts = [];
  List<AccountEntity> _filteredAccounts = [];
  String _errorMessage = '';
  String _searchQuery = '';
  String _selectedCategory = 'All';
  String _sortBy = AppConstants.sortByDate;
  
  AccountState get state => _state;
  List<AccountEntity> get accounts => _filteredAccounts;
  String get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;
  String get sortBy => _sortBy;
  
  // Load all accounts
  Future<void> loadAccounts() async {
    _state = AccountState.loading;
    notifyListeners();
    
    final result = await getAllAccountsUseCase();
    
    result.fold(
      (failure) {
        _state = AccountState.error;
        _errorMessage = failure.message;
        notifyListeners();
      },
      (accounts) {
        _accounts = accounts;
        _applyFiltersAndSort();
        _state = AccountState.loaded;
        notifyListeners();
      },
    );
  }
  
  // Add new account
  Future<bool> addAccount(AccountEntity account) async {
    final newAccount = account.copyWith(
      id: const Uuid().v4(),
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    
    final result = await addAccountUseCase(newAccount);
    
    return result.fold(
      (failure) {
        _errorMessage = failure.message;
        return false;
      },
      (_) {
        loadAccounts();
        return true;
      },
    );
  }
  
  // Update existing account
  Future<bool> updateAccount(AccountEntity account) async {
    final updatedAccount = account.copyWith(
      updatedAt: DateTime.now(),
    );
    
    final result = await updateAccountUseCase(updatedAccount);
    
    return result.fold(
      (failure) {
        _errorMessage = failure.message;
        return false;
      },
      (_) {
        loadAccounts();
        return true;
      },
    );
  }
  
  // Delete account
  Future<bool> deleteAccount(String id) async {
    final result = await deleteAccountUseCase(id);
    
    return result.fold(
      (failure) {
        _errorMessage = failure.message;
        return false;
      },
      (_) {
        loadAccounts();
        return true;
      },
    );
  }
  
  // Backup accounts
  Future<String?> backupAccounts() async {
    final result = await backupAccountsUseCase();
    
    return await result.fold(
      (failure) {
        _errorMessage = failure.message;
        return null;
      },
      (jsonData) async {
        try {
          final filePath = await fileHelper.createBackupFile(jsonData);
          return filePath;
        } catch (e) {
          _errorMessage = 'Failed to create backup file: $e';
          return null;
        }
      },
    );
  }
  
  // Restore accounts from backup
  Future<bool> restoreAccounts(String filePath) async {
    try {
      final backupData = await fileHelper.readBackupFile(filePath);
      
      if (!fileHelper.validateBackupFile(backupData)) {
        _errorMessage = 'Invalid backup file';
        return false;
      }
      
      final result = await restoreAccountsUseCase(backupData);
      
      return await result.fold(
        (failure) {
          _errorMessage = failure.message;
          return false;
        },
        (_) async {
          await loadAccounts();
          return true;
        },
      );
    } catch (e) {
      _errorMessage = 'Failed to restore accounts: $e';
      return false;
    }
  }
  
  // Search accounts
  void searchAccounts(String query) {
    _searchQuery = query;
    _applyFiltersAndSort();
    notifyListeners();
  }
  
  // Filter by category
  void filterByCategory(String category) {
    _selectedCategory = category;
    _applyFiltersAndSort();
    notifyListeners();
  }
  
  // Sort accounts
  void sortAccounts(String sortBy) {
    _sortBy = sortBy;
    _applyFiltersAndSort();
    notifyListeners();
  }
  
  // Apply filters and sorting
  void _applyFiltersAndSort() {
    var filtered = List<AccountEntity>.from(_accounts);
    
    // Apply search filter
    if (_searchQuery.isNotEmpty) {
      final lowerQuery = _searchQuery.toLowerCase();
      filtered = filtered.where((account) {
        return account.websiteName.toLowerCase().contains(lowerQuery) ||
               account.username.toLowerCase().contains(lowerQuery) ||
               (account.category?.toLowerCase().contains(lowerQuery) ?? false) ||
               (account.description?.toLowerCase().contains(lowerQuery) ?? false);
      }).toList();
    }
    
    // Apply category filter
    if (_selectedCategory != 'All') {
      filtered = filtered.where((account) {
        return account.category == _selectedCategory;
      }).toList();
    }
    
    // Apply sorting
    switch (_sortBy) {
      case AppConstants.sortByName:
        filtered.sort((a, b) => a.websiteName.compareTo(b.websiteName));
        break;
      case AppConstants.sortByCategory:
        filtered.sort((a, b) {
          final catA = a.category ?? 'Other';
          final catB = b.category ?? 'Other';
          return catA.compareTo(catB);
        });
        break;
      case AppConstants.sortByDate:
      default:
        filtered.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
        break;
    }
    
    _filteredAccounts = filtered;
  }
  
  // Clear filters
  void clearFilters() {
    _searchQuery = '';
    _selectedCategory = 'All';
    _sortBy = AppConstants.sortByDate;
    _applyFiltersAndSort();
    notifyListeners();
  }
  
  // Get accounts by category count
  Map<String, int> getCategoryCount() {
    final Map<String, int> categoryCount = {};
    
    for (var category in AppConstants.categories) {
      if (category == 'All') {
        categoryCount[category] = _accounts.length;
      } else {
        categoryCount[category] = _accounts
            .where((account) => account.category == category)
            .length;
      }
    }
    
    return categoryCount;
  }
}
