import 'package:flutter/material.dart';
import '../../features/settings/domain/entities/financial_settings.dart';

class ThemeProvider extends ChangeNotifier {
  bool _isDarkMode = false;
  bool _useSystemTheme = false;

  bool get isDarkMode => _isDarkMode;
  bool get useSystemTheme => _useSystemTheme;

  ThemeMode get themeMode {
    if (_useSystemTheme) {
      return ThemeMode.system;
    }
    return _isDarkMode ? ThemeMode.dark : ThemeMode.light;
  }

  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
  }

  void setDarkMode(bool isDark) {
    _isDarkMode = isDark;
    notifyListeners();
  }

  void setUseSystemTheme(bool useSystem) {
    _useSystemTheme = useSystem;
    notifyListeners();
  }

  void updateFromSettings(FinancialSettings settings) {
    final newUseSystemTheme = settings.useSystemTheme;
    final newIsDarkMode = settings.isDarkMode;
    
    // Solo actualizar si hay cambios para evitar reconstrucciones innecesarias
    if (_useSystemTheme != newUseSystemTheme || _isDarkMode != newIsDarkMode) {
      _useSystemTheme = newUseSystemTheme;
      _isDarkMode = newIsDarkMode;
      notifyListeners();
    }
  }

  /// Obtiene el tema actual basado en la configuración del sistema
  bool getCurrentTheme(BuildContext context) {
    if (_useSystemTheme) {
      return MediaQuery.of(context).platformBrightness == Brightness.dark;
    }
    return _isDarkMode;
  }
}
