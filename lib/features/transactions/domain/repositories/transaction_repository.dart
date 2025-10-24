import '../entities/transaction.dart';
import '../../../../core/errors/failures.dart';
import 'package:dartz/dartz.dart';

abstract class TransactionRepository {
  Future<Either<Failure, List<Transaction>>> getAllTransactions();
  Future<Either<Failure, Transaction>> getTransactionById(String id);
  Future<Either<Failure, void>> saveTransaction(Transaction transaction);
  Future<Either<Failure, void>> updateTransaction(Transaction transaction);
  Future<Either<Failure, void>> deleteTransaction(String id);
  Future<Either<Failure, List<Transaction>>> getTransactionsByCategory(String categoryId);
  Future<Either<Failure, List<Transaction>>> getTransactionsByDateRange(DateTime start, DateTime end);
  Future<Either<Failure, List<Transaction>>> getTransactionsByType(TransactionType type);
  Future<Either<Failure, double>> getTotalByType(TransactionType type, {DateTime? start, DateTime? end});
  Future<Either<Failure, Map<String, double>>> getExpensesByCategory({DateTime? start, DateTime? end});
  Future<Either<Failure, List<Transaction>>> getRecurringTransactions();
}
