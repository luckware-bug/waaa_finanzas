import 'package:hive/hive.dart';
import 'package:equatable/equatable.dart';
import '../../domain/entities/card.dart';

class CardModelAdapter extends TypeAdapter<CardModel> {
  @override
  final int typeId = 5;

  @override
  CardModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    
    // Manejo seguro de conversión de tipos para balance
    double balanceValue;
    try {
      if (fields[7] is String) {
        balanceValue = double.parse(fields[7] as String);
      } else if (fields[7] is int) {
        balanceValue = (fields[7] as int).toDouble();
      } else if (fields[7] is double) {
        balanceValue = fields[7] as double;
      } else {
        balanceValue = 0.0;
      }
    } catch (e) {
      balanceValue = 0.0;
    }
    
    // Manejo seguro de conversión de tipos para creditLimit
    double? creditLimitValue;
    try {
      if (fields[8] != null) {
        if (fields[8] is String) {
          creditLimitValue = double.parse(fields[8] as String);
        } else if (fields[8] is int) {
          creditLimitValue = (fields[8] as int).toDouble();
        } else if (fields[8] is double) {
          creditLimitValue = fields[8] as double;
        }
      }
    } catch (e) {
      creditLimitValue = null;
    }
    
    // Manejo seguro de conversión de tipos para availableCredit
    double? availableCreditValue;
    try {
      if (fields[9] != null) {
        if (fields[9] is String) {
          availableCreditValue = double.parse(fields[9] as String);
        } else if (fields[9] is int) {
          availableCreditValue = (fields[9] as int).toDouble();
        } else if (fields[9] is double) {
          availableCreditValue = fields[9] as double;
        }
      }
    } catch (e) {
      availableCreditValue = null;
    }
    
    return CardModel(
      id: fields[0] as String,
      name: fields[1] as String,
      bankId: fields[2] as String,
      bankName: fields[3] as String,
      typeIndex: _safeIntCast(fields[4]),
      statusIndex: _safeIntCast(fields[5]),
      cardNumber: fields[6] as String?,
      balance: balanceValue,
      creditLimit: creditLimitValue,
      availableCredit: availableCreditValue,
      expiryDate: fields[10] as DateTime?,
      color: fields[11] as String?,
      notes: fields[12] as String?,
      createdAt: fields[13] as DateTime,
      updatedAt: fields[14] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, CardModel obj) {
    writer
      ..writeByte(15)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.bankId)
      ..writeByte(3)
      ..write(obj.bankName)
      ..writeByte(4)
      ..write(obj.typeIndex)
      ..writeByte(5)
      ..write(obj.statusIndex)
      ..writeByte(6)
      ..write(obj.cardNumber)
      ..writeByte(7)
      ..write(obj.balance)
      ..writeByte(8)
      ..write(obj.creditLimit)
      ..writeByte(9)
      ..write(obj.availableCredit)
      ..writeByte(10)
      ..write(obj.expiryDate)
      ..writeByte(11)
      ..write(obj.color)
      ..writeByte(12)
      ..write(obj.notes)
      ..writeByte(13)
      ..write(obj.createdAt)
      ..writeByte(14)
      ..write(obj.updatedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CardModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;

  // Helper function to safely cast values to int
  int _safeIntCast(dynamic value) {
    if (value is int) {
      return value;
    } else if (value is String) {
      return int.tryParse(value) ?? 0;
    } else {
      return 0;
    }
  }
}

class CardModel extends Equatable {
  final String id;
  final String name;
  final String bankId;
  final String bankName;
  final int typeIndex; // 0 = debit, 1 = credit, 2 = prepaid
  final int statusIndex; // 0 = active, 1 = inactive, 2 = blocked, 3 = expired
  final String? cardNumber;
  final double balance;
  final double? creditLimit;
  final double? availableCredit;
  final DateTime? expiryDate;
  final String? color;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  const CardModel({
    required this.id,
    required this.name,
    required this.bankId,
    required this.bankName,
    required this.typeIndex,
    required this.statusIndex,
    this.cardNumber,
    required this.balance,
    this.creditLimit,
    this.availableCredit,
    this.expiryDate,
    this.color,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  // Convert from Entity to Model
  factory CardModel.fromEntity(Card entity) {
    return CardModel(
      id: entity.id,
      name: entity.name,
      bankId: entity.bankId,
      bankName: entity.bankName,
      typeIndex: entity.type.index,
      statusIndex: entity.status.index,
      cardNumber: entity.cardNumber,
      balance: entity.balance,
      creditLimit: entity.creditLimit,
      availableCredit: entity.availableCredit,
      expiryDate: entity.expiryDate,
      color: entity.color,
      notes: entity.notes,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }

  // Convert from Model to Entity
  Card toEntity() {
    return Card(
      id: id,
      name: name,
      bankId: bankId,
      bankName: bankName,
      type: CardType.values[typeIndex],
      status: CardStatus.values[statusIndex],
      cardNumber: cardNumber,
      balance: balance,
      creditLimit: creditLimit,
      availableCredit: availableCredit,
      expiryDate: expiryDate,
      color: color,
      notes: notes,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  // Copy with method for updates
  CardModel copyWith({
    String? id,
    String? name,
    String? bankId,
    String? bankName,
    int? typeIndex,
    int? statusIndex,
    String? cardNumber,
    double? balance,
    double? creditLimit,
    double? availableCredit,
    DateTime? expiryDate,
    String? color,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return CardModel(
      id: id ?? this.id,
      name: name ?? this.name,
      bankId: bankId ?? this.bankId,
      bankName: bankName ?? this.bankName,
      typeIndex: typeIndex ?? this.typeIndex,
      statusIndex: statusIndex ?? this.statusIndex,
      cardNumber: cardNumber ?? this.cardNumber,
      balance: balance ?? this.balance,
      creditLimit: creditLimit ?? this.creditLimit,
      availableCredit: availableCredit ?? this.availableCredit,
      expiryDate: expiryDate ?? this.expiryDate,
      color: color ?? this.color,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        bankId,
        bankName,
        typeIndex,
        statusIndex,
        cardNumber,
        balance,
        creditLimit,
        availableCredit,
        expiryDate,
        color,
        notes,
        createdAt,
        updatedAt,
      ];
}
