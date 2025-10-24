import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../domain/entities/card.dart';
import '../../domain/repositories/card_repository.dart';

// Events
abstract class CardEvent extends Equatable {
  const CardEvent();

  @override
  List<Object?> get props => [];
}

class LoadCards extends CardEvent {}

class CreateCard extends CardEvent {
  final Card card;
  const CreateCard(this.card);
  
  @override
  List<Object?> get props => [card];
}

class UpdateCard extends CardEvent {
  final Card card;
  const UpdateCard(this.card);
  
  @override
  List<Object?> get props => [card];
}

class DeleteCard extends CardEvent {
  final String id;
  const DeleteCard(this.id);
  
  @override
  List<Object?> get props => [id];
}

class SearchCards extends CardEvent {
  final String query;
  const SearchCards(this.query);
  
  @override
  List<Object?> get props => [query];
}

class FilterCardsByType extends CardEvent {
  final CardType? type;
  const FilterCardsByType(this.type);
  
  @override
  List<Object?> get props => [type];
}

class FilterCardsByBank extends CardEvent {
  final String? bankId;
  const FilterCardsByBank(this.bankId);
  
  @override
  List<Object?> get props => [bankId];
}

// States
abstract class CardState extends Equatable {
  const CardState();

  @override
  List<Object?> get props => [];
}

class CardInitial extends CardState {}

class CardLoading extends CardState {}

class CardLoaded extends CardState {
  final List<Card> cards;
  final double totalBalance;
  final double totalAvailableCredit;
  final CardType? filteredType;
  final String? filteredBankId;
  
  const CardLoaded({
    required this.cards,
    required this.totalBalance,
    required this.totalAvailableCredit,
    this.filteredType,
    this.filteredBankId,
  });
  
  @override
  List<Object?> get props => [
    cards, 
    totalBalance, 
    totalAvailableCredit, 
    filteredType, 
    filteredBankId
  ];
}

class CardError extends CardState {
  final String message;
  const CardError(this.message);
  
  @override
  List<Object?> get props => [message];
}

// Cubit
class CardCubit extends Cubit<CardState> {
  // ignore: unused_field
  final CardRepository _cardRepository;

  CardCubit(this._cardRepository) : super(CardInitial()) {
    // Constructor temporal sin operaciones complejas
  }

  Future<void> loadCards() async {
    try {
      emit(CardLoading());
      final cards = await _cardRepository.getAllCards();
      final totalBalance = await _cardRepository.getTotalBalance();
      final totalAvailableCredit = await _cardRepository.getTotalAvailableCredit();
      
      emit(CardLoaded(
        cards: cards,
        totalBalance: totalBalance,
        totalAvailableCredit: totalAvailableCredit,
      ));
    } catch (e) {
      emit(CardError('Error al cargar las tarjetas: $e'));
    }
  }

  Future<void> createCard(Card card) async {
    try {
      emit(CardLoading());
      await _cardRepository.createCard(card);
      final cards = await _cardRepository.getAllCards();
      final totalBalance = await _cardRepository.getTotalBalance();
      final totalAvailableCredit = await _cardRepository.getTotalAvailableCredit();
      
      emit(CardLoaded(
        cards: cards,
        totalBalance: totalBalance,
        totalAvailableCredit: totalAvailableCredit,
      ));
    } catch (e) {
      emit(CardError('Error al crear la tarjeta: $e'));
    }
  }

  Future<void> updateCard(Card card) async {
    try {
      emit(CardLoading());
      await _cardRepository.updateCard(card);
      final cards = await _cardRepository.getAllCards();
      final totalBalance = await _cardRepository.getTotalBalance();
      final totalAvailableCredit = await _cardRepository.getTotalAvailableCredit();
      
      emit(CardLoaded(
        cards: cards,
        totalBalance: totalBalance,
        totalAvailableCredit: totalAvailableCredit,
      ));
    } catch (e) {
      emit(CardError('Error al actualizar la tarjeta: $e'));
    }
  }

  Future<void> deleteCard(String id) async {
    try {
      emit(CardLoading());
      await _cardRepository.deleteCard(id);
      final cards = await _cardRepository.getAllCards();
      final totalBalance = await _cardRepository.getTotalBalance();
      final totalAvailableCredit = await _cardRepository.getTotalAvailableCredit();
      
      emit(CardLoaded(
        cards: cards,
        totalBalance: totalBalance,
        totalAvailableCredit: totalAvailableCredit,
      ));
    } catch (e) {
      emit(CardError('Error al eliminar la tarjeta: $e'));
    }
  }

  Future<void> searchCards(String query) async {
    // Simulación simple sin operaciones complejas
    emit(CardLoaded(
      cards: [],
      totalBalance: 0.0,
      totalAvailableCredit: 0.0,
    ));
  }

  Future<void> filterCardsByType(CardType? type) async {
    // Simulación simple sin operaciones complejas
    emit(CardLoaded(
      cards: [],
      totalBalance: 0.0,
      totalAvailableCredit: 0.0,
      filteredType: type,
    ));
  }

  Future<void> filterCardsByBank(String? bankId) async {
    // Simulación simple sin operaciones complejas
    emit(CardLoaded(
      cards: [],
      totalBalance: 0.0,
      totalAvailableCredit: 0.0,
      filteredBankId: bankId,
    ));
  }
}
