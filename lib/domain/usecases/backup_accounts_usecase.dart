import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../repositories/account_repository.dart';

class BackupAccountsUseCase {
  final AccountRepository repository;

  BackupAccountsUseCase(this.repository);

  Future<Either<Failure, String>> call() async {
    return await repository.backupAccounts();
  }
}
