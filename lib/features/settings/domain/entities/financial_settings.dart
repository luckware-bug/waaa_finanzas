import 'package:equatable/equatable.dart';

/// Configuración financiera del usuario
class FinancialSettings extends Equatable {
  // Límites de gastos
  final double monthlyBudget; // Presupuesto mensual
  final double warningThreshold; // Porcentaje para advertencia (ej: 70%)
  final double criticalThreshold; // Porcentaje para crítico (ej: 90%)
  
  // Metas de ahorro
  final double savingsGoal; // Meta de ahorro mensual
  final double emergencyFund; // Fondo de emergencia objetivo
  
  // Configuración de notificaciones
  final bool enableBudgetAlerts; // Alertas de presupuesto
  final bool enableDailyReminders; // Recordatorios diarios
  final bool enableWeeklySummary; // Resumen semanal
  final bool enableMonthlySummary; // Resumen mensual
  
  // Configuración de categorías
  final Map<String, double> categoryBudgets; // Presupuesto por categoría
  
  // Configuración de divisas
  final String currency; // Moneda (USD, EUR, MXN, etc.)
  final String currencySymbol; // Símbolo ($, €, etc.)
  
  // Configuración de análisis
  final bool enableExpenseAnalysis; // Análisis de gastos
  final bool enableIncomeAnalysis; // Análisis de ingresos
  final bool enableTrendAnalysis; // Análisis de tendencias
  
  // Fecha de inicio del ciclo de facturación
  final int billingCycleDay; // Día del mes (1-31)
  
  // Configuración de seguridad
  final bool requireBiometrics; // Requiere biométricos
  final bool enableBackup; // Backup automático
  
  // Configuración de tema
  final bool useSystemTheme; // Usar tema del sistema
  final bool isDarkMode; // Modo oscuro (solo si useSystemTheme es false)
  
  final DateTime createdAt;
  final DateTime updatedAt;

  const FinancialSettings({
    this.monthlyBudget = 0.0,
    this.warningThreshold = 70.0,
    this.criticalThreshold = 90.0,
    this.savingsGoal = 0.0,
    this.emergencyFund = 0.0,
    this.enableBudgetAlerts = true,
    this.enableDailyReminders = false,
    this.enableWeeklySummary = true,
    this.enableMonthlySummary = true,
    this.categoryBudgets = const {},
    this.currency = 'USD',
    this.currencySymbol = '\$',
    this.enableExpenseAnalysis = true,
    this.enableIncomeAnalysis = true,
    this.enableTrendAnalysis = true,
    this.billingCycleDay = 1,
    this.requireBiometrics = false,
    this.enableBackup = true,
    this.useSystemTheme = false,
    this.isDarkMode = false,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Calcula el monto de advertencia basado en el presupuesto mensual
  double get warningAmount => monthlyBudget * (warningThreshold / 100);

  /// Calcula el monto crítico basado en el presupuesto mensual
  double get criticalAmount => monthlyBudget * (criticalThreshold / 100);

  /// Verifica si un gasto está dentro del presupuesto
  BudgetStatus getBudgetStatus(double currentExpenses) {
    if (monthlyBudget == 0) return BudgetStatus.noBudget;
    
    final percentage = (currentExpenses / monthlyBudget) * 100;
    
    if (percentage >= criticalThreshold) {
      return BudgetStatus.critical;
    } else if (percentage >= warningThreshold) {
      return BudgetStatus.warning;
    } else {
      return BudgetStatus.good;
    }
  }

  /// Calcula el porcentaje de gasto actual
  double getExpensePercentage(double currentExpenses) {
    if (monthlyBudget == 0) return 0;
    return (currentExpenses / monthlyBudget) * 100;
  }

  /// Calcula cuánto queda del presupuesto
  double getRemainingBudget(double currentExpenses) {
    return monthlyBudget - currentExpenses;
  }

  @override
  List<Object?> get props => [
        monthlyBudget,
        warningThreshold,
        criticalThreshold,
        savingsGoal,
        emergencyFund,
        enableBudgetAlerts,
        enableDailyReminders,
        enableWeeklySummary,
        enableMonthlySummary,
        categoryBudgets,
        currency,
        currencySymbol,
        enableExpenseAnalysis,
        enableIncomeAnalysis,
        enableTrendAnalysis,
        billingCycleDay,
        requireBiometrics,
        enableBackup,
        useSystemTheme,
        isDarkMode,
        createdAt,
        updatedAt,
      ];

  FinancialSettings copyWith({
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
    return FinancialSettings(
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

/// Estado del presupuesto
enum BudgetStatus {
  noBudget, // No hay presupuesto configurado
  good, // Dentro del presupuesto
  warning, // Cerca del límite
  critical, // Excediendo o muy cerca del límite
}

