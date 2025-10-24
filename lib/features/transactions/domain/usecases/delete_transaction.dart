import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../repositories/transaction_repository.dart';

@injectable
class DeleteTransaction {
  final TransactionRepository repository;

  DeleteTransaction(this.repository);

  Future<Either<Failure, void>> call(String id) async {
    if (id.trim().isEmpty) {
      return Left(ValidationFailure('El ID de transacción es obligatorio'));
    }

    // Verificar que la transacción existe
    final existingTransaction = await repository.getTransactionById(id);
    return existingTransaction.fold(
      (failure) => Left(failure),
      (existing) async {
        return await repository.deleteTransaction(id);
      },
    );
  }
}
