import '../entities/transaction.dart';
import '../repositories/transaction_repository.dart';
import '../../../../core/utils/balance_validator.dart';

/// Servicio para ejecutar transacciones recurrentes
class RecurringTransactionExecutor {
  final TransactionRepository _transactionRepository;
  final BalanceValidator _balanceValidator;

  RecurringTransactionExecutor(this._transactionRepository, this._balanceValidator);

  /// Ejecuta todas las transacciones recurrentes que han llegado a su fecha
  Future<void> executeRecurringTransactions() async {
    final result = await _transactionRepository.getRecurringTransactions();
    
    result.fold(
      (failure) => print('Error al cargar transacciones recurrentes: $failure'),
      (recurringTransactions) async {
        final now = DateTime.now();
        final today = DateTime(now.year, now.month, now.day);
        
        for (final recurringTransaction in recurringTransactions) {
          // Solo procesar transacciones activas
          if (!recurringTransaction.isActive || 
              recurringTransaction.recurringStatus != RecurringStatus.active) {
            continue;
          }
          
          // Verificar si es hora de ejecutar esta transacción
          if (_shouldExecuteToday(recurringTransaction, today)) {
            await _executeRecurringTransaction(recurringTransaction);
          }
        }
      },
    );
  }

  /// Verifica si una transacción recurrente debe ejecutarse hoy
  bool _shouldExecuteToday(Transaction recurringTransaction, DateTime today) {
    if (recurringTransaction.nextRecurringDate == null) return false;
    
    final nextDate = DateTime(
      recurringTransaction.nextRecurringDate!.year,
      recurringTransaction.nextRecurringDate!.month,
      recurringTransaction.nextRecurringDate!.day,
    );
    
    // Solo ejecutar si la fecha es exactamente hoy
    return nextDate.isAtSameMomentAs(today);
  }

  /// Ejecuta una transacción recurrente específica
  Future<void> _executeRecurringTransaction(Transaction recurringTransaction) async {
    if (recurringTransaction.executionMode == ExecutionMode.manual) {
      // Modo manual: pasar a estado pendiente
      await _setTransactionToPending(recurringTransaction);
    } else {
      // Modo automático: crear transacción regular
      await _createRegularTransactionFromRecurring(recurringTransaction);
    }
  }

  /// Pasa una transacción recurrente a estado pendiente
  Future<void> _setTransactionToPending(Transaction recurringTransaction) async {
    final updatedTransaction = recurringTransaction.copyWith(
      recurringStatus: RecurringStatus.pending,
      updatedAt: DateTime.now(),
    );
    
    await _transactionRepository.updateTransaction(updatedTransaction);
  }

  /// Crea una transacción regular a partir de una transacción recurrente
  Future<void> _createRegularTransactionFromRecurring(Transaction recurringTransaction) async {
    // Si es un gasto, verificar saldo suficiente
    if (recurringTransaction.type == TransactionType.expense) {
      final validationResult = await _balanceValidator.validateExpense(recurringTransaction);
      
      if (!validationResult.isValid) {
        // Saldo insuficiente - pasar a estado pendiente para revisión manual
        await _setTransactionToPendingWithInsufficientBalance(recurringTransaction);
        return;
      }
      
      // Saldo suficiente - proceder con la ejecución normal
      await _executeTransactionWithSufficientBalance(recurringTransaction);
    } else {
      // Para ingresos, no hay restricción de saldo
      await _executeTransactionWithSufficientBalance(recurringTransaction);
    }
  }

  /// Ejecuta la transacción cuando hay saldo suficiente
  Future<void> _executeTransactionWithSufficientBalance(Transaction recurringTransaction) async {
    final now = DateTime.now();
    
    // Crear transacción regular
    final regularTransaction = Transaction(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      amount: recurringTransaction.amount,
      description: recurringTransaction.description,
      categoryId: recurringTransaction.categoryId,
      type: recurringTransaction.type,
      date: now,
      createdAt: now,
      updatedAt: now,
      notes: recurringTransaction.notes,
      paymentMethod: recurringTransaction.paymentMethod,
      isRecurring: false, // Esta es una transacción regular
    );

    // Guardar la transacción regular
    await _transactionRepository.saveTransaction(regularTransaction);

    // Actualizar la transacción recurrente con la próxima fecha
    final nextDate = _calculateNextRecurringDate(recurringTransaction);
    final updatedRecurringTransaction = recurringTransaction.copyWith(
      nextRecurringDate: nextDate,
      updatedAt: now,
    );

    await _transactionRepository.updateTransaction(updatedRecurringTransaction);
  }

  /// Pasa una transacción recurrente a estado pendiente por saldo insuficiente
  Future<void> _setTransactionToPendingWithInsufficientBalance(Transaction recurringTransaction) async {
    final updatedTransaction = recurringTransaction.copyWith(
      recurringStatus: RecurringStatus.pending,
      updatedAt: DateTime.now(),
      notes: '${recurringTransaction.notes ?? ''}\n⚠️ Saldo insuficiente - requiere revisión manual'.trim(),
    );
    
    await _transactionRepository.updateTransaction(updatedTransaction);
    
    print('⚠️ Transacción recurrente pausada por saldo insuficiente: ${recurringTransaction.description}');
  }

  /// Calcula la próxima fecha de recurrencia
  DateTime _calculateNextRecurringDate(Transaction recurringTransaction) {
    if (recurringTransaction.recurringPattern == null) {
      return recurringTransaction.nextRecurringDate ?? DateTime.now();
    }

    final currentDate = recurringTransaction.nextRecurringDate ?? DateTime.now();
    
    switch (recurringTransaction.recurringPattern!) {
      case RecurringPattern.daily:
        return currentDate.add(const Duration(days: 1));
      case RecurringPattern.weekly:
        return currentDate.add(const Duration(days: 7));
      case RecurringPattern.monthly:
        return DateTime(currentDate.year, currentDate.month + 1, currentDate.day);
      case RecurringPattern.yearly:
        return DateTime(currentDate.year + 1, currentDate.month, currentDate.day);
    }
  }
}
