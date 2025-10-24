import 'package:hive/hive.dart';
import '../../domain/entities/card.dart';
import '../../domain/repositories/card_repository.dart';
import '../models/card_model.dart';

class CardRepositoryImpl implements CardRepository {
  static const String _boxName = 'cards';
  Box<CardModel>? _box;

  Future<void> init() async {
    if (_box == null || !_box!.isOpen) {
      try {
        _box = await Hive.openBox<CardModel>(_boxName);
      } catch (e) {
        // Error opening cards box
        // Si hay error, crear una caja temporal
        _box = await Hive.openBox<CardModel>('${_boxName}_temp');
      }
    }
  }

  @override
  Future<List<Card>> getAllCards() async {
    await init();
    if (_box == null || !_box!.isOpen) {
      return [];
    }
    return _box!.values.map((model) => model.toEntity()).toList();
  }

  @override
  Future<Card?> getCardById(String id) async {
    await init();
    final model = _box!.get(id);
    return model?.toEntity();
  }

  @override
  Future<List<Card>> getCardsByBank(String bankId) async {
    await init();
    final cards = _box!.values
        .where((model) => model.bankId == bankId)
        .map((model) => model.toEntity())
        .toList();
    return cards;
  }

  @override
  Future<List<Card>> getCardsByType(CardType type) async {
    await init();
    final cards = _box!.values
        .where((model) => model.typeIndex == type.index)
        .map((model) => model.toEntity())
        .toList();
    return cards;
  }

  @override
  Future<Card> createCard(Card card) async {
    await init();
    final model = CardModel.fromEntity(card);
    await _box!.put(card.id, model);
    return card;
  }

  @override
  Future<Card> updateCard(Card card) async {
    await init();
    final model = CardModel.fromEntity(card);
    await _box!.put(card.id, model);
    return card;
  }

  @override
  Future<void> deleteCard(String id) async {
    await init();
    await _box!.delete(id);
  }

  @override
  Future<List<Card>> searchCards(String query) async {
    await init();
    final cards = _box!.values
        .where((model) => 
            model.name.toLowerCase().contains(query.toLowerCase()) ||
            model.bankName.toLowerCase().contains(query.toLowerCase()))
        .map((model) => model.toEntity())
        .toList();
    return cards;
  }

  @override
  Future<double> getTotalBalance() async {
    await init();
    if (_box == null || !_box!.isOpen) {
      return 0.0;
    }
    return _box!.values.fold<double>(0.0, (sum, model) => sum + model.balance);
  }

  @override
  Future<double> getTotalAvailableCredit() async {
    await init();
    if (_box == null || !_box!.isOpen) {
      return 0.0;
    }
    return _box!.values.fold<double>(0.0, (sum, model) => sum + (model.availableCredit ?? 0.0));
  }
}
