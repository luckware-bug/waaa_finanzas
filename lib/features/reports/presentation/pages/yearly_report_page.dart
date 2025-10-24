import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../transactions/presentation/bloc/transaction_bloc.dart';
import '../../../transactions/presentation/bloc/transaction_event.dart';
import '../../../transactions/presentation/bloc/transaction_state.dart';
import '../../../transactions/domain/entities/transaction.dart';
import 'package:fl_chart/fl_chart.dart';

class YearlyReportPage extends StatefulWidget {
  const YearlyReportPage({super.key});

  @override
  State<YearlyReportPage> createState() => _YearlyReportPageState();
}

class _YearlyReportPageState extends State<YearlyReportPage> {
  DateTime _selectedYear = DateTime.now();

  @override
  void initState() {
    super.initState();
    context.read<TransactionBloc>().add(const LoadTransactions());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reporte Anual'),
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
              Icons.calendar_today,
              color: Theme.of(context).brightness == Brightness.dark
                  ? Colors.white
                  : const Color(0xFF1F2937),
            ),
            onPressed: _selectYear,
            tooltip: 'Seleccionar año',
          ),
        ],
      ),
      body: BlocBuilder<TransactionBloc, TransactionState>(
        builder: (context, state) {
          if (state is TransactionLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is TransactionError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text('Error: ${state.message}'),
                ],
              ),
            );
          }

          if (state is TransactionLoaded) {
            return _buildYearlyReport(state.transactions);
          }

          return const Center(child: Text('No hay datos disponibles'));
        },
      ),
    );
  }

  Widget _buildYearlyReport(List<Transaction> transactions) {
    final yearStart = DateTime(_selectedYear.year, 1, 1);
    final yearEnd = DateTime(_selectedYear.year, 12, 31, 23, 59, 59);

    final yearTransactions = transactions.where((t) => 
      t.date.isAfter(yearStart.subtract(const Duration(seconds: 1))) && 
      t.date.isBefore(yearEnd.add(const Duration(seconds: 1)))
    ).toList();

    final income = yearTransactions
        .where((t) => t.type == TransactionType.income)
        .fold(0.0, (sum, t) => sum + t.amount);

    final expenses = yearTransactions
        .where((t) => t.type == TransactionType.expense)
        .fold(0.0, (sum, t) => sum + t.amount);

    final balance = income - expenses;

    // Agrupar por mes
    final monthlyData = _getMonthlyData(yearStart, yearTransactions);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Año seleccionado
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Icon(Icons.calendar_today, color: Colors.purple),
                  const SizedBox(width: 12),
                  Text(
                    _selectedYear.year.toString(),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Resumen del año
          _buildSummaryCard(income, expenses, balance),
          const SizedBox(height: 16),

          // Gráfico de barras por mes
          if (yearTransactions.isNotEmpty) ...[
            _buildMonthlyBarChart(monthlyData),
            const SizedBox(height: 16),
          ],

          // Top categorías de gastos
          if (expenses > 0) ...[
            _buildTopCategories(yearTransactions),
            const SizedBox(height: 16),
          ],

          // Métodos de pago más usados
          if (yearTransactions.isNotEmpty) ...[
            _buildPaymentMethodsChart(yearTransactions),
            const SizedBox(height: 16),
          ],

          // Estadísticas adicionales
          _buildAdditionalStats(yearTransactions),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(double income, double expenses, double balance) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: _buildSummaryItem(
                    'Ingresos',
                    income,
                    Colors.green,
                    Icons.arrow_upward,
                  ),
                ),
                Container(
                  width: 1,
                  height: 60,
                  color: Colors.grey[300],
                ),
                Expanded(
                  child: _buildSummaryItem(
                    'Gastos',
                    expenses,
                    Colors.red,
                    Icons.arrow_downward,
                  ),
                ),
                Container(
                  width: 1,
                  height: 60,
                  color: Colors.grey[300],
                ),
                Expanded(
                  child: _buildSummaryItem(
                    'Balance',
                    balance,
                    balance >= 0 ? Colors.green : Colors.red,
                    balance >= 0 ? Icons.trending_up : Icons.trending_down,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryItem(String label, double amount, Color color, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'S/ ${amount.toStringAsFixed(2)}',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildMonthlyBarChart(List<Map<String, dynamic>> monthlyData) {
    final maxValue = monthlyData.map((e) => e['total'] as double).reduce((a, b) => a > b ? a : b) * 1.1;
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Evolución Mensual',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: maxValue,
                  barTouchData: BarTouchData(enabled: false),
                  titlesData: FlTitlesData(
                    show: true,
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          final monthNames = ['Ene', 'Feb', 'Mar', 'Abr', 'May', 'Jun', 
                                            'Jul', 'Ago', 'Sep', 'Oct', 'Nov', 'Dic'];
                          if (value.toInt() < monthNames.length) {
                            return Text(
                              monthNames[value.toInt()],
                              style: const TextStyle(fontSize: 10),
                            );
                          }
                          return const Text('');
                        },
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          return Text(
                            'S/ ${value.toInt()}',
                            style: const TextStyle(fontSize: 10),
                          );
                        },
                      ),
                    ),
                  ),
                  borderData: FlBorderData(show: true),
                  barGroups: monthlyData.asMap().entries.map((entry) {
                    final index = entry.key;
                    final data = entry.value;
                    return BarChartGroupData(
                      x: index,
                      barRods: [
                        BarChartRodData(
                          toY: data['income'] as double,
                          color: Colors.green,
                          width: 8,
                        ),
                        BarChartRodData(
                          toY: data['expenses'] as double,
                          color: Colors.red,
                          width: 8,
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildLegendItem('Ingresos', Colors.green),
                const SizedBox(width: 20),
                _buildLegendItem('Gastos', Colors.red),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          color: color,
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 12),
        ),
      ],
    );
  }

  Widget _buildTopCategories(List<Transaction> transactions) {
    final expenseTransactions = transactions.where((t) => t.type == TransactionType.expense).toList();
    
    if (expenseTransactions.isEmpty) {
      return const SizedBox.shrink();
    }

    // Agrupar por categoría
    final categoryTotals = <String, double>{};
    for (final transaction in expenseTransactions) {
      categoryTotals[transaction.categoryId] = (categoryTotals[transaction.categoryId] ?? 0) + transaction.amount;
    }

    final sortedCategories = categoryTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Top Categorías de Gastos del Año',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            ...sortedCategories.take(5).map((entry) => _buildCategoryItem(entry.key, entry.value)),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryItem(String categoryId, double amount) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: const BoxDecoration(
              color: Colors.red,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Categoría $categoryId',
              style: const TextStyle(fontSize: 14),
            ),
          ),
          Text(
            'S/ ${amount.toStringAsFixed(2)}',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.red,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentMethodsChart(List<Transaction> transactions) {
    final paymentMethods = <String, int>{};
    for (final transaction in transactions) {
      final method = transaction.paymentMethod?.paymentMethodString ?? 'Efectivo';
      paymentMethods[method] = (paymentMethods[method] ?? 0) + 1;
    }

    final sortedMethods = paymentMethods.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Métodos de Pago Más Usados',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            ...sortedMethods.take(5).map((entry) => _buildPaymentMethodItem(entry.key, entry.value)),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentMethodItem(String method, int count) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: const BoxDecoration(
              color: Colors.blue,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              method,
              style: const TextStyle(fontSize: 14),
            ),
          ),
          Text(
            '$count transacciones',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.blue,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAdditionalStats(List<Transaction> transactions) {
    final totalTransactions = transactions.length;
    final avgTransactionAmount = transactions.isNotEmpty 
        ? transactions.fold(0.0, (sum, t) => sum + t.amount) / transactions.length 
        : 0.0;
    
    final mostExpensiveTransaction = transactions.isNotEmpty
        ? transactions.reduce((a, b) => a.amount > b.amount ? a : b)
        : null;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Estadísticas Adicionales',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            _buildStatItem('Total de transacciones', totalTransactions.toString()),
            _buildStatItem('Promedio por transacción', 'S/ ${avgTransactionAmount.toStringAsFixed(2)}'),
            if (mostExpensiveTransaction != null)
              _buildStatItem('Transacción más costosa', 'S/ ${mostExpensiveTransaction.amount.toStringAsFixed(2)}'),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 14),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.blue,
            ),
          ),
        ],
      ),
    );
  }

  List<Map<String, dynamic>> _getMonthlyData(DateTime yearStart, List<Transaction> transactions) {
    final monthlyData = <Map<String, dynamic>>[];
    
    for (int i = 0; i < 12; i++) {
      final monthStart = DateTime(yearStart.year, i + 1, 1);
      final monthEnd = DateTime(yearStart.year, i + 2, 0, 23, 59, 59);
      
      final monthTransactions = transactions.where((t) => 
        t.date.isAfter(monthStart.subtract(const Duration(seconds: 1))) && 
        t.date.isBefore(monthEnd.add(const Duration(seconds: 1)))
      ).toList();
      
      final income = monthTransactions
          .where((t) => t.type == TransactionType.income)
          .fold(0.0, (sum, t) => sum + t.amount);
      
      final expenses = monthTransactions
          .where((t) => t.type == TransactionType.expense)
          .fold(0.0, (sum, t) => sum + t.amount);
      
      monthlyData.add({
        'month': monthStart,
        'income': income,
        'expenses': expenses,
        'total': income - expenses,
      });
    }
    
    return monthlyData;
  }

  Future<void> _selectYear() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedYear,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      locale: const Locale('es', 'ES'),
    );
    
    if (picked != null && picked != _selectedYear) {
      setState(() {
        _selectedYear = picked;
      });
    }
  }
}
