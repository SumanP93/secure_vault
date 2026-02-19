import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../entities/account_entity.dart';

abstract class AccountRepository {
  Future<Either<Failure, List<AccountEntity>>> getAllAccounts();
  Future<Either<Failure, AccountEntity>> getAccountById(String id);
  Future<Either<Failure, void>> addAccount(AccountEntity account);
  Future<Either<Failure, void>> updateAccount(AccountEntity account);
  Future<Either<Failure, void>> deleteAccount(String id);
  Future<Either<Failure, String>> backupAccounts();
  Future<Either<Failure, void>> restoreAccounts(String backupData);
  Future<Either<Failure, List<AccountEntity>>> searchAccounts(String query);
}
