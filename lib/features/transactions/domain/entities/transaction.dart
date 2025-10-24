import 'package:equatable/equatable.dart';
import 'package:hive/hive.dart';

enum TransactionType {
  income,
  expense,
}

// TypeAdapter para TransactionType
class TransactionTypeAdapter extends TypeAdapter<TransactionType> {
  @override
  final int typeId = 2; // Usar typeId único (0 para Transaction, 1 para Category, 2 para TransactionType)

  @override
  TransactionType read(BinaryReader reader) {
    final index = reader.readByte();
    if (index >= 0 && index < TransactionType.values.length) {
      return TransactionType.values[index];
    }
    return TransactionType.expense; // Valor por defecto si hay error
  }

  @override
  void write(BinaryWriter writer, TransactionType obj) {
    writer.writeByte(obj.index);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TransactionTypeAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

enum RecurringPattern {
  daily,
  weekly,
  monthly,
  yearly,
}

enum ExecutionMode {
  automatic,
  manual,
}

enum RecurringStatus {
  active,      // Activa y funcionando
  paused,      // Pausada temporalmente
  pending,     // Esperando confirmación (modo manual)
  confirmed,   // Confirmada para este período
  cancelled,   // Cancelada para este período
  postponed,   // Pospuesta a otra fecha
}

enum PaymentMethod {
  cash,           // Efectivo
  debitCard,      // Tarjeta de débito
  creditCard,     // Tarjeta de crédito
  bankTransfer,   // Transferencia bancaria
  yape,           // Yape
  plin,           // Plin
  bcp,            // BCP
  bbva,           // BBVA
  scotiabank,     // Scotiabank
  interbank,      // Interbank
  deposit,        // Depósito
  refund,         // Devolución
  check,          // Cheque
  crypto,         // Criptomonedas
  other,          // Otro
}

extension PaymentMethodExtension on PaymentMethod {
  String get paymentMethodString {
    switch (this) {
      case PaymentMethod.cash:
        return 'Efectivo';
      case PaymentMethod.debitCard:
        return 'Tarjeta de Débito';
      case PaymentMethod.creditCard:
        return 'Tarjeta de Crédito';
      case PaymentMethod.bankTransfer:
        return 'Transferencia Bancaria';
      case PaymentMethod.yape:
        return 'Yape';
      case PaymentMethod.plin:
        return 'Plin';
      case PaymentMethod.bcp:
        return 'BCP';
      case PaymentMethod.bbva:
        return 'BBVA';
      case PaymentMethod.scotiabank:
        return 'Scotiabank';
      case PaymentMethod.interbank:
        return 'Interbank';
      case PaymentMethod.deposit:
        return 'Depósito';
      case PaymentMethod.refund:
        return 'Devolución';
      case PaymentMethod.check:
        return 'Cheque';
      case PaymentMethod.crypto:
        return 'Criptomonedas';
      case PaymentMethod.other:
        return 'Otro';
    }
  }
}

class Transaction extends Equatable {
  final String id;
  final double amount;
  final String description;
  final String categoryId;
  final TransactionType type;
  final DateTime date;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? notes;
  final List<String> tags;
  final bool isRecurring;
  final RecurringPattern? recurringPattern;
  final DateTime? nextRecurringDate;
  final bool isActive;
  final PaymentMethod? paymentMethod;
  final ExecutionMode? executionMode;
  final RecurringStatus? recurringStatus;
  final DateTime? postponedDate;

  const Transaction({
    required this.id,
    required this.amount,
    required this.description,
    required this.categoryId,
    required this.type,
    required this.date,
    required this.createdAt,
    required this.updatedAt,
    this.notes,
    this.tags = const [],
    this.isRecurring = false,
    this.recurringPattern,
    this.nextRecurringDate,
    this.isActive = true,
    this.paymentMethod,
    this.executionMode,
    this.recurringStatus,
    this.postponedDate,
  });

  @override
  List<Object?> get props => [
        id,
        amount,
        description,
        categoryId,
        type,
        date,
        createdAt,
        updatedAt,
        notes,
        tags,
        isRecurring,
        recurringPattern,
        nextRecurringDate,
        isActive,
        paymentMethod,
        executionMode,
        recurringStatus,
        postponedDate,
      ];

  Transaction copyWith({
    String? id,
    double? amount,
    String? description,
    String? categoryId,
    TransactionType? type,
    DateTime? date,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? notes,
    List<String>? tags,
    bool? isRecurring,
    RecurringPattern? recurringPattern,
    DateTime? nextRecurringDate,
    bool? isActive,
    PaymentMethod? paymentMethod,
    ExecutionMode? executionMode,
    RecurringStatus? recurringStatus,
    DateTime? postponedDate,
  }) {
    return Transaction(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      description: description ?? this.description,
      categoryId: categoryId ?? this.categoryId,
      type: type ?? this.type,
      date: date ?? this.date,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      notes: notes ?? this.notes,
      tags: tags ?? this.tags,
      isRecurring: isRecurring ?? this.isRecurring,
      recurringPattern: recurringPattern ?? this.recurringPattern,
      nextRecurringDate: nextRecurringDate ?? this.nextRecurringDate,
      isActive: isActive ?? this.isActive,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      executionMode: executionMode ?? this.executionMode,
      recurringStatus: recurringStatus ?? this.recurringStatus,
      postponedDate: postponedDate ?? this.postponedDate,
    );
  }

  // Método para obtener el patrón de recurrencia como string
  String get recurringPatternString {
    if (!isRecurring || recurringPattern == null) return '';
    switch (recurringPattern!) {
      case RecurringPattern.daily:
        return 'Diario';
      case RecurringPattern.weekly:
        return 'Semanal';
      case RecurringPattern.monthly:
        return 'Mensual';
      case RecurringPattern.yearly:
        return 'Anual';
    }
  }

  // Método para calcular la próxima fecha de recurrencia
  DateTime calculateNextRecurringDate() {
    if (!isRecurring || recurringPattern == null) return date;
    
    switch (recurringPattern!) {
      case RecurringPattern.daily:
        return date.add(const Duration(days: 1));
      case RecurringPattern.weekly:
        return date.add(const Duration(days: 7));
      case RecurringPattern.monthly:
        return DateTime(date.year, date.month + 1, date.day);
      case RecurringPattern.yearly:
        return DateTime(date.year + 1, date.month, date.day);
    }
  }

  // Método para verificar si es una transacción recurrente activa
  bool get isActiveRecurring => isRecurring && isActive;

  // Método para obtener el tipo de transacción como string
  String get typeString {
    switch (type) {
      case TransactionType.income:
        return 'Ingreso';
      case TransactionType.expense:
        return 'Gasto';
    }
  }

  // Método para obtener el modo de ejecución como string
  String get executionModeString {
    if (executionMode == null) return 'Automático';
    switch (executionMode!) {
      case ExecutionMode.automatic:
        return 'Automático';
      case ExecutionMode.manual:
        return 'Manual';
    }
  }

  // Método para obtener el estado de recurrencia como string
  String get recurringStatusString {
    if (recurringStatus == null) return 'Activa';
    switch (recurringStatus!) {
      case RecurringStatus.active:
        return 'Activa';
      case RecurringStatus.paused:
        return 'Pausada';
      case RecurringStatus.pending:
        return 'Pendiente';
      case RecurringStatus.confirmed:
        return 'Confirmada';
      case RecurringStatus.cancelled:
        return 'Cancelada';
      case RecurringStatus.postponed:
        return 'Pospuesta';
    }
  }

  // Método para verificar si está pendiente de confirmación
  bool get isPendingConfirmation => 
      isRecurring && 
      executionMode == ExecutionMode.manual && 
      recurringStatus == RecurringStatus.pending;

  // Método para verificar si puede ser confirmada
  bool get canBeConfirmed => 
      isRecurring && 
      executionMode == ExecutionMode.manual && 
      (recurringStatus == RecurringStatus.pending || recurringStatus == RecurringStatus.postponed);

  // Método para verificar si puede ser pausada
  bool get canBePaused => 
      isRecurring && 
      recurringStatus == RecurringStatus.active;

  // Método para verificar si puede ser activada
  bool get canBeActivated => 
      isRecurring && 
      recurringStatus == RecurringStatus.paused;

}
