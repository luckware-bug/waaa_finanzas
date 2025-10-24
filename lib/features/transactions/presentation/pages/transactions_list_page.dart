import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../domain/entities/transaction.dart';
import '../bloc/transaction_bloc.dart';
import '../bloc/transaction_event.dart';
import '../bloc/transaction_state.dart';
import '../widgets/transaction_item.dart';
import '../../../../shared/widgets/balance_awareness_card.dart';
import '../../../../core/router/app_router.dart';

class TransactionsListPage extends StatefulWidget {
  const TransactionsListPage({super.key});

  @override
  State<TransactionsListPage> createState() => _TransactionsListPageState();
}

class _TransactionsListPageState extends State<TransactionsListPage> {
  @override
  void initState() {
    super.initState();
    // Cargar transacciones solo si el estado es inicial
    // Si ya están cargadas (por el singleton), no hacer nada
    final currentState = context.read<TransactionBloc>().state;
    if (currentState is TransactionInitial) {
      context.read<TransactionBloc>().add(const LoadTransactions());
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Transacciones',
          style: TextStyle(
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.white
                : const Color(0xFF1F2937),
          ),
        ),
        backgroundColor: Theme.of(context).brightness == Brightness.dark
            ? const Color(0xFF1F2937)
            : Colors.white,
        foregroundColor: Theme.of(context).brightness == Brightness.dark
            ? Colors.white
            : const Color(0xFF1F2937),
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(
              Icons.filter_list,
              color: Theme.of(context).brightness == Brightness.dark
                  ? Colors.white
                  : const Color(0xFF1F2937),
            ),
            onPressed: () {
              _showFilterDialog(context);
            },
          ),
          IconButton(
            icon: Icon(
              Icons.add,
              color: Theme.of(context).brightness == Brightness.dark
                  ? Colors.white
                  : const Color(0xFF1F2937),
            ),
            onPressed: () {
              context.push(AppRouter.addTransaction);
            },
          ),
        ],
      ),
      body: BlocConsumer<TransactionBloc, TransactionState>(
        listener: (context, state) {
          if (state is TransactionError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is TransactionLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is TransactionLoaded) {
            if (state.transactions.isEmpty) {
              return RefreshIndicator(
                onRefresh: () async {
                  context.read<TransactionBloc>().add(const LoadTransactions());
                  await Future.delayed(const Duration(milliseconds: 500));
                },
                child: CustomScrollView(
                  slivers: [
                    SliverFillRemaining(
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.receipt_long,
                              size: 80,
                              color: Theme.of(context).brightness == Brightness.dark
                                  ? Colors.grey[400]
                                  : Colors.grey,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No tienes transacciones registradas',
                              style: TextStyle(
                                fontSize: 18,
                                color: Theme.of(context).brightness == Brightness.dark
                                    ? Colors.grey[300]
                                    : Colors.grey[600],
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Agrega tu primera transacción',
                              style: TextStyle(
                                fontSize: 14,
                                color: Theme.of(context).brightness == Brightness.dark
                                    ? Colors.grey[400]
                                    : Colors.grey[500],
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '👆 Desliza hacia abajo para actualizar',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.orange[400],
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }

            return RefreshIndicator(
              onRefresh: () async {
                // Recargar transacciones cuando el usuario desliza hacia abajo
                context.read<TransactionBloc>().add(const LoadTransactions());
                // Esperar un momento para que el indicador se muestre
                await Future.delayed(const Duration(milliseconds: 500));
              },
              child: Column(
                children: [
                  // Tarjeta de conciencia del balance
                  BalanceAwarenessCard(
                    currentBalance: state.balance,
                    monthlyIncome: state.totalIncome,
                    monthlyExpenses: state.totalExpense,
                    onTap: () {
                      // Mostrar más detalles del balance
                      _showBalanceDetails(context, state);
                    },
                  ),
                  
                  // Lista de transacciones
                  Expanded(
                    child: ListView.builder(
                      itemCount: state.filteredTransactions.length,
                      itemBuilder: (context, index) {
                        final transaction = state.filteredTransactions[index];
                        return TransactionItem(
                          transaction: transaction,
                          onTap: () {
                            // TODO: Navegar a detalles de transacción
                          },
                          onEdit: () {
                            context.push(AppRouter.editTransaction, extra: transaction);
                          },
                          onDelete: () {
                            _showDeleteDialog(context, transaction.id);
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          }

          return const Center(
            child: Text('Error al cargar transacciones'),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          context.push(AppRouter.addTransaction);
        },
        heroTag: 'transactions_fab',
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showFilterDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Filtrar Transacciones'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.trending_up),
              title: const Text('Solo Ingresos'),
              onTap: () {
                context.read<TransactionBloc>().add(
                  const FilterTransactionsByType(TransactionType.income),
                );
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.trending_down),
              title: const Text('Solo Gastos'),
              onTap: () {
                context.read<TransactionBloc>().add(
                  const FilterTransactionsByType(TransactionType.expense),
                );
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.clear),
              title: const Text('Limpiar Filtros'),
              onTap: () {
                context.read<TransactionBloc>().add(const ClearFilters());
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showBalanceDetails(BuildContext context, TransactionLoaded state) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.account_balance_wallet, color: Colors.blue),
            SizedBox(width: 8),
            Text('Detalles del Balance'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildBalanceDetailItem('Balance Actual', state.balance),
            _buildBalanceDetailItem('Total Ingresos', state.totalIncome, isIncome: true),
            _buildBalanceDetailItem('Total Gastos', state.totalExpense, isIncome: false),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Row(
                children: [
                  Icon(Icons.lightbulb_outline, color: Colors.amber, size: 20),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '💡 Consejo: Mantén un balance positivo para tener tranquilidad financiera.',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  Widget _buildBalanceDetailItem(String label, double amount, {bool isIncome = false}) {
    Color color = Colors.grey;
    IconData icon = Icons.account_balance_wallet;
    
    if (label == 'Balance Actual') {
      color = amount >= 0 ? Colors.green : Colors.red;
      icon = amount >= 0 ? Icons.trending_up : Icons.trending_down;
    } else if (isIncome) {
      color = Colors.green;
      icon = Icons.arrow_upward;
    } else {
      color = Colors.red;
      icon = Icons.arrow_downward;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 16),
              const SizedBox(width: 8),
              Text(label),
            ],
          ),
          Text(
            'S/. ${amount.toStringAsFixed(2)}',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  void _showDeleteDialog(BuildContext context, String transactionId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar Transacción'),
        content: const Text('¿Estás seguro de que quieres eliminar esta transacción?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              context.read<TransactionBloc>().add(DeleteTransaction(transactionId));
              Navigator.pop(context);
            },
            child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
