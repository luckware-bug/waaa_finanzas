import 'package:flutter/material.dart';
import '../../domain/entities/card.dart' as CardEntity;

class CardItemWidget extends StatelessWidget {
  final CardEntity.Card card;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const CardItemWidget({
    super.key,
    required this.card,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  // Icono del tipo de tarjeta
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: _getCardTypeColor(card.type).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      _getCardTypeIcon(card.type),
                      color: _getCardTypeColor(card.type),
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  
                  // Información principal
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          card.name,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          card.bankName,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  // Estado de la tarjeta
                  _buildStatusChip(context),
                  
                  // Menú de opciones
                  PopupMenuButton<String>(
                    onSelected: (value) {
                      switch (value) {
                        case 'edit':
                          onEdit();
                          break;
                        case 'delete':
                          onDelete();
                          break;
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(Icons.edit, size: 16),
                            SizedBox(width: 8),
                            Text('Editar'),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete, size: 16, color: Colors.red),
                            SizedBox(width: 8),
                            Text('Eliminar', style: TextStyle(color: Colors.red)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              
              const SizedBox(height: 12),
              
              // Información financiera
              Row(
                children: [
                  Expanded(
                    child: _buildBalanceInfo(
                      context,
                      'Saldo',
                      '\$${card.balance.toStringAsFixed(2)}',
                      card.type == CardEntity.CardType.credit ? Colors.red : Colors.green,
                    ),
                  ),
                  if (card.type == CardEntity.CardType.credit) ...[
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildBalanceInfo(
                        context,
                        'Límite',
                        '\$${(card.creditLimit ?? 0).toStringAsFixed(2)}',
                        Colors.blue,
                      ),
                    ),
                  ],
                ],
              ),
              
              // Número de tarjeta (últimos 4 dígitos)
              if (card.cardNumber != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.credit_card, size: 16, color: Colors.grey[600]),
                    const SizedBox(width: 4),
                    Text(
                      '**** **** **** ${card.cardNumber}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey[600],
                        fontFamily: 'monospace',
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusChip(BuildContext context) {
    Color statusColor;
    switch (card.status) {
      case CardEntity.CardStatus.active:
        statusColor = Colors.green;
        break;
      case CardEntity.CardStatus.inactive:
        statusColor = Colors.orange;
        break;
      case CardEntity.CardStatus.blocked:
        statusColor = Colors.red;
        break;
      case CardEntity.CardStatus.expired:
        statusColor = Colors.grey;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: statusColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: statusColor.withOpacity(0.3)),
      ),
      child: Text(
        card.statusString,
        style: TextStyle(
          color: statusColor,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildBalanceInfo(
    BuildContext context,
    String label,
    String value,
    Color color,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Colors.grey[600],
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            color: color,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  IconData _getCardTypeIcon(CardEntity.CardType type) {
    switch (type) {
      case CardEntity.CardType.debit:
        return Icons.account_balance_wallet;
      case CardEntity.CardType.credit:
        return Icons.credit_card;
      case CardEntity.CardType.prepaid:
        return Icons.card_giftcard;
    }
  }

  Color _getCardTypeColor(CardEntity.CardType type) {
    switch (type) {
      case CardEntity.CardType.debit:
        return Colors.blue;
      case CardEntity.CardType.credit:
        return Colors.purple;
      case CardEntity.CardType.prepaid:
        return Colors.orange;
    }
  }
}
