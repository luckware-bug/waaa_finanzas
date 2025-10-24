import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../entities/transaction.dart';
import '../repositories/transaction_repository.dart';

@injectable
class GetTransactions {
  final TransactionRepository repository;

  GetTransactions(this.repository);

  Future<Either<Failure, List<Transaction>>> call() async {
    return await repository.getAllTransactions();
  }
}

@injectable
class GetTransactionsByDateRange {
  final TransactionRepository repository;

  GetTransactionsByDateRange(this.repository);

  Future<Either<Failure, List<Transaction>>> call({
    required DateTime start,
    required DateTime end,
  }) async {
    if (start.isAfter(end)) {
      return Left(ValidationFailure('La fecha de inicio debe ser anterior a la fecha de fin'));
    }

    return await repository.getTransactionsByDateRange(start, end);
  }
}

@injectable
class GetTransactionsByCategory {
  final TransactionRepository repository;

  GetTransactionsByCategory(this.repository);

  Future<Either<Failure, List<Transaction>>> call(String categoryId) async {
    if (categoryId.trim().isEmpty) {
      return Left(ValidationFailure('El ID de categoría es obligatorio'));
    }

    return await repository.getTransactionsByCategory(categoryId);
  }
}

@injectable
class GetTransactionsByType {
  final TransactionRepository repository;

  GetTransactionsByType(this.repository);

  Future<Either<Failure, List<Transaction>>> call(TransactionType type) async {
    return await repository.getTransactionsByType(type);
  }
}
