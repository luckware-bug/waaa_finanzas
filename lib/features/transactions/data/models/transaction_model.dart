import 'package:hive/hive.dart';
import 'package:equatable/equatable.dart';
import '../../domain/entities/transaction.dart';

// TypeAdapter personalizado para manejar conversiones de tipos de forma segura
class TransactionModelAdapter extends TypeAdapter<TransactionModel> {
  @override
  final int typeId = 0;

  @override
  TransactionModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    
    // Manejo seguro de conversión de tipos para amount
    double amountValue;
    try {
      if (fields[1] is String) {
        amountValue = double.parse(fields[1] as String);
      } else if (fields[1] is int) {
        amountValue = (fields[1] as int).toDouble();
      } else if (fields[1] is double) {
        amountValue = fields[1] as double;
      } else {
        amountValue = 0.0;
      }
    } catch (e) {
      amountValue = 0.0;
    }
    
    // Manejo seguro de conversión de tipos para typeIndex
    int typeIndexValue;
    try {
      if (fields[4] is String) {
        typeIndexValue = int.parse(fields[4] as String);
      } else if (fields[4] is int) {
        typeIndexValue = fields[4] as int;
      } else {
        typeIndexValue = 1; // expense por defecto
      }
    } catch (e) {
      typeIndexValue = 1; // expense por defecto
    }
    
    // Manejo seguro de conversión para recurringPatternIndex
    int? recurringPatternIndexValue;
    try {
      if (fields[11] != null) {
        if (fields[11] is String) {
          recurringPatternIndexValue = int.parse(fields[11] as String);
        } else if (fields[11] is int) {
          recurringPatternIndexValue = fields[11] as int;
        }
      }
    } catch (e) {
      recurringPatternIndexValue = null;
    }

    // Manejo seguro de conversión para paymentMethodIndex
    int paymentMethodIndexValue = 0; // cash por defecto
    try {
      if (fields.containsKey(14) && fields[14] != null) {
        if (fields[14] is String) {
          paymentMethodIndexValue = int.parse(fields[14] as String);
        } else if (fields[14] is int) {
          paymentMethodIndexValue = fields[14] as int;
        }
      }
    } catch (e) {
      paymentMethodIndexValue = 0; // cash por defecto
    }

    // Manejo seguro de conversión para executionModeIndex
    int? executionModeIndexValue;
    try {
      if (fields.containsKey(15) && fields[15] != null) {
        if (fields[15] is String) {
          executionModeIndexValue = int.parse(fields[15] as String);
        } else if (fields[15] is int) {
          executionModeIndexValue = fields[15] as int;
        }
      }
    } catch (e) {
      executionModeIndexValue = null;
    }

    // Manejo seguro de conversión para recurringStatusIndex
    int? recurringStatusIndexValue;
    try {
      if (fields.containsKey(16) && fields[16] != null) {
        if (fields[16] is String) {
          recurringStatusIndexValue = int.parse(fields[16] as String);
        } else if (fields[16] is int) {
          recurringStatusIndexValue = fields[16] as int;
        }
      }
    } catch (e) {
      recurringStatusIndexValue = null;
    }

