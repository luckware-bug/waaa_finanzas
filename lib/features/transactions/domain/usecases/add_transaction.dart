import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/utils/balance_validator.dart';
import '../entities/transaction.dart';
import '../repositories/transaction_repository.dart';

@injectable
class AddTransaction {
  final TransactionRepository repository;
  final BalanceValidator balanceValidator;

  AddTransaction(this.repository, this.balanceValidator);

  Future<Either<Failure, TransactionValidationResult>> call(Transaction transaction) async {
    // Validaciones básicas
    if (transaction.amount <= 0) {
      return Left(ValidationFailure('El monto debe ser mayor a 0'));
    }

    if (transaction.description.trim().isEmpty) {
      return Left(ValidationFailure('La descripción es obligatoria'));
    }

    if (transaction.categoryId.trim().isEmpty) {
      return Left(ValidationFailure('La categoría es obligatoria'));
    }

    // Validación de balance para gastos
    if (transaction.type == TransactionType.expense) {
      final balanceValidation = await balanceValidator.validateExpense(transaction);
      
      return Right(TransactionValidationResult(
        isValid: balanceValidation.isValid && balanceValidation.alertType == null,
        balanceValidation: balanceValidation,
        transaction: transaction,
      ));
    }

    // Para ingresos, siempre es válido
    return Right(TransactionValidationResult(
      isValid: true,
      balanceValidation: BalanceValidationResult.valid(),
      transaction: transaction,
    ));
  }

  /// Guarda la transacción sin validación adicional
  Future<Either<Failure, void>> saveTransaction(Transaction transaction) async {
    return await repository.saveTransaction(transaction);
  }
}

class TransactionValidationResult {
  final bool isValid;
  final BalanceValidationResult balanceValidation;
  final Transaction transaction;

  const TransactionValidationResult({
    required this.isValid,
    required this.balanceValidation,
    required this.transaction,
  });
}
