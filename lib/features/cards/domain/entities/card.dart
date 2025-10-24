import 'package:equatable/equatable.dart';

enum CardType {
  debit,
  credit,
  prepaid,
}

enum CardStatus {
  active,
  inactive,
  blocked,
  expired,
}

class Card extends Equatable {
  final String id;
  final String name;
  final String bankId;
  final String bankName;
  final CardType type;
  final CardStatus status;
  final String? cardNumber; // Solo últimos 4 dígitos para seguridad
  final double balance;
  final double? creditLimit; // Solo para tarjetas de crédito
  final double? availableCredit; // Solo para tarjetas de crédito
  final DateTime? expiryDate;
  final String? color;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Card({
    required this.id,
    required this.name,
    required this.bankId,
    required this.bankName,
    required this.type,
    required this.status,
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

  // Método para obtener el tipo de tarjeta como string
  String get typeString {
    switch (type) {
      case CardType.debit:
        return 'Débito';
      case CardType.credit:
        return 'Crédito';
      case CardType.prepaid:
        return 'Prepago';
    }
  }

  // Método para obtener el estado como string
  String get statusString {
    switch (status) {
      case CardStatus.active:
        return 'Activa';
      case CardStatus.inactive:
        return 'Inactiva';
      case CardStatus.blocked:
        return 'Bloqueada';
      case CardStatus.expired:
        return 'Expirada';
    }
  }

  // Método para obtener el saldo disponible (balance para débito, availableCredit para crédito)
  double get availableBalance {
    switch (type) {
      case CardType.debit:
      case CardType.prepaid:
        return balance;
      case CardType.credit:
        return availableCredit ?? 0.0;
    }
  }

  @override
  List<Object?> get props => [
        id,
        name,
        bankId,
        bankName,
        type,
        status,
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