    return TransactionModel(
      id: fields[0] as String,
      amount: amountValue,
      description: fields[2] as String,
      categoryId: fields[3] as String,
      typeIndex: typeIndexValue,
      date: fields[5] as DateTime,
      createdAt: fields[6] as DateTime,
      updatedAt: fields[7] as DateTime,
      notes: fields[8] as String?,
      tags: fields[9] != null ? (fields[9] as List).cast<String>() : const [],
      isRecurring: fields[10] as bool? ?? false,
      recurringPatternIndex: recurringPatternIndexValue,
      nextRecurringDate: fields[12] as DateTime?,
      isActive: fields[13] as bool? ?? true,
      paymentMethodIndex: paymentMethodIndexValue,
      executionModeIndex: executionModeIndexValue,
      recurringStatusIndex: recurringStatusIndexValue,
      postponedDate: fields[17] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, TransactionModel obj) {
    writer
      ..writeByte(18)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.amount)
      ..writeByte(2)
      ..write(obj.description)
      ..writeByte(3)
      ..write(obj.categoryId)
      ..writeByte(4)
      ..write(obj.typeIndex)
      ..writeByte(5)
      ..write(obj.date)
      ..writeByte(6)
      ..write(obj.createdAt)
      ..writeByte(7)
      ..write(obj.updatedAt)
      ..writeByte(8)
      ..write(obj.notes)
      ..writeByte(9)
      ..write(obj.tags)
      ..writeByte(10)
      ..write(obj.isRecurring)
      ..writeByte(11)
      ..write(obj.recurringPatternIndex)
      ..writeByte(12)
      ..write(obj.nextRecurringDate)
      ..writeByte(13)
      ..write(obj.isActive)
      ..writeByte(14)
      ..write(obj.paymentMethodIndex)
      ..writeByte(15)
      ..write(obj.executionModeIndex)
      ..writeByte(16)
      ..write(obj.recurringStatusIndex)
      ..writeByte(17)
      ..write(obj.postponedDate);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TransactionModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class TransactionModel extends Equatable {
  final String id;
  final double amount;
  final String description;
  final String categoryId;
  final int typeIndex; // 0 = income, 1 = expense
  final DateTime date;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? notes;
  final List<String> tags;
  final bool isRecurring;
  final int? recurringPatternIndex; // 0 = daily, 1 = weekly, 2 = monthly, 3 = yearly
  final DateTime? nextRecurringDate;
  final bool isActive;
  final int paymentMethodIndex; // 0 = cash, 1 = debitCard, etc.
  final int? executionModeIndex; // 0 = automatic, 1 = manual
  final int? recurringStatusIndex; // 0 = active, 1 = paused, 2 = pending, 3 = confirmed, 4 = cancelled, 5 = postponed
  final DateTime? postponedDate;

  const TransactionModel({
    required this.id,
    required this.amount,
    required this.description,
    required this.categoryId,
    required this.typeIndex,
    required this.date,
    required this.createdAt,
    required this.updatedAt,
    this.notes,
    this.tags = const [],
    this.isRecurring = false,
    this.recurringPatternIndex,
    this.nextRecurringDate,
    this.isActive = true,
    this.paymentMethodIndex = 0, // cash por defecto
    this.executionModeIndex,
    this.recurringStatusIndex,
    this.postponedDate,
  });

  // Convert from Entity to Model
  factory TransactionModel.fromEntity(Transaction entity) {
    return TransactionModel(
      id: entity.id,
      amount: entity.amount,
      description: entity.description,
      categoryId: entity.categoryId,
      typeIndex: entity.type.index,
      date: entity.date,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
      notes: entity.notes,
      tags: entity.tags,
      isRecurring: entity.isRecurring,
      recurringPatternIndex: entity.recurringPattern?.index,
      nextRecurringDate: entity.nextRecurringDate,
      isActive: entity.isActive,
      paymentMethodIndex: entity.paymentMethod?.index ?? 0,
      executionModeIndex: entity.executionMode?.index,
      recurringStatusIndex: entity.recurringStatus?.index,
      postponedDate: entity.postponedDate,
    );
  }

  // Convert from Model to Entity
  Transaction toEntity() {
    return Transaction(
      id: id,
      amount: amount,
      description: description,
      categoryId: categoryId,
      type: TransactionType.values[typeIndex],
      date: date,
      createdAt: createdAt,
      updatedAt: updatedAt,
      notes: notes,
      tags: tags,
      isRecurring: isRecurring,
      recurringPattern: recurringPatternIndex != null 
          ? RecurringPattern.values[recurringPatternIndex!] 
          : null,
      nextRecurringDate: nextRecurringDate,
      isActive: isActive,
      paymentMethod: paymentMethodIndex < PaymentMethod.values.length 
          ? PaymentMethod.values[paymentMethodIndex] 
          : PaymentMethod.cash,
      executionMode: executionModeIndex != null 
          ? ExecutionMode.values[executionModeIndex!] 
          : null,
      recurringStatus: recurringStatusIndex != null 
          ? RecurringStatus.values[recurringStatusIndex!] 
          : null,
      postponedDate: postponedDate,
    );
  }

  // Copy with method for updates
  TransactionModel copyWith({
    String? id,
    double? amount,
    String? description,
    String? categoryId,
    int? typeIndex,
    DateTime? date,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? notes,
    List<String>? tags,
    bool? isRecurring,
    int? recurringPatternIndex,
    DateTime? nextRecurringDate,
    bool? isActive,
    int? paymentMethodIndex,
    int? executionModeIndex,
    int? recurringStatusIndex,
    DateTime? postponedDate,
  }) {
    return TransactionModel(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      description: description ?? this.description,
      categoryId: categoryId ?? this.categoryId,
      typeIndex: typeIndex ?? this.typeIndex,
      date: date ?? this.date,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      notes: notes ?? this.notes,
      tags: tags ?? this.tags,
      isRecurring: isRecurring ?? this.isRecurring,
      recurringPatternIndex: recurringPatternIndex ?? this.recurringPatternIndex,
      nextRecurringDate: nextRecurringDate ?? this.nextRecurringDate,
      isActive: isActive ?? this.isActive,
      paymentMethodIndex: paymentMethodIndex ?? this.paymentMethodIndex,
      executionModeIndex: executionModeIndex ?? this.executionModeIndex,
      recurringStatusIndex: recurringStatusIndex ?? this.recurringStatusIndex,
      postponedDate: postponedDate ?? this.postponedDate,
    );
  }

  @override
  List<Object?> get props => [
        id,
        amount,
        description,
        categoryId,
        typeIndex,
        date,
        createdAt,
        updatedAt,
        notes,
        tags,
        isRecurring,
        recurringPatternIndex,
        nextRecurringDate,
        isActive,
        paymentMethodIndex,
        executionModeIndex,
        recurringStatusIndex,
        postponedDate,
      ];
}
