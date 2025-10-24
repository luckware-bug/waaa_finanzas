import 'package:hive/hive.dart';
import 'package:injectable/injectable.dart';
import '../models/transaction_model.dart';
import '../../../../core/constants/app_constants.dart';

abstract class TransactionLocalDataSource {
  Future<void> init();
  Future<List<TransactionModel>> getAllTransactions();
  Future<TransactionModel> getTransactionById(String id);
  Future<void> saveTransaction(TransactionModel transaction);
  Future<void> updateTransaction(TransactionModel transaction);
  Future<void> deleteTransaction(String id);
  Future<List<TransactionModel>> getTransactionsByCategory(String categoryId);
  Future<List<TransactionModel>> getTransactionsByDateRange(DateTime start, DateTime end);
  Future<List<TransactionModel>> getTransactionsByType(int typeIndex);
}

@LazySingleton(as: TransactionLocalDataSource)
class TransactionLocalDataSourceImpl implements TransactionLocalDataSource {
  late Box<TransactionModel> _transactionBox;

  @override
  Future<void> init() async {
    _transactionBox = await Hive.openBox<TransactionModel>(AppConstants.transactionsBox);
  }

  @override
  Future<List<TransactionModel>> getAllTransactions() async {
    return _transactionBox.values.toList()
      ..sort((a, b) => b.date.compareTo(a.date)); // Más recientes primero
  }

  @override
  Future<TransactionModel> getTransactionById(String id) async {
    final transaction = _transactionBox.get(id);
    if (transaction == null) {
      throw Exception('Transaction with id $id not found');
    }
    return transaction;
  }

  @override
  Future<void> saveTransaction(TransactionModel transaction) async {
    await _transactionBox.put(transaction.id, transaction);
  }

  @override
  Future<void> updateTransaction(TransactionModel transaction) async {
    await _transactionBox.put(transaction.id, transaction);
  }

  @override
  Future<void> deleteTransaction(String id) async {
    await _transactionBox.delete(id);
  }

  @override
  Future<List<TransactionModel>> getTransactionsByCategory(String categoryId) async {
    return _transactionBox.values
        .where((transaction) => transaction.categoryId == categoryId)
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  @override
  Future<List<TransactionModel>> getTransactionsByDateRange(DateTime start, DateTime end) async {
    return _transactionBox.values
        .where((transaction) => 
            transaction.date.isAfter(start.subtract(const Duration(days: 1))) &&
            transaction.date.isBefore(end.add(const Duration(days: 1))))
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  @override
  Future<List<TransactionModel>> getTransactionsByType(int typeIndex) async {
    return _transactionBox.values
        .where((transaction) => transaction.typeIndex == typeIndex)
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }
}
