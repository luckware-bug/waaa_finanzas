import 'package:hive/hive.dart';
import 'package:injectable/injectable.dart';
import '../models/financial_settings_model.dart';
import '../../../../core/constants/app_constants.dart';

abstract class SettingsLocalDataSource {
  Future<void> init();
  Future<FinancialSettingsModel> getSettings();
  Future<void> saveSettings(FinancialSettingsModel settings);
  Future<void> updateSettings(FinancialSettingsModel settings);
  Future<void> resetSettings();
}

@LazySingleton(as: SettingsLocalDataSource)
class SettingsLocalDataSourceImpl implements SettingsLocalDataSource {
  late Box<FinancialSettingsModel> _settingsBox;
  static const String _settingsKey = 'financial_settings';

  @override
  Future<void> init() async {
    try {
      _settingsBox = await Hive.openBox<FinancialSettingsModel>(
        AppConstants.settingsBox,
      );
      
      // Si no hay configuración, crear una por defecto
      if (_settingsBox.isEmpty) {
        await _createDefaultSettings();
      }
    } catch (e) {
      print('Error al abrir configuración: $e');
      try {
        await _settingsBox.close();
      } catch (_) {}
      await Hive.deleteBoxFromDisk(AppConstants.settingsBox);
      _settingsBox = await Hive.openBox<FinancialSettingsModel>(
        AppConstants.settingsBox,
      );
      await _createDefaultSettings();
    }
  }

  Future<void> _createDefaultSettings() async {
    final defaultSettings = FinancialSettingsModel(
      monthlyBudget: 0.0,
      warningThreshold: 70.0,
      criticalThreshold: 90.0,
      savingsGoal: 0.0,
      emergencyFund: 0.0,
      enableBudgetAlerts: true,
      enableDailyReminders: false,
      enableWeeklySummary: true,
      enableMonthlySummary: true,
      categoryBudgets: const {},
      currency: 'USD',
      currencySymbol: '\$',
      enableExpenseAnalysis: true,
      enableIncomeAnalysis: true,
      enableTrendAnalysis: true,
      billingCycleDay: 1,
      requireBiometrics: false,
      enableBackup: true,
      useSystemTheme: false,
      isDarkMode: false,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    await _settingsBox.put(_settingsKey, defaultSettings);
  }

  @override
  Future<FinancialSettingsModel> getSettings() async {
    final settings = _settingsBox.get(_settingsKey);
    if (settings == null) {
      await _createDefaultSettings();
      return _settingsBox.get(_settingsKey)!;
    }
    return settings;
  }

  @override
  Future<void> saveSettings(FinancialSettingsModel settings) async {
    await _settingsBox.put(_settingsKey, settings);
  }

  @override
  Future<void> updateSettings(FinancialSettingsModel settings) async {
    final updatedSettings = settings.copyWith(
      updatedAt: DateTime.now(),
    );
    await _settingsBox.put(_settingsKey, updatedSettings);
  }

  @override
  Future<void> resetSettings() async {
    await _settingsBox.clear();
    await _createDefaultSettings();
  }
}

