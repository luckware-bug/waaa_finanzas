import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/usecases/add_transaction.dart' as add_transaction;
import '../../domain/usecases/get_transactions.dart';
import '../../domain/usecases/update_transaction.dart' as update_transaction;
import '../../domain/usecases/delete_transaction.dart' as delete_transaction;
import 'transaction_event.dart';
import 'transaction_state.dart';

@singleton
class TransactionBloc extends Bloc<TransactionEvent, TransactionState> {
  final add_transaction.AddTransaction _addTransaction;
  final GetTransactions _getTransactions;
  final GetTransactionsByDateRange _getTransactionsByDateRange;
  final GetTransactionsByCategory _getTransactionsByCategory;
  final GetTransactionsByType _getTransactionsByType;
  final update_transaction.UpdateTransaction _updateTransaction;
  final delete_transaction.DeleteTransaction _deleteTransaction;

  TransactionBloc(
    this._addTransaction,
    this._getTransactions,
    this._getTransactionsByDateRange,
    this._getTransactionsByCategory,
    this._getTransactionsByType,
    this._updateTransaction,
    this._deleteTransaction,
  ) : super(const TransactionInitial()) {
    on<LoadTransactions>(_onLoadTransactions);
    on<AddTransaction>(_onAddTransaction);
    on<UpdateTransaction>(_onUpdateTransaction);
    on<DeleteTransaction>(_onDeleteTransaction);
        on<FilterTransactionsByCategory>(_onFilterTransactionsByCategory);
        on<FilterTransactionsByType>(_onFilterTransactionsByType);
        on<FilterTransactionsByDateRange>(_onFilterTransactionsByDateRange);
        on<ClearFilters>(_onClearFilters);
        on<ValidateAndAddTransaction>(_onValidateAndAddTransaction);
        on<ConfirmTransactionWithAlert>(_onConfirmTransactionWithAlert);
  }

  Future<void> _onLoadTransactions(LoadTransactions event, Emitter<TransactionState> emit) async {
    emit(const TransactionLoading());

    final result = await _getTransactions();
    result.fold(
      (failure) {
        emit(TransactionError('Error al cargar transacciones'));
      },
      (transactions) {
        // Excluir transacciones recurrentes del cálculo del balance
        final regularTransactions = transactions.where((t) => !t.isRecurring).toList();
        
        final totalIncome = regularTransactions
            .where((t) => t.type == TransactionType.income)
            .fold(0.0, (sum, t) => sum + t.amount);
        
        final totalExpense = regularTransactions
            .where((t) => t.type == TransactionType.expense)
            .fold(0.0, (sum, t) => sum + t.amount);

        emit(TransactionLoaded(
          transactions: transactions,
          filteredTransactions: transactions,
          totalIncome: totalIncome,
          totalExpense: totalExpense,
          balance: totalIncome - totalExpense,
        ));
      },
    );
  }

  Future<void> _onAddTransaction(AddTransaction event, Emitter<TransactionState> emit) async {
    final result = await _addTransaction(event.transaction);
    result.fold(
      (failure) => emit(TransactionError('Error al agregar transacción')),
      (_) {
        emit(const TransactionSuccess('Transacción agregada exitosamente'));
        add(const LoadTransactions());
      },
    );
  }

  Future<void> _onUpdateTransaction(UpdateTransaction event, Emitter<TransactionState> emit) async {
    final result = await _updateTransaction(event.transaction);
    result.fold(
      (failure) => emit(TransactionError('Error al actualizar transacción')),
      (_) {
        emit(const TransactionSuccess('Transacción actualizada exitosamente'));
        add(const LoadTransactions());
      },
    );
  }

  Future<void> _onDeleteTransaction(DeleteTransaction event, Emitter<TransactionState> emit) async {
    final result = await _deleteTransaction(event.id);
    result.fold(
      (failure) => emit(TransactionError('Error al eliminar transacción')),
      (_) {
        emit(const TransactionSuccess('Transacción eliminada exitosamente'));
        add(const LoadTransactions());
      },
    );
  }

