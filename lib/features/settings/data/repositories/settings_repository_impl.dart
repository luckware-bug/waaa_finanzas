import 'package:injectable/injectable.dart';
import '../../domain/entities/financial_settings.dart';
import '../../domain/repositories/settings_repository.dart';
import '../datasources/settings_local_datasource.dart';
import '../models/financial_settings_model.dart';

@LazySingleton(as: SettingsRepository)
class SettingsRepositoryImpl implements SettingsRepository {
  final SettingsLocalDataSource _localDataSource;

  SettingsRepositoryImpl(this._localDataSource);

  @override
  Future<FinancialSettings> getSettings() async {
    try {
      final settingsModel = await _localDataSource.getSettings();
      return settingsModel.toEntity();
    } catch (e) {
      throw Exception('Error al obtener configuración: $e');
    }
  }

  @override
  Future<void> saveSettings(FinancialSettings settings) async {
    try {
      final settingsModel = FinancialSettingsModel.fromEntity(settings);
      await _localDataSource.saveSettings(settingsModel);
    } catch (e) {
      throw Exception('Error al guardar configuración: $e');
    }
  }

  @override
  Future<void> updateSettings(FinancialSettings settings) async {
    try {
      final settingsModel = FinancialSettingsModel.fromEntity(settings);
      await _localDataSource.updateSettings(settingsModel);
    } catch (e) {
      throw Exception('Error al actualizar configuración: $e');
    }
  }

  @override
  Future<void> resetSettings() async {
    try {
      await _localDataSource.resetSettings();
    } catch (e) {
      throw Exception('Error al restablecer configuración: $e');
    }
  }

  @override
  Future<void> updateCategoryBudget(String categoryId, double budget) async {
    try {
      final settings = await getSettings();
      final updatedBudgets = Map<String, double>.from(settings.categoryBudgets);
      updatedBudgets[categoryId] = budget;
      
      final updatedSettings = settings.copyWith(
        categoryBudgets: updatedBudgets,
        updatedAt: DateTime.now(),
      );
      
      await updateSettings(updatedSettings);
    } catch (e) {
      throw Exception('Error al actualizar presupuesto de categoría: $e');
    }
  }

  @override
  Future<void> removeCategoryBudget(String categoryId) async {
    try {
      final settings = await getSettings();
      final updatedBudgets = Map<String, double>.from(settings.categoryBudgets);
      updatedBudgets.remove(categoryId);
      
      final updatedSettings = settings.copyWith(
        categoryBudgets: updatedBudgets,
        updatedAt: DateTime.now(),
      );
      
      await updateSettings(updatedSettings);
    } catch (e) {
      throw Exception('Error al eliminar presupuesto de categoría: $e');
    }
  }
}

