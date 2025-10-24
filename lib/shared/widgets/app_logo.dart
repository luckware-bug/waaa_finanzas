import 'package:flutter/material.dart';

class AppLogo extends StatelessWidget {
  final double size;
  final bool showText;
  final double? textSize;
  final Color? textColor;
  final bool withBackground;
  final Color? backgroundColor;
  final double borderRadius;
  final List<BoxShadow>? boxShadow;

  const AppLogo({
    super.key,
    this.size = 60,
    this.showText = false,
    this.textSize,
    this.textColor,
    this.withBackground = false,
    this.backgroundColor,
    this.borderRadius = 15,
    this.boxShadow,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    Widget logoWidget = Image.asset(
      'assets/logo.png',
      width: size,
      height: size,
      fit: BoxFit.contain,
    );

    if (withBackground) {
      logoWidget = Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: backgroundColor ?? Colors.white,
          borderRadius: BorderRadius.circular(borderRadius),
          boxShadow: boxShadow ?? [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.all(size * 0.15),
          child: Image.asset(
            'assets/logo.png',
            fit: BoxFit.contain,
          ),
        ),
      );
    }

    if (showText) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          logoWidget,
          const SizedBox(height: 8),
          Text(
            'Waaa! Finanzas',
            style: TextStyle(
              fontSize: textSize ?? size * 0.4,
              fontWeight: FontWeight.bold,
              color: textColor ?? (isDark ? Colors.white : Colors.black87),
              letterSpacing: 0.5,
            ),
          ),
        ],
      );
    }

    return logoWidget;
  }
}

/// Widget de logo pequeño para usar en AppBars
class AppLogoSmall extends StatelessWidget {
  const AppLogoSmall({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppLogo(
      size: 32,
      withBackground: true,
      borderRadius: 8,
    );
  }
}

/// Widget de logo mediano para usar en tarjetas
class AppLogoMedium extends StatelessWidget {
  const AppLogoMedium({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppLogo(
      size: 80,
      withBackground: true,
      borderRadius: 20,
    );
  }
}

/// Widget de logo grande para usar en splash screens
class AppLogoLarge extends StatelessWidget {
  const AppLogoLarge({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppLogo(
      size: 120,
      withBackground: true,
      borderRadius: 30,
    );
  }
}

/// Widget de logo con texto para usar en páginas de bienvenida
class AppLogoWithText extends StatelessWidget {
  final double logoSize;
  final double textSize;
  final Color? textColor;

  const AppLogoWithText({
    super.key,
    this.logoSize = 100,
    this.textSize = 24,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return AppLogo(
      size: logoSize,
      showText: true,
      textSize: textSize,
      textColor: textColor,
      withBackground: true,
      borderRadius: logoSize * 0.25,
    );
  }
}
