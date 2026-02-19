import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../entities/account_entity.dart';
import '../repositories/account_repository.dart';

class UpdateAccountUseCase {
  final AccountRepository repository;

  UpdateAccountUseCase(this.repository);

  Future<Either<Failure, void>> call(AccountEntity account) async {
    // Validate required fields
    if (account.websiteName.trim().isEmpty) {
      return const Left(ValidationFailure('Website name is required'));
    }

    if (account.username.trim().isEmpty) {
      return const Left(ValidationFailure('Username/Email is required'));
    }

    if (account.password.trim().isEmpty) {
      return const Left(ValidationFailure('Password is required'));
    }

    return await repository.updateAccount(account);
  }
}
