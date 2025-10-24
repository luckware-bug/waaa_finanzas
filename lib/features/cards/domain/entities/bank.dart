import 'package:equatable/equatable.dart';

class Bank extends Equatable {
  final String id;
  final String name;
  final String? logoUrl;
  final String? color;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Bank({
    required this.id,
    required this.name,
    this.logoUrl,
    this.color,
    required this.createdAt,
    required this.updatedAt,
  });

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
