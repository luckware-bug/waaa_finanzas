import '../../domain/entities/card.dart';

abstract class CardRepository {
  Future<List<Card>> getAllCards();
  Future<Card?> getCardById(String id);
  Future<List<Card>> getCardsByBank(String bankId);
  Future<List<Card>> getCardsByType(CardType type);
  Future<Card> createCard(Card card);
  Future<Card> updateCard(Card card);
  Future<void> deleteCard(String id);
  Future<List<Card>> searchCards(String query);
  Future<double> getTotalBalance();
  Future<double> getTotalAvailableCredit();
}