  Future<void> _onFilterTransactionsByCategory(FilterTransactionsByCategory event, Emitter<TransactionState> emit) async {
    final currentState = state;
    if (currentState is TransactionLoaded) {
      final result = await _getTransactionsByCategory(event.categoryId);
      result.fold(
        (failure) => emit(TransactionError('Error al filtrar transacciones')),
        (filteredTransactions) {
          emit(currentState.copyWith(
            filteredTransactions: filteredTransactions,
          ));
        },
      );
    }
  }

  Future<void> _onFilterTransactionsByType(FilterTransactionsByType event, Emitter<TransactionState> emit) async {
    final currentState = state;
    if (currentState is TransactionLoaded) {
      final result = await _getTransactionsByType(event.type);
      result.fold(
        (failure) => emit(TransactionError('Error al filtrar transacciones')),
        (filteredTransactions) {
          emit(currentState.copyWith(
            filteredTransactions: filteredTransactions,
          ));
        },
      );
    }
  }

  Future<void> _onFilterTransactionsByDateRange(FilterTransactionsByDateRange event, Emitter<TransactionState> emit) async {
    final currentState = state;
    if (currentState is TransactionLoaded) {
      final result = await _getTransactionsByDateRange(
        start: event.start,
        end: event.end,
      );
      result.fold(
        (failure) => emit(TransactionError('Error al filtrar transacciones')),
        (filteredTransactions) {
          emit(currentState.copyWith(
            filteredTransactions: filteredTransactions,
          ));
        },
      );
    }
  }

  Future<void> _onClearFilters(ClearFilters event, Emitter<TransactionState> emit) async {
    final currentState = state;
    if (currentState is TransactionLoaded) {
      emit(currentState.copyWith(
        filteredTransactions: currentState.transactions,
      ));
    }
  }

  Future<void> _onValidateAndAddTransaction(ValidateAndAddTransaction event, Emitter<TransactionState> emit) async {
    final result = await _addTransaction(event.transaction);
    
    if (result.isLeft()) {
      emit(TransactionError('Error al validar la transacción'));
      return;
    }
    
    final validationResult = result.getOrElse(() => throw Exception('Unexpected error'));
    
    if (validationResult.isValid) {
      // Si es válida, guardarla directamente
      final saveResult = await _saveTransactionDirectly(validationResult.transaction);
      if (saveResult) {
        // Emitir éxito primero
        emit(const TransactionSuccess('Transacción agregada exitosamente'));
        // Luego recargar las transacciones automáticamente
        add(const LoadTransactions());
      } else {
        emit(TransactionError('Error al guardar la transacción'));
      }
    } else {
      // Si requiere validación, mostrar alerta
      emit(TransactionValidationRequired(validationResult));
    }
  }

  Future<void> _onConfirmTransactionWithAlert(ConfirmTransactionWithAlert event, Emitter<TransactionState> emit) async {
    // Guardar la transacción después de confirmar con alerta
    final saveResult = await _saveTransactionDirectly(event.transaction);
    if (saveResult) {
      // Emitir éxito primero
      emit(const TransactionSuccess('Transacción agregada exitosamente'));
      // Luego recargar las transacciones automáticamente
      add(const LoadTransactions());
    } else {
      emit(TransactionError('Error al guardar la transacción'));
    }
  }

  Future<bool> _saveTransactionDirectly(Transaction transaction) async {
    // Guardar la transacción y devolver si fue exitoso
    final result = await _addTransaction.saveTransaction(transaction);
    final success = result.fold(
      (failure) {
        return false; // Error al guardar
      },
      (_) {
        return true; // Guardado exitosamente
      },
    );
    
    // Pequeño delay para asegurar que Hive complete la escritura
    if (success) {
      await Future.delayed(const Duration(milliseconds: 100));
    }
    
    return success;
  }
}
