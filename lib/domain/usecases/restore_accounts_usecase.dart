import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../repositories/account_repository.dart';

class RestoreAccountsUseCase {
  final AccountRepository repository;

  RestoreAccountsUseCase(this.repository);

  Future<Either<Failure, void>> call(String backupData) async {
    if (backupData.trim().isEmpty) {
      return const Left(ValidationFailure('Invalid backup data'));
    }

    return await repository.restoreAccounts(backupData);
  }
}
