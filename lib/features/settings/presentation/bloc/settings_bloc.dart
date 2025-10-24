import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../domain/repositories/settings_repository.dart';
import 'settings_event.dart';
import 'settings_state.dart';

@injectable
class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  final SettingsRepository _repository;

  SettingsBloc(this._repository) : super(SettingsInitial()) {
    on<LoadSettings>(_onLoadSettings);
    on<UpdateBudgetSettings>(_onUpdateBudgetSettings);
    on<UpdateSavingsSettings>(_onUpdateSavingsSettings);
    on<UpdateNotificationSettings>(_onUpdateNotificationSettings);
    on<UpdateCurrencySettings>(_onUpdateCurrencySettings);
    on<UpdateCategoryBudget>(_onUpdateCategoryBudget);
    on<RemoveCategoryBudget>(_onRemoveCategoryBudget);
    on<UpdateAnalysisSettings>(_onUpdateAnalysisSettings);
    on<UpdateBillingCycleDay>(_onUpdateBillingCycleDay);
    on<UpdateSecuritySettings>(_onUpdateSecuritySettings);
    on<UpdateThemeSettings>(_onUpdateThemeSettings);
    on<UpdateCompleteSettings>(_onUpdateCompleteSettings);
    on<ResetSettings>(_onResetSettings);
  }

  Future<void> _onLoadSettings(
    LoadSettings event,
    Emitter<SettingsState> emit,
  ) async {
    try {
      emit(SettingsLoading());
      final settings = await _repository.getSettings();
      emit(SettingsLoaded(settings));
    } catch (e) {
      emit(SettingsError('Error al cargar configuración: ${e.toString()}'));
    }
  }

  Future<void> _onUpdateBudgetSettings(
    UpdateBudgetSettings event,
    Emitter<SettingsState> emit,
  ) async {
    try {
      final currentState = state;
      if (currentState is! SettingsLoaded) return;

      emit(SettingsUpdating(currentState.settings));

      final updatedSettings = currentState.settings.copyWith(
        monthlyBudget: event.monthlyBudget,
        warningThreshold: event.warningThreshold,
        criticalThreshold: event.criticalThreshold,
        updatedAt: DateTime.now(),
      );

      await _repository.updateSettings(updatedSettings);
      emit(SettingsUpdated(updatedSettings, 'Presupuesto actualizado'));
      emit(SettingsLoaded(updatedSettings));
    } catch (e) {
      emit(SettingsError('Error al actualizar presupuesto: ${e.toString()}'));
    }
  }

  Future<void> _onUpdateSavingsSettings(
    UpdateSavingsSettings event,
    Emitter<SettingsState> emit,
  ) async {
    try {
      final currentState = state;
      if (currentState is! SettingsLoaded) return;

      emit(SettingsUpdating(currentState.settings));

      final updatedSettings = currentState.settings.copyWith(
        savingsGoal: event.savingsGoal,
        emergencyFund: event.emergencyFund,
        updatedAt: DateTime.now(),
      );

      await _repository.updateSettings(updatedSettings);
      emit(SettingsUpdated(updatedSettings, 'Metas de ahorro actualizadas'));
      emit(SettingsLoaded(updatedSettings));
    } catch (e) {
      emit(SettingsError('Error al actualizar metas de ahorro: ${e.toString()}'));
    }
  }

  Future<void> _onUpdateNotificationSettings(
    UpdateNotificationSettings event,
    Emitter<SettingsState> emit,
  ) async {
    try {
      final currentState = state;
      if (currentState is! SettingsLoaded) return;

      emit(SettingsUpdating(currentState.settings));

      final updatedSettings = currentState.settings.copyWith(
        enableBudgetAlerts: event.enableBudgetAlerts,
        enableDailyReminders: event.enableDailyReminders,
        enableWeeklySummary: event.enableWeeklySummary,
        enableMonthlySummary: event.enableMonthlySummary,
        updatedAt: DateTime.now(),
      );

      await _repository.updateSettings(updatedSettings);
      emit(SettingsUpdated(updatedSettings, 'Notificaciones actualizadas'));
      emit(SettingsLoaded(updatedSettings));
    } catch (e) {
      emit(SettingsError('Error al actualizar notificaciones: ${e.toString()}'));
    }
  }

  Future<void> _onUpdateCurrencySettings(
    UpdateCurrencySettings event,
    Emitter<SettingsState> emit,
  ) async {
    try {
      final currentState = state;
      if (currentState is! SettingsLoaded) return;

      emit(SettingsUpdating(currentState.settings));

      final updatedSettings = currentState.settings.copyWith(
        currency: event.currency,
        currencySymbol: event.currencySymbol,
        updatedAt: DateTime.now(),
      );

      await _repository.updateSettings(updatedSettings);
      emit(SettingsUpdated(updatedSettings, 'Divisa actualizada'));
      emit(SettingsLoaded(updatedSettings));
    } catch (e) {
      emit(SettingsError('Error al actualizar divisa: ${e.toString()}'));
    }
  }

  Future<void> _onUpdateCategoryBudget(
    UpdateCategoryBudget event,
    Emitter<SettingsState> emit,
  ) async {
    try {
      final currentState = state;
      if (currentState is! SettingsLoaded) return;

      emit(SettingsUpdating(currentState.settings));

      await _repository.updateCategoryBudget(event.categoryId, event.budget);
      
      final updatedSettings = await _repository.getSettings();
      emit(SettingsUpdated(updatedSettings, 'Presupuesto de categoría actualizado'));
      emit(SettingsLoaded(updatedSettings));
    } catch (e) {
      emit(SettingsError('Error al actualizar presupuesto de categoría: ${e.toString()}'));
    }
  }

  Future<void> _onRemoveCategoryBudget(
    RemoveCategoryBudget event,
    Emitter<SettingsState> emit,
  ) async {
    try {
      final currentState = state;
      if (currentState is! SettingsLoaded) return;

      emit(SettingsUpdating(currentState.settings));

      await _repository.removeCategoryBudget(event.categoryId);
      
      final updatedSettings = await _repository.getSettings();
      emit(SettingsUpdated(updatedSettings, 'Presupuesto de categoría eliminado'));
      emit(SettingsLoaded(updatedSettings));
    } catch (e) {
      emit(SettingsError('Error al eliminar presupuesto de categoría: ${e.toString()}'));
    }
  }

  Future<void> _onUpdateAnalysisSettings(
    UpdateAnalysisSettings event,
    Emitter<SettingsState> emit,
  ) async {
    try {
      final currentState = state;
      if (currentState is! SettingsLoaded) return;

      emit(SettingsUpdating(currentState.settings));

      final updatedSettings = currentState.settings.copyWith(
        enableExpenseAnalysis: event.enableExpenseAnalysis,
        enableIncomeAnalysis: event.enableIncomeAnalysis,
        enableTrendAnalysis: event.enableTrendAnalysis,
        updatedAt: DateTime.now(),
      );

      await _repository.updateSettings(updatedSettings);
      emit(SettingsUpdated(updatedSettings, 'Configuración de análisis actualizada'));
      emit(SettingsLoaded(updatedSettings));
    } catch (e) {
      emit(SettingsError('Error al actualizar configuración de análisis: ${e.toString()}'));
    }
  }

  Future<void> _onUpdateBillingCycleDay(
    UpdateBillingCycleDay event,
    Emitter<SettingsState> emit,
  ) async {
    try {
      final currentState = state;
      if (currentState is! SettingsLoaded) return;

      emit(SettingsUpdating(currentState.settings));

      final updatedSettings = currentState.settings.copyWith(
        billingCycleDay: event.day,
        updatedAt: DateTime.now(),
      );

      await _repository.updateSettings(updatedSettings);
      emit(SettingsUpdated(updatedSettings, 'Día de facturación actualizado'));
      emit(SettingsLoaded(updatedSettings));
    } catch (e) {
      emit(SettingsError('Error al actualizar día de facturación: ${e.toString()}'));
    }
  }

  Future<void> _onUpdateSecuritySettings(
    UpdateSecuritySettings event,
    Emitter<SettingsState> emit,
  ) async {
    try {
      final currentState = state;
      if (currentState is! SettingsLoaded) return;

      emit(SettingsUpdating(currentState.settings));

      final updatedSettings = currentState.settings.copyWith(
        requireBiometrics: event.requireBiometrics,
        enableBackup: event.enableBackup,
        updatedAt: DateTime.now(),
      );

      await _repository.updateSettings(updatedSettings);
      emit(SettingsUpdated(updatedSettings, 'Configuración de seguridad actualizada'));
      emit(SettingsLoaded(updatedSettings));
    } catch (e) {
      emit(SettingsError('Error al actualizar configuración de seguridad: ${e.toString()}'));
    }
  }

  Future<void> _onUpdateThemeSettings(
    UpdateThemeSettings event,
    Emitter<SettingsState> emit,
  ) async {
    try {
      final currentState = state;
      if (currentState is! SettingsLoaded) return;

      emit(SettingsUpdating(currentState.settings));

      final updatedSettings = currentState.settings.copyWith(
        useSystemTheme: event.useSystemTheme,
        isDarkMode: event.isDarkMode,
        updatedAt: DateTime.now(),
      );

      await _repository.updateSettings(updatedSettings);
      emit(SettingsUpdated(updatedSettings, 'Configuración de tema actualizada'));
      emit(SettingsLoaded(updatedSettings));
    } catch (e) {
      emit(SettingsError('Error al actualizar configuración de tema: ${e.toString()}'));
    }
  }

  Future<void> _onUpdateCompleteSettings(
    UpdateCompleteSettings event,
    Emitter<SettingsState> emit,
  ) async {
    try {
      emit(SettingsUpdating(event.settings));

      final updatedSettings = event.settings.copyWith(
        updatedAt: DateTime.now(),
      );

      await _repository.updateSettings(updatedSettings);
      emit(SettingsUpdated(updatedSettings));
      emit(SettingsLoaded(updatedSettings));
    } catch (e) {
      emit(SettingsError('Error al actualizar configuración: ${e.toString()}'));
    }
  }

  Future<void> _onResetSettings(
    ResetSettings event,
    Emitter<SettingsState> emit,
  ) async {
    try {
      emit(SettingsLoading());
      await _repository.resetSettings();
      final settings = await _repository.getSettings();
      emit(SettingsUpdated(settings, 'Configuración restablecida'));
      emit(SettingsLoaded(settings));
    } catch (e) {
      emit(SettingsError('Error al restablecer configuración: ${e.toString()}'));
    }
  }
}

