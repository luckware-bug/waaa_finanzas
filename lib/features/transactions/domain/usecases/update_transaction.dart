import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../entities/transaction.dart';
import '../repositories/transaction_repository.dart';

@injectable
class UpdateTransaction {
  final TransactionRepository repository;

  UpdateTransaction(this.repository);

  Future<Either<Failure, void>> call(Transaction transaction) async {
    // Validaciones de negocio
    if (transaction.amount <= 0) {
      return Left(ValidationFailure('El monto debe ser mayor a 0'));
    }

    if (transaction.description.trim().isEmpty) {
      return Left(ValidationFailure('La descripción es obligatoria'));
    }

    if (transaction.categoryId.trim().isEmpty) {
      return Left(ValidationFailure('La categoría es obligatoria'));
    }

    // Verificar que la transacción existe
    final existingTransaction = await repository.getTransactionById(transaction.id);
    return existingTransaction.fold(
      (failure) => Left(failure),
      (existing) async {
        final updatedTransaction = transaction.copyWith(
          updatedAt: DateTime.now(),
        );
        return await repository.updateTransaction(updatedTransaction);
      },
    );
  }
}
