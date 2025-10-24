import 'package:flutter/material.dart';

class FormStyles {
  // Colores base
  static const Color primaryColor = Color(0xFF3B82F6);
  static const Color errorColor = Color(0xFFEF4444);
  static const Color successColor = Color(0xFF10B981);
  
  // Colores para tema claro
  static const Color lightBackground = Color(0xFFFFFFFF);
  static const Color lightSurface = Color(0xFFF8FAFC);
  static const Color lightBorder = Color(0xFFE5E7EB);
  static const Color lightText = Color(0xFF1F2937);
  static const Color lightTextSecondary = Color(0xFF6B7280);
  static const Color lightHint = Color(0xFF9CA3AF);
  
  // Colores para tema oscuro
  static const Color darkBackground = Color(0xFF1F2937);
  static const Color darkSurface = Color(0xFF374151);
  static const Color darkBorder = Color(0xFF4B5563);
  static const Color darkText = Color(0xFFF9FAFB);
  static const Color darkTextSecondary = Color(0xFFD1D5DB);
  static const Color darkHint = Color(0xFF9CA3AF);

  /// InputDecoration estándar para campos de texto
  static InputDecoration inputDecoration({
    required BuildContext context,
    String? labelText,
    String? hintText,
    IconData? prefixIcon,
    IconData? suffixIcon,
    Widget? suffix,
    String? helperText,
    String? errorText,
    bool enabled = true,
    bool filled = true,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return InputDecoration(
      labelText: labelText,
      hintText: hintText,
      helperText: helperText,
      errorText: errorText,
      enabled: enabled,
      filled: filled,
      fillColor: isDark ? darkSurface : lightBackground,
      prefixIcon: prefixIcon != null 
          ? Icon(prefixIcon, color: isDark ? darkTextSecondary : lightTextSecondary)
          : null,
      suffixIcon: suffixIcon != null 
          ? Icon(suffixIcon, color: isDark ? darkTextSecondary : lightTextSecondary)
          : suffix,
      
      // Estilos del borde
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(
          color: isDark ? darkBorder : lightBorder,
          width: 1,
        ),
      ),
      
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(
          color: isDark ? darkBorder : lightBorder,
          width: 1,
        ),
      ),
      
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: primaryColor,
          width: 2,
        ),
      ),
      
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: errorColor,
          width: 1,
        ),
      ),
      
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: errorColor,
          width: 2,
        ),
      ),
      
      disabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(
          color: isDark ? darkBorder.withOpacity(0.5) : lightBorder.withOpacity(0.5),
          width: 1,
        ),
      ),
      
      // Estilos del texto
      labelStyle: TextStyle(
        color: isDark ? darkTextSecondary : lightTextSecondary,
        fontSize: 16,
        fontWeight: FontWeight.w500,
      ),
      
      hintStyle: TextStyle(
        color: isDark ? darkHint : lightHint,
        fontSize: 16,
      ),
      
      helperStyle: TextStyle(
        color: isDark ? darkTextSecondary : lightTextSecondary,
        fontSize: 12,
      ),
      
      errorStyle: const TextStyle(
        color: errorColor,
        fontSize: 12,
        fontWeight: FontWeight.w500,
      ),
      
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 16,
      ),
    );
  }

  /// InputDecoration para campos de búsqueda
  static InputDecoration searchDecoration({
    required BuildContext context,
    String? hintText,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return InputDecoration(
      hintText: hintText ?? 'Buscar...',
      prefixIcon: Icon(
        Icons.search,
        color: isDark ? darkTextSecondary : lightTextSecondary,
      ),
      suffixIcon: Icon(
        Icons.clear,
        color: isDark ? darkTextSecondary : lightTextSecondary,
      ),
      filled: true,
      fillColor: isDark ? darkSurface : lightSurface,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(25),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(25),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(25),
        borderSide: const BorderSide(
          color: primaryColor,
          width: 2,
        ),
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 12,
      ),
      hintStyle: TextStyle(
        color: isDark ? darkHint : lightHint,
        fontSize: 16,
      ),
    );
  }

  /// InputDecoration para campos de contraseña
  static InputDecoration passwordDecoration({
    required BuildContext context,
    String? labelText,
    String? hintText,
    String? errorText,
    bool obscureText = true,
    VoidCallback? onToggleVisibility,
  }) {
    return inputDecoration(
      context: context,
      labelText: labelText,
      hintText: hintText,
      errorText: errorText,
      prefixIcon: Icons.lock_outline,
      suffixIcon: obscureText ? Icons.visibility_off : Icons.visibility,
    ).copyWith(
      suffixIcon: IconButton(
        icon: Icon(
          obscureText ? Icons.visibility_off : Icons.visibility,
          color: Theme.of(context).brightness == Brightness.dark 
              ? darkTextSecondary 
              : lightTextSecondary,
        ),
        onPressed: onToggleVisibility,
      ),
    );
  }

  /// InputDecoration para campos de email
  static InputDecoration emailDecoration({
    required BuildContext context,
    String? labelText,
    String? hintText,
    String? errorText,
  }) {
    return inputDecoration(
      context: context,
      labelText: labelText,
      hintText: hintText,
      errorText: errorText,
      prefixIcon: Icons.email_outlined,
    );
  }

  /// InputDecoration para campos de teléfono
  static InputDecoration phoneDecoration({
    required BuildContext context,
    String? labelText,
    String? hintText,
    String? errorText,
  }) {
    return inputDecoration(
      context: context,
      labelText: labelText,
      hintText: hintText,
      errorText: errorText,
      prefixIcon: Icons.phone_outlined,
    );
  }

  /// InputDecoration para campos de fecha
  static InputDecoration dateDecoration({
    required BuildContext context,
    String? labelText,
    String? hintText,
    String? errorText,
  }) {
    return inputDecoration(
      context: context,
      labelText: labelText,
      hintText: hintText,
      errorText: errorText,
      prefixIcon: Icons.calendar_today_outlined,
      suffixIcon: Icons.date_range,
    );
  }

  /// InputDecoration para campos de ubicación
  static InputDecoration locationDecoration({
    required BuildContext context,
    String? labelText,
    String? hintText,
    String? errorText,
  }) {
    return inputDecoration(
      context: context,
      labelText: labelText,
      hintText: hintText,
      errorText: errorText,
      prefixIcon: Icons.location_on_outlined,
    );
  }

  /// InputDecoration para campos de persona
  static InputDecoration personDecoration({
    required BuildContext context,
    String? labelText,
    String? hintText,
    String? errorText,
  }) {
    return inputDecoration(
      context: context,
      labelText: labelText,
      hintText: hintText,
      errorText: errorText,
      prefixIcon: Icons.person_outline,
    );
  }

  /// InputDecoration para campos de dinero
  static InputDecoration moneyDecoration({
    required BuildContext context,
    String? labelText,
    String? hintText,
    String? errorText,
    String? prefixText,
  }) {
    return inputDecoration(
      context: context,
      labelText: labelText,
      hintText: hintText,
      errorText: errorText,
    ).copyWith(
      prefixText: prefixText,
      prefixStyle: TextStyle(
        color: Theme.of(context).brightness == Brightness.dark 
            ? darkTextSecondary 
            : lightTextSecondary,
        fontSize: 16,
        fontWeight: FontWeight.w500,
      ),
    );
  }

  /// Estilo para etiquetas de sección
  static TextStyle sectionLabelStyle(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return TextStyle(
      fontSize: 18,
      fontWeight: FontWeight.bold,
      color: isDark ? darkText : lightText,
    );
  }

  /// Estilo para descripciones de sección
  static TextStyle sectionDescriptionStyle(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return TextStyle(
      fontSize: 14,
      color: isDark ? darkTextSecondary : lightTextSecondary,
      height: 1.4,
    );
  }

  /// Estilo para etiquetas de formulario
  static TextStyle formLabelStyle(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w600,
      color: isDark ? darkText : lightText,
    );
  }

  /// Estilo para texto de ayuda
  static TextStyle helperTextStyle(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return TextStyle(
      fontSize: 12,
      color: isDark ? darkTextSecondary : lightTextSecondary,
    );
  }

  /// Estilo para texto de error
  static const TextStyle errorTextStyle = TextStyle(
    fontSize: 12,
    color: errorColor,
    fontWeight: FontWeight.w500,
  );

  /// Estilo para texto de éxito
  static const TextStyle successTextStyle = TextStyle(
    fontSize: 12,
    color: successColor,
    fontWeight: FontWeight.w500,
  );
}
