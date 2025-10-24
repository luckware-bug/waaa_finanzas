import 'package:hive/hive.dart';
import 'package:equatable/equatable.dart';
import '../../domain/entities/bank.dart';

class BankModelAdapter extends TypeAdapter<BankModel> {
  @override
  final int typeId = 4;

  @override
  BankModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    
    return BankModel(
      id: fields[0] as String,
      name: fields[1] as String,
      logoUrl: fields[2] as String?,
      color: fields[3] as String?,
      createdAt: fields[4] as DateTime,
      updatedAt: fields[5] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, BankModel obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.logoUrl)
      ..writeByte(3)
      ..write(obj.color)
      ..writeByte(4)
      ..write(obj.createdAt)
      ..writeByte(5)
      ..write(obj.updatedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BankModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class BankModel extends Equatable {
  final String id;
  final String name;
  final String? logoUrl;
  final String? color;
  final DateTime createdAt;
  final DateTime updatedAt;

  const BankModel({
    required this.id,
    required this.name,
    this.logoUrl,
    this.color,
    required this.createdAt,
    required this.updatedAt,
  });

  // Convert from Entity to Model
  factory BankModel.fromEntity(Bank entity) {
    return BankModel(
      id: entity.id,
      name: entity.name,
      logoUrl: entity.logoUrl,
      color: entity.color,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }

  // Convert from Model to Entity
  Bank toEntity() {
    return Bank(
      id: id,
      name: name,
      logoUrl: logoUrl,
      color: color,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  // Copy with method for updates
  BankModel copyWith({
    String? id,
    String? name,
    String? logoUrl,
    String? color,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return BankModel(
      id: id ?? this.id,
      name: name ?? this.name,
      logoUrl: logoUrl ?? this.logoUrl,
      color: color ?? this.color,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        logoUrl,
        color,
        createdAt,
        updatedAt,
      ];
}
