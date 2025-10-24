import 'package:hive/hive.dart';
import 'package:equatable/equatable.dart';
import '../../domain/entities/category.dart';
import '../../../transactions/domain/entities/transaction.dart';

// TypeAdapter personalizado para manejar conversiones de tipos de forma segura
class CategoryModelAdapter extends TypeAdapter<CategoryModel> {
  @override
  final int typeId = 1;

  @override
  CategoryModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    
    // Manejo seguro de conversión de tipos
    int colorValue;
    try {
      if (fields[3] is String) {
        // Si es String, intentar parsearlo
        colorValue = int.parse(fields[3] as String);
      } else if (fields[3] is int) {
        // Si ya es int, usarlo directamente
        colorValue = fields[3] as int;
      } else {
        // Tipo inesperado, usar color por defecto
        colorValue = 0xFF757575;
      }
    } catch (e) {
      // Si hay error al parsear, usar un color por defecto
      colorValue = 0xFF757575; // gris por defecto
    }
    
    // Manejo seguro para isExpense (nuevo campo)
    bool isExpenseValue = true; // Por defecto true para compatibilidad
    if (fields.containsKey(9)) {
      isExpenseValue = fields[9] as bool;
    } else {
      // Si no existe el campo, determinar basado en el tipo
      isExpenseValue = fields[4] == TransactionType.expense;
    }

    return CategoryModel(
      id: fields[0] as String,
      name: fields[1] as String,
      icon: fields[2] as String,
      color: colorValue,
      type: fields[4] as TransactionType,
      isDefault: fields[5] as bool,
      isIncome: fields[6] as bool,
      isExpense: isExpenseValue,
      isActive: fields[7] as bool,
      createdAt: fields[8] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, CategoryModel obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.icon)
      ..writeByte(3)
      ..write(obj.color)
      ..writeByte(4)
      ..write(obj.type)
      ..writeByte(5)
      ..write(obj.isDefault)
      ..writeByte(6)
      ..write(obj.isIncome)
      ..writeByte(7)
      ..write(obj.isActive)
      ..writeByte(8)
      ..write(obj.createdAt)
      ..writeByte(9)
      ..write(obj.isExpense);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CategoryModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class CategoryModel extends Equatable {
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

  const CategoryModel({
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

  // Convert from Entity to Model
  factory CategoryModel.fromEntity(Category entity) {
    return CategoryModel(
      id: entity.id,
      name: entity.name,
      icon: entity.icon,
      color: entity.color,
      type: entity.type,
      isDefault: entity.isDefault,
      isIncome: entity.isIncome,
      isExpense: entity.isExpense,
      isActive: entity.isActive,
      createdAt: entity.createdAt,
    );
  }

  // Convert from Model to Entity
  Category toEntity() {
    return Category(
      id: id,
      name: name,
      icon: icon,
      color: color,
      type: type,
      isDefault: isDefault,
      isIncome: isIncome,
      isExpense: isExpense,
      isActive: isActive,
      createdAt: createdAt,
    );
  }

  // Copy with method for updates
  CategoryModel copyWith({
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
    return CategoryModel(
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
}
