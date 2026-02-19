import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../repositories/account_repository.dart';

class DeleteAccountUseCase {
  final AccountRepository repository;

  DeleteAccountUseCase(this.repository);

  Future<Either<Failure, void>> call(String id) async {
    if (id.trim().isEmpty) {
      return const Left(ValidationFailure('Invalid account ID'));
    }

    return await repository.deleteAccount(id);
  }
}
