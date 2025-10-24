import 'package:flutter/material.dart';

class AdaptiveImages {
  // Colores para tarjetas de crédito en tema claro
  static const Color lightCardBackground = Color(0xFFFFFFFF);
  static const Color lightCardText = Color(0xFF1F2937);
  static const Color lightCardSecondary = Color(0xFF6B7280);
  static const Color lightCardAccent = Color(0xFF3B82F6);
  
  // Colores para tarjetas de crédito en tema oscuro
  static const Color darkCardBackground = Color(0xFF1F2937);
  static const Color darkCardText = Color(0xFFF9FAFB);
  static const Color darkCardSecondary = Color(0xFFD1D5DB);
  static const Color darkCardAccent = Color(0xFF60A5FA);

  /// Obtiene el color de fondo de la tarjeta según el tema
  static Color getCardBackground(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? darkCardBackground
        : lightCardBackground;
  }

  /// Obtiene el color del texto principal de la tarjeta según el tema
  static Color getCardText(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? darkCardText
        : lightCardText;
  }

  /// Obtiene el color del texto secundario de la tarjeta según el tema
  static Color getCardSecondary(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? darkCardSecondary
        : lightCardSecondary;
  }

  /// Obtiene el color de acento de la tarjeta según el tema
  static Color getCardAccent(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? darkCardAccent
        : lightCardAccent;
  }

  /// Obtiene el gradiente para tarjetas según el tema
  static LinearGradient getCardGradient(BuildContext context) {
    return LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: Theme.of(context).brightness == Brightness.dark
          ? [
              const Color(0xFF1F2937),
              const Color(0xFF374151),
              const Color(0xFF4B5563),
            ]
          : [
              const Color(0xFFFFFFFF),
              const Color(0xFFF8FAFC),
              const Color(0xFFE5E7EB),
            ],
      stops: const [0.0, 0.6, 1.0],
    );
  }

  /// Obtiene el gradiente para tarjetas premium según el tema
  static LinearGradient getPremiumCardGradient(BuildContext context) {
    return LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: Theme.of(context).brightness == Brightness.dark
          ? [
              const Color(0xFF1E3A8A),
              const Color(0xFF3B82F6),
              const Color(0xFF60A5FA),
            ]
          : [
              const Color(0xFF3B82F6),
              const Color(0xFF60A5FA),
              const Color(0xFF93C5FD),
            ],
      stops: const [0.0, 0.5, 1.0],
    );
  }

  /// Obtiene el gradiente para tarjetas de débito según el tema
  static LinearGradient getDebitCardGradient(BuildContext context) {
    return LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: Theme.of(context).brightness == Brightness.dark
          ? [
              const Color(0xFF374151),
              const Color(0xFF4B5563),
              const Color(0xFF6B7280),
            ]
          : [
              const Color(0xFFF3F4F6),
              const Color(0xFFE5E7EB),
              const Color(0xFFD1D5DB),
            ],
      stops: const [0.0, 0.5, 1.0],
    );
  }

  /// Obtiene el gradiente para tarjetas de crédito según el tema
  static LinearGradient getCreditCardGradient(BuildContext context) {
    return LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: Theme.of(context).brightness == Brightness.dark
          ? [
              const Color(0xFF7C2D12),
              const Color(0xFFDC2626),
              const Color(0xFFEF4444),
            ]
          : [
              const Color(0xFFDC2626),
              const Color(0xFFEF4444),
              const Color(0xFFFCA5A5),
            ],
      stops: const [0.0, 0.5, 1.0],
    );
  }

  /// Obtiene la sombra para tarjetas según el tema
  static List<BoxShadow> getCardShadow(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? [
            BoxShadow(
              color: Colors.black.withOpacity(0.8),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
            BoxShadow(
              color: Colors.black.withOpacity(0.4),
              blurRadius: 35,
              offset: const Offset(0, 15),
            ),
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 50,
              offset: const Offset(0, 25),
            ),
          ]
        : [
            BoxShadow(
              color: Colors.grey.withOpacity(0.3),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
            BoxShadow(
              color: Colors.grey.withOpacity(0.2),
              blurRadius: 25,
              offset: const Offset(0, 12),
            ),
          ];
  }

  /// Obtiene el color del borde de la tarjeta según el tema
  static Color getCardBorder(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? Colors.white.withOpacity(0.3)
        : Colors.grey[300]!;
  }

  /// Obtiene la opacidad para elementos decorativos según el tema
  static double getDecorationOpacity(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? 0.1 : 0.05;
  }

  /// Obtiene el color para elementos decorativos según el tema
  static Color getDecorationColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? Colors.white
        : Colors.black;
  }

  /// Obtiene el estilo de texto para títulos de tarjetas según el tema
  static TextStyle getCardTitleStyle(BuildContext context) {
    return TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.bold,
      color: getCardText(context),
    );
  }

  /// Obtiene el estilo de texto para subtítulos de tarjetas según el tema
  static TextStyle getCardSubtitleStyle(BuildContext context) {
    return TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w500,
      color: getCardSecondary(context),
    );
  }

  /// Obtiene el estilo de texto para números de tarjeta según el tema
  static TextStyle getCardNumberStyle(BuildContext context) {
    return TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.bold,
      color: getCardText(context),
      letterSpacing: 1.5,
    );
  }

  /// Obtiene el estilo de texto para nombres de tarjeta según el tema
  static TextStyle getCardNameStyle(BuildContext context) {
    return TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w600,
      color: getCardText(context),
      letterSpacing: 0.5,
    );
  }

  /// Obtiene el estilo de texto para fechas de tarjeta según el tema
  static TextStyle getCardDateStyle(BuildContext context) {
    return TextStyle(
      fontSize: 10,
      fontWeight: FontWeight.w500,
      color: getCardSecondary(context),
    );
  }
}
