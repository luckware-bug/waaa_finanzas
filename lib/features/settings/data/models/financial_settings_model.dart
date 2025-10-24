import 'package:hive/hive.dart';
import '../../domain/entities/financial_settings.dart';

// TypeAdapter personalizado para FinancialSettingsModel
class FinancialSettingsModelAdapter extends TypeAdapter<FinancialSettingsModel> {
  @override
  final int typeId = 3;

  @override
  FinancialSettingsModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };

    // Manejo seguro de conversiones
    double parseDouble(dynamic value, double defaultValue) {
      if (value == null) return defaultValue;
      if (value is double) return value;
      if (value is int) return value.toDouble();
      if (value is String) return double.tryParse(value) ?? defaultValue;
      return defaultValue;
    }

    int parseInt(dynamic value, int defaultValue) {
      if (value == null) return defaultValue;
      if (value is int) return value;
      if (value is String) return int.tryParse(value) ?? defaultValue;
      return defaultValue;
    }

    bool parseBool(dynamic value, bool defaultValue) {
      if (value == null) return defaultValue;
      if (value is bool) return value;
      return defaultValue;
    }

    Map<String, double> parseCategoryBudgets(dynamic value) {
      if (value == null) return {};
      if (value is Map) {
        return Map<String, double>.from(
          value.map((key, val) => MapEntry(
            key.toString(),
            parseDouble(val, 0.0),
          )),
        );
      }
      return {};
    }

    return FinancialSettingsModel(
      monthlyBudget: parseDouble(fields[0], 0.0),
      warningThreshold: parseDouble(fields[1], 70.0),
      criticalThreshold: parseDouble(fields[2], 90.0),
      savingsGoal: parseDouble(fields[3], 0.0),
      emergencyFund: parseDouble(fields[4], 0.0),
      enableBudgetAlerts: parseBool(fields[5], true),
      enableDailyReminders: parseBool(fields[6], false),
      enableWeeklySummary: parseBool(fields[7], true),
      enableMonthlySummary: parseBool(fields[8], true),
      categoryBudgets: parseCategoryBudgets(fields[9]),
      currency: fields[10]?.toString() ?? 'USD',
      currencySymbol: fields[11]?.toString() ?? '\$',
      enableExpenseAnalysis: parseBool(fields[12], true),
      enableIncomeAnalysis: parseBool(fields[13], true),
      enableTrendAnalysis: parseBool(fields[14], true),
      billingCycleDay: parseInt(fields[15], 1),
      requireBiometrics: parseBool(fields[16], false),
      enableBackup: parseBool(fields[17], true),
      useSystemTheme: parseBool(fields[18], true),
      isDarkMode: parseBool(fields[19], false),
      createdAt: fields[20] as DateTime? ?? DateTime.now(),
      updatedAt: fields[21] as DateTime? ?? DateTime.now(),
    );
  }

  @override
  void write(BinaryWriter writer, FinancialSettingsModel obj) {
    writer
      ..writeByte(22)
      ..writeByte(0)
      ..write(obj.monthlyBudget)
      ..writeByte(1)
      ..write(obj.warningThreshold)
      ..writeByte(2)
      ..write(obj.criticalThreshold)
      ..writeByte(3)
      ..write(obj.savingsGoal)
      ..writeByte(4)
      ..write(obj.emergencyFund)
      ..writeByte(5)
      ..write(obj.enableBudgetAlerts)
      ..writeByte(6)
      ..write(obj.enableDailyReminders)
      ..writeByte(7)
      ..write(obj.enableWeeklySummary)
      ..writeByte(8)
      ..write(obj.enableMonthlySummary)
      ..writeByte(9)
      ..write(obj.categoryBudgets)
      ..writeByte(10)
      ..write(obj.currency)
      ..writeByte(11)
      ..write(obj.currencySymbol)
      ..writeByte(12)
      ..write(obj.enableExpenseAnalysis)
      ..writeByte(13)
      ..write(obj.enableIncomeAnalysis)
      ..writeByte(14)
      ..write(obj.enableTrendAnalysis)
      ..writeByte(15)
      ..write(obj.billingCycleDay)
      ..writeByte(16)
      ..write(obj.requireBiometrics)
      ..writeByte(17)
      ..write(obj.enableBackup)
      ..writeByte(18)
      ..write(obj.useSystemTheme)
      ..writeByte(19)
      ..write(obj.isDarkMode)
      ..writeByte(20)
      ..write(obj.createdAt)
      ..writeByte(21)
      ..write(obj.updatedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FinancialSettingsModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class FinancialSettingsModel extends FinancialSettings {
  const FinancialSettingsModel({
    required super.monthlyBudget,
    required super.warningThreshold,
    required super.criticalThreshold,
    required super.savingsGoal,
    required super.emergencyFund,
    required super.enableBudgetAlerts,
    required super.enableDailyReminders,
    required super.enableWeeklySummary,
    required super.enableMonthlySummary,
    required super.categoryBudgets,
    required super.currency,
    required super.currencySymbol,
    required super.enableExpenseAnalysis,
    required super.enableIncomeAnalysis,
    required super.enableTrendAnalysis,
    required super.billingCycleDay,
    required super.requireBiometrics,
    required super.enableBackup,
    required super.useSystemTheme,
    required super.isDarkMode,
    required super.createdAt,
    required super.updatedAt,
  });

  factory FinancialSettingsModel.fromEntity(FinancialSettings entity) {
    return FinancialSettingsModel(
      monthlyBudget: entity.monthlyBudget,
      warningThreshold: entity.warningThreshold,
      criticalThreshold: entity.criticalThreshold,
      savingsGoal: entity.savingsGoal,
      emergencyFund: entity.emergencyFund,
      enableBudgetAlerts: entity.enableBudgetAlerts,
      enableDailyReminders: entity.enableDailyReminders,
      enableWeeklySummary: entity.enableWeeklySummary,
      enableMonthlySummary: entity.enableMonthlySummary,
      categoryBudgets: entity.categoryBudgets,
      currency: entity.currency,
      currencySymbol: entity.currencySymbol,
      enableExpenseAnalysis: entity.enableExpenseAnalysis,
      enableIncomeAnalysis: entity.enableIncomeAnalysis,
      enableTrendAnalysis: entity.enableTrendAnalysis,
      billingCycleDay: entity.billingCycleDay,
      requireBiometrics: entity.requireBiometrics,
      enableBackup: entity.enableBackup,
      useSystemTheme: entity.useSystemTheme,
      isDarkMode: entity.isDarkMode,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }

  FinancialSettings toEntity() {
    return FinancialSettings(
      monthlyBudget: monthlyBudget,
      warningThreshold: warningThreshold,
      criticalThreshold: criticalThreshold,
      savingsGoal: savingsGoal,
      emergencyFund: emergencyFund,
      enableBudgetAlerts: enableBudgetAlerts,
      enableDailyReminders: enableDailyReminders,
      enableWeeklySummary: enableWeeklySummary,
      enableMonthlySummary: enableMonthlySummary,
      categoryBudgets: categoryBudgets,
      currency: currency,
      currencySymbol: currencySymbol,
      enableExpenseAnalysis: enableExpenseAnalysis,
      enableIncomeAnalysis: enableIncomeAnalysis,
      enableTrendAnalysis: enableTrendAnalysis,
      billingCycleDay: billingCycleDay,
      requireBiometrics: requireBiometrics,
      enableBackup: enableBackup,
      useSystemTheme: useSystemTheme,
      isDarkMode: isDarkMode,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  @override
  FinancialSettingsModel copyWith({
    double? monthlyBudget,
    double? warningThreshold,
    double? criticalThreshold,
    double? savingsGoal,
    double? emergencyFund,
    bool? enableBudgetAlerts,
    bool? enableDailyReminders,
    bool? enableWeeklySummary,
    bool? enableMonthlySummary,
    Map<String, double>? categoryBudgets,
    String? currency,
    String? currencySymbol,
    bool? enableExpenseAnalysis,
    bool? enableIncomeAnalysis,
    bool? enableTrendAnalysis,
    int? billingCycleDay,
    bool? requireBiometrics,
    bool? enableBackup,
    bool? useSystemTheme,
    bool? isDarkMode,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return FinancialSettingsModel(
      monthlyBudget: monthlyBudget ?? this.monthlyBudget,
      warningThreshold: warningThreshold ?? this.warningThreshold,
      criticalThreshold: criticalThreshold ?? this.criticalThreshold,
      savingsGoal: savingsGoal ?? this.savingsGoal,
      emergencyFund: emergencyFund ?? this.emergencyFund,
      enableBudgetAlerts: enableBudgetAlerts ?? this.enableBudgetAlerts,
      enableDailyReminders: enableDailyReminders ?? this.enableDailyReminders,
      enableWeeklySummary: enableWeeklySummary ?? this.enableWeeklySummary,
      enableMonthlySummary: enableMonthlySummary ?? this.enableMonthlySummary,
      categoryBudgets: categoryBudgets ?? this.categoryBudgets,
      currency: currency ?? this.currency,
      currencySymbol: currencySymbol ?? this.currencySymbol,
      enableExpenseAnalysis: enableExpenseAnalysis ?? this.enableExpenseAnalysis,
      enableIncomeAnalysis: enableIncomeAnalysis ?? this.enableIncomeAnalysis,
      enableTrendAnalysis: enableTrendAnalysis ?? this.enableTrendAnalysis,
      billingCycleDay: billingCycleDay ?? this.billingCycleDay,
      requireBiometrics: requireBiometrics ?? this.requireBiometrics,
      enableBackup: enableBackup ?? this.enableBackup,
      useSystemTheme: useSystemTheme ?? this.useSystemTheme,
      isDarkMode: isDarkMode ?? this.isDarkMode,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

