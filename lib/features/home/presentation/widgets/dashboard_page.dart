import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../transactions/presentation/bloc/transaction_bloc.dart';
import '../../../transactions/presentation/bloc/transaction_event.dart';
import '../../../transactions/presentation/bloc/transaction_state.dart';
import '../../../transactions/domain/entities/transaction.dart';
import '../../../settings/presentation/bloc/settings_bloc.dart';
import '../../../settings/presentation/bloc/settings_event.dart';
import '../../../settings/presentation/bloc/settings_state.dart';
import '../../../settings/domain/entities/financial_settings.dart';
import '../../../cards/presentation/cubit/card_cubit.dart';
import '../../../../core/router/app_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/di/injection.dart';
import '../../../transactions/domain/services/background_recurring_service.dart';
import '../../../../shared/widgets/app_logo.dart';
import '../../../../shared/widgets/custom_button.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {

  @override
  void initState() {
    super.initState();
    // Cargar datos
    final transactionState = context.read<TransactionBloc>().state;
    if (transactionState is TransactionInitial) {
      context.read<TransactionBloc>().add(const LoadTransactions());
    }
    
    final settingsState = context.read<SettingsBloc>().state;
    if (settingsState is SettingsInitial) {
      context.read<SettingsBloc>().add(LoadSettings());
    }
    
    // Cargar tarjetas
    context.read<CardCubit>().loadCards();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: RefreshIndicator(
        onRefresh: () async {
          context.read<TransactionBloc>().add(const LoadTransactions());
          context.read<SettingsBloc>().add(LoadSettings());
          context.read<CardCubit>().loadCards();
          await Future.delayed(const Duration(milliseconds: 500));
        },
        child: CustomScrollView(
          slivers: [
            // AppBar con gradiente mejorado
            SliverAppBar(
              expandedHeight: 160,
              floating: false,
              pinned: true,
              backgroundColor: Theme.of(context).brightness == Brightness.dark
                  ? const Color(0xFF1F2937)
                  : const Color(0xFFE5E7EB),
              flexibleSpace: FlexibleSpaceBar(
                title: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const AppLogoSmall(),
                    const SizedBox(width: 12),
                    Text(
                      'Waaa! Finanzas',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                        color: Theme.of(context).brightness == Brightness.dark
                            ? Colors.white
                            : const Color(0xFF1F2937),
                        shadows: Theme.of(context).brightness == Brightness.dark
                            ? [
                                const Shadow(
                                  offset: Offset(1, 1),
                                  blurRadius: 3,
                                  color: Colors.black26,
                                ),
                              ]
                            : [
                                const Shadow(
                                  offset: Offset(1, 1),
                                  blurRadius: 2,
                                  color: Colors.white70,
                                ),
                              ],
                      ),
                    ),
                  ],
                ),
                background: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: Theme.of(context).brightness == Brightness.dark
                          ? [
                              const Color(0xFF1F2937), // Gris oscuro
                              const Color(0xFF374151), // Gris medio
                            ]
                          : [
                              const Color(0xFFE5E7EB), // Gris más oscuro para mejor contraste
                              const Color(0xFFD1D5DB), // Gris medio para mejor contraste
                            ],
                      stops: const [0.0, 1.0],
                    ),
                  ),
                  child: Stack(
                    children: [
                      // Patrón de fondo sutil
                      Positioned(
                        top: -50,
                        right: -50,
                        child: Container(
                          width: 200,
                          height: 200,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Theme.of(context).brightness == Brightness.dark
                                ? Colors.white.withOpacity(0.05)
                                : Colors.white.withOpacity(0.1),
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: -80,
                        left: -80,
                        child: Container(
                          width: 160,
                          height: 160,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Theme.of(context).brightness == Brightness.dark
                                ? Colors.white.withOpacity(0.02)
                                : Colors.white.withOpacity(0.05),
                          ),
                        ),
                      ),
                      // Contenido principal
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.only(top: 40),
                          child: Column(
                            children: [
                              Icon(
                                Icons.account_balance_wallet,
                                size: 40,
                                color: Colors.white,
                              ),
                              SizedBox(height: 8),
                              Text(
                                'Tu Panel Financiero',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.white70,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Contenido
            SliverToBoxAdapter(
              child: BlocBuilder<TransactionBloc, TransactionState>(
                builder: (context, transactionState) {
                  return BlocBuilder<SettingsBloc, SettingsState>(
                    builder: (context, settingsState) {
                      if (transactionState is TransactionLoading ||
                          settingsState is SettingsLoading) {
                        return const Center(
                          child: Padding(
                            padding: EdgeInsets.all(32.0),
                            child: CircularProgressIndicator(),
                          ),
                        );
                      }

                      final transactions = transactionState is TransactionLoaded
                          ? transactionState.transactions
                          : <Transaction>[];

                      final settings = settingsState is SettingsLoaded
                          ? settingsState.settings
                          : null;

                      return Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Balance Total
                            _buildBalanceCard(context, transactions, settings),
                            const SizedBox(height: 16),

                            // Resumen del Mes
                            _buildMonthlySummaryCard(context, transactions, settings),
                            const SizedBox(height: 16),

                            // Estado del Presupuesto
                            if (settings != null && settings.monthlyBudget > 0)
                              _buildBudgetStatusCard(context, transactions, settings),
                            if (settings != null && settings.monthlyBudget > 0)
                              const SizedBox(height: 16),

                            // Resumen de Tarjetas
                            _buildCardsSummary(context),
                            const SizedBox(height: 16),

                            // Acciones Rápidas
                            _buildQuickActions(context),
                            const SizedBox(height: 16),

                            // Transacciones Recurrentes
                            _buildRecurringTransactionsSummary(context, transactions),
                            const SizedBox(height: 16),

                            // Últimas Transacciones
                            _buildRecentTransactions(context, transactions),
                            const SizedBox(height: 16),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }


  Widget _buildBalanceCard(
    BuildContext context,
    List<Transaction> transactions,
    FinancialSettings? settings,
  ) {
    // Usar los valores del TransactionBloc que ya excluyen transacciones recurrentes
    return BlocBuilder<TransactionBloc, TransactionState>(
      builder: (context, transactionState) {
        double totalIncome = 0.0;
        double totalExpense = 0.0;
        
        if (transactionState is TransactionLoaded) {
          totalIncome = transactionState.totalIncome;
          totalExpense = transactionState.totalExpense;
        }

        final balance = totalIncome - totalExpense;
        final currencySymbol = settings?.currencySymbol ?? '\$';

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Theme.of(context).primaryColor.withOpacity(0.8),
              Theme.of(context).primaryColor,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.account_balance_wallet,
                  color: Colors.white.withOpacity(0.8),
                  size: 28,
                ),
                const SizedBox(width: 12),
                Text(
                  'Balance Total',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.9),
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              '$currencySymbol${balance.toStringAsFixed(2)}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 36,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Divider(color: Colors.white.withOpacity(0.3)),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Ingresos',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.8),
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$currencySymbol${totalIncome.toStringAsFixed(2)}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Gastos',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.8),
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$currencySymbol${totalExpense.toStringAsFixed(2)}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
      },
    );
  }


  Widget _buildMonthlySummaryCard(
    BuildContext context,
    List<Transaction> transactions,
    FinancialSettings? settings,
  ) {
    final now = DateTime.now();
    final firstDayOfMonth = DateTime(now.year, now.month, 1);
    final lastDayOfMonth = DateTime(now.year, now.month + 1, 0);

    final monthlyTransactions = transactions.where((t) {
      return t.date.isAfter(firstDayOfMonth.subtract(const Duration(days: 1))) &&
          t.date.isBefore(lastDayOfMonth.add(const Duration(days: 1)));
    }).toList();

    final monthlyIncome = monthlyTransactions
        .where((t) => t.type == TransactionType.income)
        .fold<double>(0, (sum, t) => sum + t.amount);

    final monthlyExpense = monthlyTransactions
        .where((t) => t.type == TransactionType.expense)
        .fold<double>(0, (sum, t) => sum + t.amount);

    final currencySymbol = settings?.currencySymbol ?? '\$';
    final monthName = DateFormat('MMMM yyyy', 'es_ES').format(now);

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.calendar_month, 
                      color: Theme.of(context).brightness == Brightness.dark 
                          ? Colors.blue[300] 
                          : Colors.blue,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Resumen de ${monthName.substring(0, 1).toUpperCase()}${monthName.substring(1)}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildSummaryItem(
                    context,
                    'Ingresos',
                    '$currencySymbol${monthlyIncome.toStringAsFixed(2)}',
                    Icons.arrow_upward,
                    Colors.green,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildSummaryItem(
                    context,
                    'Gastos',
                    '$currencySymbol${monthlyExpense.toStringAsFixed(2)}',
                    Icons.arrow_downward,
                    Colors.red,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(context).brightness == Brightness.dark
                    ? Colors.grey[800]
                    : Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Balance del Mes',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    '$currencySymbol${(monthlyIncome - monthlyExpense).toStringAsFixed(2)}',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: (monthlyIncome - monthlyExpense) >= 0
                          ? Colors.green
                          : Colors.red,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryItem(
    BuildContext context,
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context).brightness == Brightness.dark
                      ? Colors.grey[400]
                      : Colors.grey[600],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBudgetStatusCard(
    BuildContext context,
    List<Transaction> transactions,
    FinancialSettings settings,
  ) {
    final now = DateTime.now();
    final firstDayOfMonth = DateTime(now.year, now.month, 1);
    final lastDayOfMonth = DateTime(now.year, now.month + 1, 0);

    final monthlyExpense = transactions.where((t) {
      return t.type == TransactionType.expense &&
          t.date.isAfter(firstDayOfMonth.subtract(const Duration(days: 1))) &&
          t.date.isBefore(lastDayOfMonth.add(const Duration(days: 1)));
    }).fold<double>(0, (sum, t) => sum + t.amount);

    final budgetStatus = settings.getBudgetStatus(monthlyExpense);
    final percentage = settings.getExpensePercentage(monthlyExpense);
    final remaining = settings.getRemainingBudget(monthlyExpense);

    Color statusColor;
    String statusText;
    IconData statusIcon;

    switch (budgetStatus) {
      case BudgetStatus.good:
        statusColor = Colors.green;
        statusText = 'Bueno';
        statusIcon = Icons.check_circle;
        break;
      case BudgetStatus.warning:
        statusColor = Colors.orange;
        statusText = '¡Atención!';
        statusIcon = Icons.warning;
        break;
      case BudgetStatus.critical:
        statusColor = Colors.red;
        statusText = '¡Crítico!';
        statusIcon = Icons.error;
        break;
      case BudgetStatus.noBudget:
        statusColor = Colors.grey;
        statusText = 'Sin límite';
        statusIcon = Icons.info;
        break;
    }

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.account_balance_wallet, color: statusColor),
                    const SizedBox(width: 8),
                    const Text(
                      'Estado del Presupuesto',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(statusIcon, size: 14, color: statusColor),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            statusText,
                            style: TextStyle(
                              color: statusColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 11,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: percentage / 100,
                minHeight: 12,
                backgroundColor: Colors.grey[200],
                valueColor: AlwaysStoppedAnimation<Color>(statusColor),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Gastado: ${settings.currencySymbol}${monthlyExpense.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontSize: 14,
                    color: Theme.of(context).brightness == Brightness.dark
                      ? Colors.grey[400]
                      : Colors.grey[600],
                  ),
                ),
                Text(
                  '${percentage.toStringAsFixed(1)}%',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: statusColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Presupuesto: ${settings.currencySymbol}${settings.monthlyBudget.toStringAsFixed(2)}',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
            if (remaining > 0)
              Text(
                'Disponible: ${settings.currencySymbol}${remaining.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
            if (remaining <= 0)
              Text(
                'Excedido por: ${settings.currencySymbol}${(-remaining).toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.red,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCardsSummary(BuildContext context) {
    return BlocBuilder<CardCubit, CardState>(
      builder: (context, cardState) {
        double totalBalance = 0.0;
        double totalAvailableCredit = 0.0;
        int totalCards = 0;

        if (cardState is CardLoaded) {
          totalBalance = cardState.totalBalance;
          totalAvailableCredit = cardState.totalAvailableCredit;
          totalCards = cardState.cards.length;
        }

        // Obtener el símbolo de moneda de las configuraciones
        return BlocBuilder<SettingsBloc, SettingsState>(
          builder: (context, settingsState) {
            String currencySymbol = '\$';
            if (settingsState is SettingsLoaded) {
              currencySymbol = settingsState.settings.currencySymbol;
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Resumen de tarjetas
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.credit_card, 
                                  color: Theme.of(context).brightness == Brightness.dark
                                      ? Colors.purple[300]
                                      : Colors.purple,
                                ),
                                const SizedBox(width: 8),
                                const Text(
                                  'Mis Tarjetas',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            TextButton(
                              onPressed: () => context.push('/cards'),
                              child: const Text(
                                'Ver todas',
                                style: TextStyle(
                                  color: Colors.purple,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: _buildCardSummaryItem(
                                context,
                                'Saldo Total',
                                '$currencySymbol${totalBalance.toStringAsFixed(2)}',
                                Icons.account_balance_wallet,
                                Colors.blue,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: _buildCardSummaryItem(
                                context,
                                'Crédito Disponible',
                                '$currencySymbol${totalAvailableCredit.toStringAsFixed(2)}',
                                Icons.credit_card,
                                Colors.green,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Theme.of(context).brightness == Brightness.dark
                                ? Colors.purple.withOpacity(0.2)
                                : Colors.purple.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Total de tarjetas: $totalCards',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              PrimaryButton(
                                text: 'Agregar',
                                onPressed: () => context.push('/add-card'),
                                icon: Icons.add,
                                backgroundColor: Colors.purple,
                                width: 120,
                                height: 40,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildCardSummaryItem(
    BuildContext context,
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context).brightness == Brightness.dark
                      ? Colors.grey[400]
                      : Colors.grey[600],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Acciones Rápidas',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildActionButton(
                context,
                'Nuevo Gasto',
                Icons.remove_circle,
                Colors.red,
                () => context.push(AppRouter.addTransaction, extra: TransactionType.expense),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildActionButton(
                context,
                'Nuevo Ingreso',
                Icons.add_circle,
                Colors.green,
                () => context.push(AppRouter.addTransaction, extra: TransactionType.income),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildActionButton(
                context,
                'Mis Tarjetas',
                Icons.credit_card,
                Colors.purple,
                () => context.push(AppRouter.cards),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildActionButton(
                context,
                'Recurrentes',
                Icons.repeat,
                Colors.orange,
                () => context.push(AppRouter.recurringTransactions),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildActionButton(
                context,
                'Reportes',
                Icons.analytics,
                Colors.blue,
                () => context.push(AppRouter.reports),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildActionButton(
                context,
                'Pendientes',
                Icons.pending_actions,
                Colors.amber,
                () => context.push(AppRouter.pendingTransactions),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildActionButton(
                context,
                'Perfil',
                Icons.person,
                Colors.grey,
                () => context.push(AppRouter.profile),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildActionButton(
                context,
                'Ejecutar Recurrentes',
                Icons.play_arrow,
                Colors.teal,
                () async {
                  try {
                    final backgroundService = getIt<BackgroundRecurringService>();
                    await backgroundService.executeNow();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Transacciones recurrentes ejecutadas'),
                        backgroundColor: Colors.green,
                      ),
                    );
                    // Recargar transacciones para mostrar los cambios
                    context.read<TransactionBloc>().add(const LoadTransactions());
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Error: $e'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionButton(
    BuildContext context,
    String label,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }



  Widget _buildRecurringTransactionsSummary(
    BuildContext context,
    List<Transaction> transactions,
  ) {
    final recurringTransactions = transactions.where((t) => t.isRecurring).toList();
    final activeRecurring = recurringTransactions.where((t) => t.isActive).toList();
    
    final monthlyRecurringIncome = activeRecurring
        .where((t) => t.type == TransactionType.income && t.recurringPattern == RecurringPattern.monthly)
        .fold<double>(0, (sum, t) => sum + t.amount);
    
    final monthlyRecurringExpenses = activeRecurring
        .where((t) => t.type == TransactionType.expense && t.recurringPattern == RecurringPattern.monthly)
        .fold<double>(0, (sum, t) => sum + t.amount);

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.repeat, color: Colors.orange),
                    const SizedBox(width: 8),
                    const Text(
                      'Transacciones Recurrentes',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                Flexible(
                  child: TextButton(
                    onPressed: () => context.push(AppRouter.recurringTransactions),
                    child: const Text(
                      'Gestionar',
                      style: TextStyle(
                        color: Colors.orange,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildRecurringSummaryItem(
                    context,
                    'Ingresos Fijos',
                    '\$${monthlyRecurringIncome.toStringAsFixed(2)}',
                    Icons.arrow_upward,
                    Colors.green,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildRecurringSummaryItem(
                    context,
                    'Gastos Fijos',
                    '\$${monthlyRecurringExpenses.toStringAsFixed(2)}',
                    Icons.arrow_downward,
                    Colors.red,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      'Activas: ${activeRecurring.length} de ${recurringTransactions.length}',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: () => context.push(AppRouter.addRecurringTransaction),
                    icon: const Icon(Icons.add, size: 16),
                    label: const Text('Agregar'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecurringSummaryItem(
    BuildContext context,
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context).brightness == Brightness.dark
                      ? Colors.grey[400]
                      : Colors.grey[600],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentTransactions(
    BuildContext context,
    List<Transaction> transactions,
  ) {
    final recentTransactions = transactions.take(5).toList();

    if (recentTransactions.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Transacciones Recientes',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).brightness == Brightness.dark
                    ? Colors.white
                    : const Color(0xFF1F2937),
              ),
            ),
            TextButton(
              onPressed: () {
                // Cambiar al tab de transacciones
              },
              child: const Text(
                'Ver todas',
                style: TextStyle(
                  color: Color(0xFF3B82F6),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          decoration: BoxDecoration(
            color: Theme.of(context).brightness == Brightness.dark
                ? const Color(0xFF374151)
                : Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Theme.of(context).brightness == Brightness.dark
                    ? Colors.black.withOpacity(0.3)
                    : Colors.grey.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: recentTransactions.length,
            separatorBuilder: (context, index) => Divider(
              height: 1,
              color: Theme.of(context).brightness == Brightness.dark
                  ? Colors.grey.withOpacity(0.3)
                  : Colors.grey.withOpacity(0.1),
              indent: 72,
            ),
            itemBuilder: (context, index) {
              final transaction = recentTransactions[index];
              final isExpense = transaction.type == TransactionType.expense;

              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Icono circular mejorado
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: isExpense
                            ? Colors.red.withOpacity(0.1)
                            : Colors.green.withOpacity(0.1),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isExpense
                              ? Colors.red.withOpacity(0.2)
                              : Colors.green.withOpacity(0.2),
                          width: 1,
                        ),
                      ),
                      child: Icon(
                        isExpense ? Icons.remove : Icons.add,
                        color: isExpense ? Colors.red : Colors.green,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 16),
                    
                    // Información de la transacción
                    Flexible(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            transaction.description,
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                              color: Theme.of(context).brightness == Brightness.dark
                                  ? Colors.white
                                  : const Color(0xFF1F2937),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            DateFormat('dd MMM yyyy', 'es_ES').format(transaction.date),
                            style: TextStyle(
                              fontSize: 14,
                              color: Theme.of(context).brightness == Brightness.dark
                      ? Colors.grey[400]
                      : Colors.grey[600],
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            transaction.paymentMethod?.paymentMethodString ?? 'Efectivo',
                            style: TextStyle(
                              fontSize: 12,
                              color: Theme.of(context).brightness == Brightness.dark
                                  ? Colors.grey[400]
                                  : Colors.grey[500],
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    // Monto mejorado
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: isExpense
                            ? Colors.red.withOpacity(0.1)
                            : Colors.green.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '${isExpense ? '-' : '+'} \$${transaction.amount.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: isExpense ? Colors.red : Colors.green,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

}

