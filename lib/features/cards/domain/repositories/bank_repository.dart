import '../../domain/entities/bank.dart';

abstract class BankRepository {
  Future<List<Bank>> getAllBanks();
  Future<Bank?> getBankById(String id);
  Future<Bank> createBank(Bank bank);
  Future<Bank> updateBank(Bank bank);
  Future<void> deleteBank(String id);
  Future<List<Bank>> searchBanks(String query);
}
