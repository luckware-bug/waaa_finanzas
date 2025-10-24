import '../entities/financial_settings.dart';

abstract class SettingsRepository {
  Future<FinancialSettings> getSettings();
  Future<void> saveSettings(FinancialSettings settings);
  Future<void> updateSettings(FinancialSettings settings);
  Future<void> resetSettings();
  Future<void> updateCategoryBudget(String categoryId, double budget);
  Future<void> removeCategoryBudget(String categoryId);
}

