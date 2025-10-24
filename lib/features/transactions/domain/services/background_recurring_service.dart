import 'dart:async';
import 'package:injectable/injectable.dart';
import 'recurring_transaction_executor.dart';

/// Servicio de fondo para ejecutar transacciones recurrentes
@LazySingleton()
class BackgroundRecurringService {
  final RecurringTransactionExecutor _executor;
  Timer? _timer;

  BackgroundRecurringService(this._executor);

  /// Inicia el servicio de fondo
  void start() {
    // Ejecutar inmediatamente al iniciar
    _executeRecurringTransactions();
    
    // Configurar timer para ejecutar cada hora
    _timer = Timer.periodic(const Duration(hours: 1), (_) {
      _executeRecurringTransactions();
    });
  }

  /// Detiene el servicio de fondo
  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  /// Ejecuta las transacciones recurrentes
  Future<void> _executeRecurringTransactions() async {
    try {
      await _executor.executeRecurringTransactions();
    } catch (e) {
      print('Error ejecutando transacciones recurrentes: $e');
    }
  }

  /// Ejecuta manualmente las transacciones recurrentes (para testing o ejecución inmediata)
  Future<void> executeNow() async {
    await _executeRecurringTransactions();
  }
}
