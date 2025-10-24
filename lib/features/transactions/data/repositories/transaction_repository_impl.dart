import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../datasources/transaction_local_datasource.dart';
import '../models/transaction_model.dart';

@LazySingleton(as: TransactionRepository)
class TransactionRepositoryImpl implements TransactionRepository {
  final TransactionLocalDataSource localDataSource;

  TransactionRepositoryImpl(this.localDataSource);

  @override
  Future<Either<Failure, List<Transaction>>> getAllTransactions() async {
    try {
      final transactions = await localDataSource.getAllTransactions();
      return Right(transactions.map((model) => model.toEntity()).toList());
    } catch (e) {
      return Left(CacheFailure());
    }
  }

  @override
  Future<Either<Failure, Transaction>> getTransactionById(String id) async {
    try {
      final transaction = await localDataSource.getTransactionById(id);
      return Right(transaction.toEntity());
    } catch (e) {
      return Left(NotFoundFailure('Transacción no encontrada'));
    }
  }

  @override
  Future<Either<Failure, void>> saveTransaction(Transaction transaction) async {
    try {
      final model = TransactionModel.fromEntity(transaction);
      await localDataSource.saveTransaction(model);
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure());
    }
  }

  @override
  Future<Either<Failure, void>> updateTransaction(Transaction transaction) async {
    try {
      final model = TransactionModel.fromEntity(transaction);
      await localDataSource.updateTransaction(model);
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure());
    }
  }

  @override
  Future<Either<Failure, void>> deleteTransaction(String id) async {
    try {
      await localDataSource.deleteTransaction(id);
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure());
    }
  }

  @override
  Future<Either<Failure, List<Transaction>>> getTransactionsByCategory(String categoryId) async {
    try {
      final transactions = await localDataSource.getTransactionsByCategory(categoryId);
      return Right(transactions.map((model) => model.toEntity()).toList());
    } catch (e) {
      return Left(CacheFailure());
    }
  }

  @override
  Future<Either<Failure, List<Transaction>>> getTransactionsByDateRange(DateTime start, DateTime end) async {
    try {
      final transactions = await localDataSource.getTransactionsByDateRange(start, end);
      return Right(transactions.map((model) => model.toEntity()).toList());
    } catch (e) {
      return Left(CacheFailure());
    }
  }

  @override
  Future<Either<Failure, List<Transaction>>> getTransactionsByType(TransactionType type) async {
    try {
      final transactions = await localDataSource.getTransactionsByType(type.index);
      return Right(transactions.map((model) => model.toEntity()).toList());
    } catch (e) {
      return Left(CacheFailure());
    }
  }

  @override
  Future<Either<Failure, double>> getTotalByType(TransactionType type, {DateTime? start, DateTime? end}) async {
    try {
      final transactions = await localDataSource.getTransactionsByType(type.index);
      
      double total = 0;
      for (final transaction in transactions) {
        // Filtrar por rango de fechas si se especifica
        if (start != null && end != null) {
          if (transaction.date.isAfter(start.subtract(const Duration(days: 1))) &&
              transaction.date.isBefore(end.add(const Duration(days: 1)))) {
            total += transaction.amount;
          }
        } else {
          total += transaction.amount;
        }
      }
      
      return Right(total);
    } catch (e) {
      return Left(CacheFailure());
    }
  }

  @override
  Future<Either<Failure, Map<String, double>>> getExpensesByCategory({DateTime? start, DateTime? end}) async {
    try {
      final transactions = await localDataSource.getTransactionsByType(TransactionType.expense.index);
      
      final Map<String, double> categoryTotals = {};
      
      for (final transaction in transactions) {
        // Filtrar por rango de fechas si se especifica
        if (start != null && end != null) {
          if (transaction.date.isAfter(start.subtract(const Duration(days: 1))) &&
              transaction.date.isBefore(end.add(const Duration(days: 1)))) {
            categoryTotals[transaction.categoryId] = 
                (categoryTotals[transaction.categoryId] ?? 0) + transaction.amount;
          }
        } else {
          categoryTotals[transaction.categoryId] = 
              (categoryTotals[transaction.categoryId] ?? 0) + transaction.amount;
        }
      }
      
      return Right(categoryTotals);
    } catch (e) {
      return Left(CacheFailure());
    }
  }

  @override
  Future<Either<Failure, List<Transaction>>> getRecurringTransactions() async {
    try {
      final transactions = await localDataSource.getAllTransactions();
      final recurringTransactions = transactions
          .where((model) => model.isRecurring)
          .map((model) => model.toEntity())
          .toList();
      return Right(recurringTransactions);
    } catch (e) {
      return Left(CacheFailure());
    }
  }
}
