import 'package:injectable/injectable.dart';
import '../../features/transactions/domain/entities/transaction.dart';
import '../../features/transactions/domain/repositories/transaction_repository.dart';

@singleton
class BalanceValidator {
  final TransactionRepository _transactionRepository;

  BalanceValidator(this._transactionRepository);

  /// Valida si el usuario tiene suficiente balance para realizar un gasto
  Future<BalanceValidationResult> validateExpense(Transaction expense) async {
    if (expense.type != TransactionType.expense) {
      return BalanceValidationResult.valid();
    }

    final balanceResult = await _transactionRepository.getTotalByType(
      TransactionType.income,
    );
    
    final expensesResult = await _transactionRepository.getTotalByType(
      TransactionType.expense,
    );

    return balanceResult.fold(
      (failure) => BalanceValidationResult.error('Error al calcular el balance'),
      (totalIncome) => expensesResult.fold(
        (failure) => BalanceValidationResult.error('Error al calcular gastos'),
        (totalExpenses) {
          final currentBalance = totalIncome - totalExpenses;
          final newBalance = currentBalance - expense.amount;

          if (newBalance < 0) {
            return BalanceValidationResult.insufficientFunds(
              currentBalance: currentBalance,
              requestedAmount: expense.amount,
              shortfall: newBalance.abs(),
            );
          } else if (newBalance == 0) {
            // Balance exacto en 0 - advertencia pero permite el gasto
            return BalanceValidationResult.lowBalance(
              currentBalance: currentBalance,
              requestedAmount: expense.amount,
              newBalance: newBalance,
            );
          } else if (newBalance < 100) { // Alert si quedan menos de 100 soles
            return BalanceValidationResult.lowBalance(
              currentBalance: currentBalance,
              requestedAmount: expense.amount,
              newBalance: newBalance,
            );
          }

          return BalanceValidationResult.valid();
        },
      ),
    );
  }

  /// Obtiene el balance actual del usuario
  Future<double> getCurrentBalance() async {
    final incomeResult = await _transactionRepository.getTotalByType(
      TransactionType.income,
    );
    
    final expensesResult = await _transactionRepository.getTotalByType(
      TransactionType.expense,
    );

    return incomeResult.fold(
      (failure) => 0.0,
      (totalIncome) => expensesResult.fold(
        (failure) => 0.0,
        (totalExpenses) => totalIncome - totalExpenses,
      ),
    );
  }
}

class BalanceValidationResult {
  final bool isValid;
  final String? message;
  final BalanceAlertType? alertType;
  final double? currentBalance;
  final double? requestedAmount;
  final double? shortfall;
  final double? newBalance;

  const BalanceValidationResult({
    required this.isValid,
    this.message,
    this.alertType,
    this.currentBalance,
    this.requestedAmount,
    this.shortfall,
    this.newBalance,
  });

  factory BalanceValidationResult.valid() {
    return const BalanceValidationResult(isValid: true);
  }

  factory BalanceValidationResult.insufficientFunds({
    required double currentBalance,
    required double requestedAmount,
    required double shortfall,
  }) {
    return BalanceValidationResult(
      isValid: false,
      message: 'No tienes fondos suficientes para este gasto',
      alertType: BalanceAlertType.insufficientFunds,
      currentBalance: currentBalance,
      requestedAmount: requestedAmount,
      shortfall: shortfall,
    );
  }

  factory BalanceValidationResult.lowBalance({
    required double currentBalance,
    required double requestedAmount,
    required double newBalance,
  }) {
    return BalanceValidationResult(
      isValid: true,
      message: 'Tu balance será muy bajo después de este gasto',
      alertType: BalanceAlertType.lowBalance,
      currentBalance: currentBalance,
      requestedAmount: requestedAmount,
      newBalance: newBalance,
    );
  }

  factory BalanceValidationResult.error(String message) {
    return BalanceValidationResult(
      isValid: false,
      message: message,
      alertType: BalanceAlertType.error,
    );
  }
}

enum BalanceAlertType {
  insufficientFunds,
  lowBalance,
  error,
}
