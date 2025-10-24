import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../bloc/transaction_bloc.dart';
import '../bloc/transaction_event.dart';
import '../bloc/transaction_state.dart';
import '../../domain/entities/transaction.dart';
import '../../../categories/domain/entities/category.dart';
import '../../../categories/presentation/bloc/category_bloc.dart';
import '../../../categories/presentation/bloc/category_event.dart';
import '../../../categories/presentation/bloc/category_state.dart';
import '../../../../shared/widgets/custom_button.dart';

class PendingTransactionsPage extends StatefulWidget {
  const PendingTransactionsPage({super.key});

  @override
  State<PendingTransactionsPage> createState() => _PendingTransactionsPageState();
}

class _PendingTransactionsPageState extends State<PendingTransactionsPage> {
  @override
  void initState() {
    super.initState();
    context.read<TransactionBloc>().add(const LoadTransactions());
    context.read<CategoryBloc>().add(const LoadCategories());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Transacciones Pendientes'),
        backgroundColor: Theme.of(context).brightness == Brightness.dark
            ? const Color(0xFF1F2937)
            : Colors.white,
        foregroundColor: Theme.of(context).brightness == Brightness.dark
            ? Colors.white
            : const Color(0xFF1F2937),
        elevation: 0,
        actions: [
          IconButton(
            onPressed: () {
              context.read<TransactionBloc>().add(const LoadTransactions());
            },
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: BlocBuilder<TransactionBloc, TransactionState>(
        builder: (context, transactionState) {
          if (transactionState is TransactionLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (transactionState is TransactionError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64,
                    color: Colors.red[300],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Error al cargar transacciones',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    transactionState.message,
                    style: Theme.of(context).textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      context.read<TransactionBloc>().add(const LoadTransactions());
                    },
                    child: const Text('Reintentar'),
                  ),
                ],
              ),
            );
          }

          final transactions = transactionState is TransactionLoaded 
              ? transactionState.transactions 
              : <Transaction>[];

          // Filtrar transacciones pendientes
          final pendingTransactions = transactions
              .where((transaction) => transaction.isPendingConfirmation)
              .toList();

          if (pendingTransactions.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.check_circle_outline,
                    size: 64,
                    color: Colors.green[300],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No hay transacciones pendientes',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Todas las transacciones recurrentes están al día',
                    style: Theme.of(context).textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          return BlocBuilder<CategoryBloc, CategoryState>(
            builder: (context, categoryState) {
              final categories = categoryState is CategoryLoaded 
                  ? categoryState.categories 
                  : <Category>[];

              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: pendingTransactions.length,
                itemBuilder: (context, index) {
                  final transaction = pendingTransactions[index];
                  final category = categories.firstWhere(
                    (cat) => cat.id == transaction.categoryId,
                    orElse: () => Category(
                      id: 'unknown',
                      name: 'Categoría desconocida',
                      icon: 'category',
                      color: 0xFF9E9E9E,
                      type: transaction.type,
                      isIncome: transaction.type == TransactionType.income,
                      isExpense: transaction.type == TransactionType.expense,
                      isDefault: false,
                      isActive: true,
                      createdAt: DateTime.now(),
                    ),
                  );

                  return _buildPendingTransactionCard(transaction, category);
                },
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildPendingTransactionCard(Transaction transaction, Category category) {
    final hasInsufficientBalance = transaction.notes?.contains('⚠️ Saldo insuficiente') ?? false;
    
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        decoration: hasInsufficientBalance 
            ? BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.red.withOpacity(0.5), width: 2),
              )
            : null,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Alerta de saldo insuficiente
              if (hasInsufficientBalance) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.red.withOpacity(0.3)),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.warning,
                        color: Colors.red[700],
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Saldo insuficiente para ejecutar esta transacción',
                          style: TextStyle(
                            color: Colors.red[700],
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],
              
              // Header con icono y estado
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: transaction.type == TransactionType.income
                        ? Colors.green.withOpacity(0.1)
                        : Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    transaction.type == TransactionType.income
                        ? Icons.trending_up
                        : Icons.trending_down,
                    color: transaction.type == TransactionType.income
                        ? Colors.green
                        : Colors.red,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        transaction.description,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            _getIconData(category.icon),
                            color: Color(category.color),
                            size: 16,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            category.name,
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.orange.withOpacity(0.3)),
                  ),
                  child: const Text(
                    'PENDIENTE',
                    style: TextStyle(
                      color: Colors.orange,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Detalles de la transacción
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Monto',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${transaction.type == TransactionType.income ? '+' : '-'} S/. ${transaction.amount.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: transaction.type == TransactionType.income
                              ? Colors.green
                              : Colors.red,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Próxima ejecución',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        DateFormat('dd/MM/yyyy').format(transaction.nextRecurringDate ?? transaction.date),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Botones de acción
            Row(
              children: [
                Expanded(
                  child: PrimaryButton(
                    text: hasInsufficientBalance ? 'Sin saldo' : 'Confirmar',
                    onPressed: hasInsufficientBalance ? null : () => _confirmTransaction(transaction),
                    icon: Icons.check,
                    backgroundColor: hasInsufficientBalance ? Colors.grey : Colors.green,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SecondaryButton(
                    text: 'Cancelar',
                    onPressed: () => _cancelTransaction(transaction),
                    icon: Icons.close,
                    backgroundColor: Colors.red,
                    textColor: Colors.white,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SecondaryButton(
                    text: 'Posponer',
                    onPressed: () => _postponeTransaction(transaction),
                    icon: Icons.schedule,
                    backgroundColor: Colors.orange,
                    textColor: Colors.white,
                  ),
                ),
              ],
            ),
          ]),
        ),
      ),
    );
  }

  void _confirmTransaction(Transaction transaction) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar Transacción'),
        content: Text(
          '¿Estás seguro de que quieres confirmar "${transaction.description}" por S/. ${transaction.amount.toStringAsFixed(2)}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              // TODO: Implementar confirmación
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Transacción confirmada exitosamente'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            child: const Text('Confirmar'),
          ),
        ],
      ),
    );
  }

  void _cancelTransaction(Transaction transaction) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancelar Transacción'),
        content: Text(
          '¿Estás seguro de que quieres cancelar "${transaction.description}" para este período?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('No'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              // TODO: Implementar cancelación
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Transacción cancelada para este período'),
                  backgroundColor: Colors.orange,
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Sí, Cancelar'),
          ),
        ],
      ),
    );
  }

  void _postponeTransaction(Transaction transaction) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Posponer Transacción'),
        content: const Text('Selecciona una nueva fecha para esta transacción:'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(context).pop();
              final DateTime? newDate = await showDatePicker(
                context: context,
                initialDate: transaction.nextRecurringDate ?? transaction.date,
                firstDate: DateTime.now(),
                lastDate: DateTime.now().add(const Duration(days: 365)),
              );
              
              if (newDate != null) {
                // TODO: Implementar posposición
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Transacción pospuesta para ${DateFormat('dd/MM/yyyy').format(newDate)}'),
                    backgroundColor: Colors.blue,
                  ),
                );
              }
            },
            child: const Text('Seleccionar Fecha'),
          ),
        ],
      ),
    );
  }

  IconData _getIconData(String iconName) {
    switch (iconName) {
      case 'attach_money':
        return Icons.attach_money;
      case 'trending_up':
        return Icons.trending_up;
      case 'card_giftcard':
        return Icons.card_giftcard;
      case 'fastfood':
        return Icons.fastfood;
      case 'directions_bus':
        return Icons.directions_bus;
      case 'home':
        return Icons.home;
      case 'movie':
        return Icons.movie;
      case 'local_hospital':
        return Icons.local_hospital;
      case 'school':
        return Icons.school;
      case 'shopping_cart':
        return Icons.shopping_cart;
      case 'work':
        return Icons.work;
      case 'restaurant':
        return Icons.restaurant;
      case 'sports':
        return Icons.sports;
      case 'car_rental':
        return Icons.car_rental;
      case 'flight':
        return Icons.flight;
      case 'hotel':
        return Icons.hotel;
      case 'phone':
        return Icons.phone;
      case 'wifi':
        return Icons.wifi;
      case 'electric_bolt':
        return Icons.electric_bolt;
      case 'water_drop':
        return Icons.water_drop;
      case 'casino':
        return Icons.casino;
      case 'sell':
        return Icons.sell;
      case 'money_off':
        return Icons.money_off;
      case 'directions_car':
        return Icons.directions_car;
      case 'build':
        return Icons.build;
      case 'more_horiz':
        return Icons.more_horiz;
      case 'checkroom':
        return Icons.checkroom;
      case 'laptop':
        return Icons.laptop;
      case 'business':
        return Icons.business;
      default:
        return Icons.category;
    }
  }
}
