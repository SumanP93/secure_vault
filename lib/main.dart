import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';
import 'package:provider/provider.dart';
import 'core/constants/app_colors.dart';
import 'core/utils/biometric_helper.dart';
import 'core/utils/encryption_helper.dart';
import 'core/utils/file_helper.dart';
import 'data/datasources/local/account_local_datasource.dart';
import 'data/repositories/account_repository_impl.dart';
import 'domain/repositories/account_repository.dart';
import 'domain/usecases/add_account_usecase.dart';
import 'domain/usecases/backup_accounts_usecase.dart';
import 'domain/usecases/delete_account_usecase.dart';
import 'domain/usecases/get_all_accounts_usecase.dart';
import 'domain/usecases/restore_accounts_usecase.dart';
import 'domain/usecases/update_account_usecase.dart';
import 'presentation/providers/account_provider.dart';
import 'presentation/providers/biometric_provider.dart';
import 'presentation/screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Set system UI overlay style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: AppColors.background,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  // Initialize dependencies
  final dependencies = await _initializeDependencies();

  runApp(SecureVaultApp(dependencies: dependencies));
}

Future<AppDependencies> _initializeDependencies() async {
  // Core utilities
  const secureStorage = FlutterSecureStorage();
  final encryptionHelper = EncryptionHelper(secureStorage);
  await encryptionHelper.initialize();

  final biometricHelper = BiometricHelper(LocalAuthentication());
  final fileHelper = FileHelper();

  // Data sources
  final accountLocalDataSource = AccountLocalDataSourceImpl(encryptionHelper);

  // Repositories
  final accountRepository = AccountRepositoryImpl(accountLocalDataSource);

  // Use cases
  final getAllAccountsUseCase = GetAllAccountsUseCase(accountRepository);
  final addAccountUseCase = AddAccountUseCase(accountRepository);
  final updateAccountUseCase = UpdateAccountUseCase(accountRepository);
  final deleteAccountUseCase = DeleteAccountUseCase(accountRepository);
  final backupAccountsUseCase = BackupAccountsUseCase(accountRepository);
  final restoreAccountsUseCase = RestoreAccountsUseCase(accountRepository);

  return AppDependencies(
    secureStorage: secureStorage,
    biometricHelper: biometricHelper,
    fileHelper: fileHelper,
    getAllAccountsUseCase: getAllAccountsUseCase,
    addAccountUseCase: addAccountUseCase,
    updateAccountUseCase: updateAccountUseCase,
    deleteAccountUseCase: deleteAccountUseCase,
    backupAccountsUseCase: backupAccountsUseCase,
    restoreAccountsUseCase: restoreAccountsUseCase,
  );
}

class AppDependencies {
  final FlutterSecureStorage secureStorage;
  final BiometricHelper biometricHelper;
  final FileHelper fileHelper;
  final GetAllAccountsUseCase getAllAccountsUseCase;
  final AddAccountUseCase addAccountUseCase;
  final UpdateAccountUseCase updateAccountUseCase;
  final DeleteAccountUseCase deleteAccountUseCase;
  final BackupAccountsUseCase backupAccountsUseCase;
  final RestoreAccountsUseCase restoreAccountsUseCase;

  AppDependencies({
    required this.secureStorage,
    required this.biometricHelper,
    required this.fileHelper,
    required this.getAllAccountsUseCase,
    required this.addAccountUseCase,
    required this.updateAccountUseCase,
    required this.deleteAccountUseCase,
    required this.backupAccountsUseCase,
    required this.restoreAccountsUseCase,
  });
}

class SecureVaultApp extends StatelessWidget {
  final AppDependencies dependencies;

  const SecureVaultApp({super.key, required this.dependencies});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => BiometricProvider(
            biometricHelper: dependencies.biometricHelper,
            secureStorage: dependencies.secureStorage,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => AccountProvider(
            getAllAccountsUseCase: dependencies.getAllAccountsUseCase,
            addAccountUseCase: dependencies.addAccountUseCase,
            updateAccountUseCase: dependencies.updateAccountUseCase,
            deleteAccountUseCase: dependencies.deleteAccountUseCase,
            backupAccountsUseCase: dependencies.backupAccountsUseCase,
            restoreAccountsUseCase: dependencies.restoreAccountsUseCase,
            fileHelper: dependencies.fileHelper,
          ),
        ),
      ],
      child: MaterialApp(
        title: 'SecureVault',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.dark(
            primary: AppColors.primary,
            secondary: AppColors.primaryLight,
            surface: AppColors.surface,
            error: AppColors.error,
          ),
          scaffoldBackgroundColor: AppColors.background,
          appBarTheme: const AppBarTheme(backgroundColor: AppColors.background, elevation: 0),
        ),
        home: const SplashScreen(),
      ),
    );
  }
}
