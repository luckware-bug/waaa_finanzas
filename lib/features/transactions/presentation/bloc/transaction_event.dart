import 'package:equatable/equatable.dart';
import '../../domain/entities/transaction.dart';

abstract class TransactionEvent extends Equatable {
  const TransactionEvent();

  @override
  List<Object?> get props => [];
}

class LoadTransactions extends TransactionEvent {
  const LoadTransactions();
}

class AddTransaction extends TransactionEvent {
  final Transaction transaction;

  const AddTransaction(this.transaction);

  @override
  List<Object?> get props => [transaction];
}

class UpdateTransaction extends TransactionEvent {
  final Transaction transaction;

  const UpdateTransaction(this.transaction);

  @override
  List<Object?> get props => [transaction];
}

class DeleteTransaction extends TransactionEvent {
  final String id;

  const DeleteTransaction(this.id);

  @override
  List<Object?> get props => [id];
}

class FilterTransactionsByCategory extends TransactionEvent {
  final String categoryId;

  const FilterTransactionsByCategory(this.categoryId);

  @override
  List<Object?> get props => [categoryId];
}

class FilterTransactionsByType extends TransactionEvent {
  final TransactionType type;

  const FilterTransactionsByType(this.type);

  @override
  List<Object?> get props => [type];
}

class FilterTransactionsByDateRange extends TransactionEvent {
  final DateTime start;
  final DateTime end;

  const FilterTransactionsByDateRange(this.start, this.end);

  @override
  List<Object?> get props => [start, end];
}

class ClearFilters extends TransactionEvent {
  const ClearFilters();
}

class ValidateAndAddTransaction extends TransactionEvent {
  final Transaction transaction;

  const ValidateAndAddTransaction(this.transaction);

  @override
  List<Object> get props => [transaction];
}

class ConfirmTransactionWithAlert extends TransactionEvent {
  final Transaction transaction;

  const ConfirmTransactionWithAlert(this.transaction);

  @override
  List<Object> get props => [transaction];
}
