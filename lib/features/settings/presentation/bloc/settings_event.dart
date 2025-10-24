import 'package:equatable/equatable.dart';
import '../../domain/entities/financial_settings.dart';

abstract class SettingsEvent extends Equatable {
  const SettingsEvent();

  @override
  List<Object?> get props => [];
}

class LoadSettings extends SettingsEvent {}

class UpdateBudgetSettings extends SettingsEvent {
  final double monthlyBudget;
  final double warningThreshold;
  final double criticalThreshold;

  const UpdateBudgetSettings({
    required this.monthlyBudget,
    required this.warningThreshold,
    required this.criticalThreshold,
  });

  @override
  List<Object?> get props => [monthlyBudget, warningThreshold, criticalThreshold];
}

class UpdateSavingsSettings extends SettingsEvent {
  final double savingsGoal;
  final double emergencyFund;

  const UpdateSavingsSettings({
    required this.savingsGoal,
    required this.emergencyFund,
  });

  @override
  List<Object?> get props => [savingsGoal, emergencyFund];
}

class UpdateNotificationSettings extends SettingsEvent {
  final bool enableBudgetAlerts;
  final bool enableDailyReminders;
  final bool enableWeeklySummary;
  final bool enableMonthlySummary;

  const UpdateNotificationSettings({
    required this.enableBudgetAlerts,
    required this.enableDailyReminders,
    required this.enableWeeklySummary,
    required this.enableMonthlySummary,
  });

  @override
  List<Object?> get props => [
        enableBudgetAlerts,
        enableDailyReminders,
        enableWeeklySummary,
        enableMonthlySummary,
      ];
}

class UpdateCurrencySettings extends SettingsEvent {
  final String currency;
  final String currencySymbol;

  const UpdateCurrencySettings({
    required this.currency,
    required this.currencySymbol,
  });

  @override
  List<Object?> get props => [currency, currencySymbol];
}

class UpdateCategoryBudget extends SettingsEvent {
  final String categoryId;
  final double budget;

  const UpdateCategoryBudget({
    required this.categoryId,
    required this.budget,
  });

  @override
  List<Object?> get props => [categoryId, budget];
}

class RemoveCategoryBudget extends SettingsEvent {
  final String categoryId;

  const RemoveCategoryBudget(this.categoryId);

  @override
  List<Object?> get props => [categoryId];
}

class UpdateAnalysisSettings extends SettingsEvent {
  final bool enableExpenseAnalysis;
  final bool enableIncomeAnalysis;
  final bool enableTrendAnalysis;

  const UpdateAnalysisSettings({
    required this.enableExpenseAnalysis,
    required this.enableIncomeAnalysis,
    required this.enableTrendAnalysis,
  });

  @override
  List<Object?> get props => [
        enableExpenseAnalysis,
        enableIncomeAnalysis,
        enableTrendAnalysis,
      ];
}

class UpdateBillingCycleDay extends SettingsEvent {
  final int day;

  const UpdateBillingCycleDay(this.day);

  @override
  List<Object?> get props => [day];
}

class UpdateSecuritySettings extends SettingsEvent {
  final bool requireBiometrics;
  final bool enableBackup;

  const UpdateSecuritySettings({
    required this.requireBiometrics,
    required this.enableBackup,
  });

  @override
  List<Object?> get props => [requireBiometrics, enableBackup];
}

class UpdateThemeSettings extends SettingsEvent {
  final bool useSystemTheme;
  final bool isDarkMode;

  const UpdateThemeSettings({
    required this.useSystemTheme,
    required this.isDarkMode,
  });

  @override
  List<Object?> get props => [useSystemTheme, isDarkMode];
}

class UpdateCompleteSettings extends SettingsEvent {
  final FinancialSettings settings;

  const UpdateCompleteSettings(this.settings);

  @override
  List<Object?> get props => [settings];
}

class ResetSettings extends SettingsEvent {}

