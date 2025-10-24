import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/usecases/get_category_name.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/constants/app_constants.dart';

class TransactionItem extends StatefulWidget {
  final Transaction transaction;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const TransactionItem({
    super.key,
    required this.transaction,
    this.onTap,
    this.onEdit,
    this.onDelete,
  });

  @override
  State<TransactionItem> createState() => _TransactionItemState();
}

class _TransactionItemState extends State<TransactionItem> {
  String categoryName = 'Cargando...';
  late GetCategoryName _getCategoryName;

  @override
  void initState() {
    super.initState();
    _getCategoryName = getIt<GetCategoryName>();
    _loadCategoryName();
  }

  @override
  void didUpdateWidget(TransactionItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Si la categoría cambió, recargar el nombre de la categoría
    if (oldWidget.transaction.categoryId != widget.transaction.categoryId) {
      _loadCategoryName();
    }
  }

  Future<void> _loadCategoryName() async {
    final name = await _getCategoryName(widget.transaction.categoryId);
    if (mounted) {
      setState(() {
        categoryName = name;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isIncome = widget.transaction.type == TransactionType.income;
    final amountColor = isIncome ? Colors.green : Colors.red;
    final amountPrefix = isIncome ? '+' : '-';

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: amountColor.withOpacity(0.1),
          child: Icon(
            isIncome ? Icons.trending_up : Icons.trending_down,
            color: amountColor,
          ),
        ),
        title: Text(
          widget.transaction.description,
          style: const TextStyle(fontWeight: FontWeight.w500),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              DateFormat('dd/MM/yyyy').format(widget.transaction.date),
              style: const TextStyle(fontSize: 12),
            ),
            Text(
              'Categoría: $categoryName',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '$amountPrefix${AppConstants.currencySymbol}${widget.transaction.amount.toStringAsFixed(2)}',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: amountColor,
              ),
            ),
            PopupMenuButton<String>(
              onSelected: (value) {
                switch (value) {
                  case 'edit':
                    widget.onEdit?.call();
                    break;
                  case 'delete':
                    widget.onDelete?.call();
                    break;
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'edit',
                  child: Row(
                    children: [
                      Icon(Icons.edit),
                      SizedBox(width: 8),
                      Text('Editar'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete, color: Colors.red),
                      SizedBox(width: 8),
                      Text('Eliminar', style: TextStyle(color: Colors.red)),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
        onTap: widget.onTap,
      ),
    );
  }
}
