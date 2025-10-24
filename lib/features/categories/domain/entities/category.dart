import 'package:equatable/equatable.dart';
import '../../../transactions/domain/entities/transaction.dart';

class Category extends Equatable {
  final String id;
  final String name;
  final String icon;
  final int color;
  final TransactionType type;
  final bool isDefault;
  final bool isIncome;
  final bool isExpense;
  final bool isActive;
  final DateTime createdAt;

  const Category({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    required this.type,
    required this.isDefault,
    required this.isIncome,
    required this.isExpense,
    required this.isActive,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        icon,
        color,
        type,
        isDefault,
        isIncome,
        isExpense,
        isActive,
        createdAt,
      ];

  Category copyWith({
    String? id,
    String? name,
    String? icon,
    int? color,
    TransactionType? type,
    bool? isDefault,
    bool? isIncome,
    bool? isExpense,
    bool? isActive,
    DateTime? createdAt,
  }) {
    return Category(
      id: id ?? this.id,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      type: type ?? this.type,
      isDefault: isDefault ?? this.isDefault,
      isIncome: isIncome ?? this.isIncome,
      isExpense: isExpense ?? this.isExpense,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// Verifica si la categoría puede usarse para el tipo de transacción especificado
  bool canBeUsedFor(TransactionType transactionType) {
    switch (transactionType) {
      case TransactionType.income:
        return isIncome;
      case TransactionType.expense:
        return isExpense;
    }
  }

  /// Verifica si la categoría puede usarse tanto para ingresos como gastos
  bool get isDualPurpose => isIncome && isExpense;
}
