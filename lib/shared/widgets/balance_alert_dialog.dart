import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/balance_validator.dart';

class BalanceAlertDialog extends StatelessWidget {
  final BalanceValidationResult validationResult;
  final VoidCallback? onConfirm;
  final VoidCallback? onCancel;

  const BalanceAlertDialog({
    super.key,
    required this.validationResult,
    this.onConfirm,
    this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      title: Row(
        children: [
          Icon(
            _getAlertIcon(),
            color: _getAlertColor(),
            size: 28,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              _getAlertTitle(),
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: _getAlertColor(),
              ),
            ),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            validationResult.message ?? '',
            style: const TextStyle(fontSize: 16),
          ),
          if (validationResult.alertType == BalanceAlertType.insufficientFunds) ...[
            const SizedBox(height: 16),
            _buildInsufficientFundsContent(),
          ] else if (validationResult.alertType == BalanceAlertType.lowBalance) ...[
            const SizedBox(height: 16),
            _buildLowBalanceContent(),
          ],
          const SizedBox(height: 16),
          _buildMotivationalMessage(),
        ],
      ),
      actions: [
        TextButton(
          onPressed: onCancel ?? () => Navigator.of(context).pop(false),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: onConfirm ?? () => Navigator.of(context).pop(true),
          style: ElevatedButton.styleFrom(
            backgroundColor: _getAlertColor(),
            foregroundColor: Colors.white,
          ),
          child: Text(_getConfirmButtonText()),
        ),
      ],
    );
  }

  IconData _getAlertIcon() {
    switch (validationResult.alertType) {
      case BalanceAlertType.insufficientFunds:
        return Icons.warning_rounded;
      case BalanceAlertType.lowBalance:
        return Icons.info_rounded;
      case BalanceAlertType.error:
        return Icons.error_rounded;
      default:
        return Icons.info_rounded;
    }
  }

  Color _getAlertColor() {
    switch (validationResult.alertType) {
      case BalanceAlertType.insufficientFunds:
        return Colors.red;
      case BalanceAlertType.lowBalance:
        return Colors.orange;
      case BalanceAlertType.error:
        return Colors.red;
      default:
        return Colors.blue;
    }
  }

  String _getAlertTitle() {
    switch (validationResult.alertType) {
      case BalanceAlertType.insufficientFunds:
        return 'Fondos Insuficientes';
      case BalanceAlertType.lowBalance:
        return 'Balance Bajo';
      case BalanceAlertType.error:
        return 'Error';
      default:
        return 'Advertencia';
    }
  }

  String _getConfirmButtonText() {
    switch (validationResult.alertType) {
      case BalanceAlertType.insufficientFunds:
        return 'Cerrar';
      case BalanceAlertType.lowBalance:
        return 'Continuar';
      case BalanceAlertType.error:
        return 'Aceptar';
      default:
        return 'Aceptar';
    }
  }

  Widget _buildInsufficientFundsContent() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.red.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.red.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Detalles del Balance:',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Balance actual:'),
              Text(
                '${AppConstants.currencySymbol}${validationResult.currentBalance?.toStringAsFixed(2) ?? '0.00'}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Gasto solicitado:'),
              Text(
                '${AppConstants.currencySymbol}${validationResult.requestedAmount?.toStringAsFixed(2) ?? '0.00'}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const Divider(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Te faltan:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(
                '${AppConstants.currencySymbol}${validationResult.shortfall?.toStringAsFixed(2) ?? '0.00'}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.red,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLowBalanceContent() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.orange.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.orange.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Después de este gasto:',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Tu balance será:'),
              Text(
                '${AppConstants.currencySymbol}${validationResult.newBalance?.toStringAsFixed(2) ?? '0.00'}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.orange,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMotivationalMessage() {
    String message;
    IconData icon;
    Color color;

    if (validationResult.alertType == BalanceAlertType.insufficientFunds) {
      message = '🚫 Este gasto NO se puede realizar. Revisa tus gastos o aumenta tus ingresos primero.';
      icon = Icons.block;
      color = Colors.red;
    } else if (validationResult.alertType == BalanceAlertType.lowBalance) {
      if (validationResult.newBalance == 0) {
        message = '⚠️ Tu balance quedará en S/0.00. ¿Estás seguro de que necesitas hacer este gasto ahora?';
      } else {
        message = '⚠️ Tu balance será muy bajo. ¿Estás seguro de que necesitas hacer este gasto ahora?';
      }
      icon = Icons.warning_amber_rounded;
      color = Colors.orange;
    } else {
      message = 'Por favor, revisa la información e intenta nuevamente.';
      icon = Icons.info_outline;
      color = Colors.blue;
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                fontSize: 14,
                color: color.withOpacity(0.8),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Muestra el diálogo de alerta de balance
  static Future<bool?> show(
    BuildContext context,
    BalanceValidationResult validationResult, {
    VoidCallback? onConfirm,
    VoidCallback? onCancel,
  }) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => BalanceAlertDialog(
        validationResult: validationResult,
        onConfirm: onConfirm,
        onCancel: onCancel,
      ),
    );
  }
}
