import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';

class BalanceAwarenessCard extends StatelessWidget {
  final double currentBalance;
  final double? monthlyIncome;
  final double? monthlyExpenses;
  final VoidCallback? onTap;

  const BalanceAwarenessCard({
    super.key,
    required this.currentBalance,
    this.monthlyIncome,
    this.monthlyExpenses,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final balanceColor = _getBalanceColor();
    final balanceIcon = _getBalanceIcon();

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            gradient: LinearGradient(
              colors: [
                balanceColor.withOpacity(0.1),
                balanceColor.withOpacity(0.05),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    balanceIcon,
                    color: balanceColor,
                    size: 24,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Tu Balance Actual',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: balanceColor,
                    ),
                  ),
                  const Spacer(),
                  if (onTap != null)
                    Icon(
                      Icons.touch_app,
                      color: balanceColor.withOpacity(0.7),
                      size: 20,
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Text(
                    AppConstants.currencySymbol,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: balanceColor,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      currentBalance.toStringAsFixed(2),
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: balanceColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _buildBalanceStatus(context, balanceColor),
              if (monthlyIncome != null || monthlyExpenses != null) ...[
                const SizedBox(height: 12),
                _buildMonthlySummary(context),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Color _getBalanceColor() {
    if (currentBalance < 0) {
      return Colors.red;
    } else if (currentBalance < 100) {
      return Colors.orange;
    } else if (currentBalance < 500) {
      return Colors.amber;
    } else {
      return Colors.green;
    }
  }

  IconData _getBalanceIcon() {
    if (currentBalance < 0) {
      return Icons.warning_rounded;
    } else if (currentBalance < 100) {
      return Icons.info_rounded;
    } else if (currentBalance < 500) {
      return Icons.account_balance_wallet_rounded;
    } else {
      return Icons.savings_rounded;
    }
  }

  Widget _buildBalanceStatus(BuildContext context, Color color) {
    String statusText;
    IconData statusIcon;

    if (currentBalance < 0) {
      statusText = 'Balance negativo - Necesitas ingresos';
      statusIcon = Icons.trending_down;
    } else if (currentBalance < 100) {
      statusText = 'Balance muy bajo - Ten cuidado con los gastos';
      statusIcon = Icons.warning_amber_rounded;
    } else if (currentBalance < 500) {
      statusText = 'Balance moderado - Gestiona bien tus gastos';
      statusIcon = Icons.balance;
    } else {
      statusText = 'Balance saludable - ¡Sigue así!';
      statusIcon = Icons.trending_up;
    }

    return Row(
      children: [
        Icon(
          statusIcon,
          color: color,
          size: 16,
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            statusText,
            style: TextStyle(
              fontSize: 12,
              color: color.withOpacity(0.8),
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMonthlySummary(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          if (monthlyIncome != null) ...[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Ingresos del mes',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),
                  Text(
                    '${AppConstants.currencySymbol}${monthlyIncome!.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (monthlyIncome != null && monthlyExpenses != null)
            Container(
              width: 1,
              height: 30,
              color: Colors.grey.withOpacity(0.3),
            ),
          if (monthlyExpenses != null) ...[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Gastos del mes',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),
                  Text(
                    '${AppConstants.currencySymbol}${monthlyExpenses!.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.red,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
