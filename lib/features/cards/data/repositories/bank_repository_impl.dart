import 'package:hive/hive.dart';
import '../../domain/entities/bank.dart';
import '../../domain/repositories/bank_repository.dart';
import '../models/bank_model.dart';

class BankRepositoryImpl implements BankRepository {
  static const String _boxName = 'banks';
  Box<BankModel>? _box;

  Future<void> init() async {
    if (_box == null || !_box!.isOpen) {
      try {
        _box = await Hive.openBox<BankModel>(_boxName);
      } catch (e) {
        // Error opening banks box
        // Si hay error, crear una caja temporal
        _box = await Hive.openBox<BankModel>('${_boxName}_temp');
      }
    }
  }

  @override
  Future<List<Bank>> getAllBanks() async {
    await init();
    return _box!.values.map((model) => model.toEntity()).toList();
  }

  @override
  Future<Bank?> getBankById(String id) async {
    await init();
    final model = _box!.get(id);
    return model?.toEntity();
  }

  @override
  Future<Bank> createBank(Bank bank) async {
    await init();
    final model = BankModel.fromEntity(bank);
    await _box!.put(bank.id, model);
    return bank;
  }

  @override
  Future<Bank> updateBank(Bank bank) async {
    await init();
    final model = BankModel.fromEntity(bank);
    await _box!.put(bank.id, model);
    return bank;
  }

  @override
  Future<void> deleteBank(String id) async {
    await init();
    await _box!.delete(id);
  }

  @override
  Future<List<Bank>> searchBanks(String query) async {
    await init();
    final banks = _box!.values
        .where((model) => 
            model.name.toLowerCase().contains(query.toLowerCase()))
        .map((model) => model.toEntity())
        .toList();
    return banks;
  }
}
