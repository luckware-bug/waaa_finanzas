class AppConstants {
  // App Info
  static const String appName = 'Waaa! Finanzas';
  static const String appVersion = '1.0.0';
  
  // Currency
  static const String defaultCurrency = 'PEN';
  static const String currencySymbol = 'S/';
  
  // Database
  static const String databaseName = 'waaa_finanzas.db';
  static const int databaseVersion = 1;
  
  // Hive Box Names
  static const String transactionsBox = 'transactions_box';
  static const String categoriesBox = 'categories_box';
  static const String settingsBox = 'settings_box';
  static const String userBox = 'user_box';
  
  // Default Categories
  static const List<String> defaultCategories = [
    'Alimentación',
    'Transporte',
    'Salud',
    'Ocio',
    'Educación',
    'Ropa',
    'Hogar',
    'Servicios',
    'Otros',
  ];

  // Dual Purpose Categories (can be used for both income and expenses)
  static const List<String> dualPurposeCategories = [
    'Apuestas',
    'Inversiones',
    'Ventas',
    'Reembolsos',
  ];
  
  // Chart Colors
  static const List<int> chartColors = [
    0xFF2196F3, // Blue
    0xFF4CAF50, // Green
    0xFFFF9800, // Orange
    0xFFE91E63, // Pink
    0xFF9C27B0, // Purple
    0xFF00BCD4, // Cyan
    0xFF795548, // Brown
    0xFF607D8B, // Blue Grey
    0xFFF44336, // Red
  ];

  // Helper method to create dual purpose category
  static Map<String, dynamic> createDualPurposeCategory({
    required String name,
    required String icon,
    required int color,
  }) {
    return {
      'name': name,
      'icon': icon,
      'color': color,
      'type': 'both', // Special type for dual purpose
      'isIncome': true,
      'isExpense': true,
    };
  }
}
