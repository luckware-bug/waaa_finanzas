import 'package:flutter/material.dart';

class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final Color? backgroundColor;
  final Color? textColor;
  final double? width;
  final double? height;
  final IconData? icon;
  final bool isPrimary;

  const CustomButton({
    super.key,
    required this.text,
    this.onPressed,
    this.isLoading = false,
    this.backgroundColor,
    this.textColor,
    this.width,
    this.height,
    this.icon,
    this.isPrimary = true,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    // Colores adaptativos con mejor contraste
    final effectiveBackgroundColor = backgroundColor ?? 
        (isPrimary 
            ? (isDark ? const Color(0xFF1976D2) : Theme.of(context).primaryColor) // Azul más brillante en tema oscuro
            : (isDark ? Colors.grey[600] : Colors.grey[300]));
    
    final effectiveTextColor = textColor ?? 
        (isPrimary 
            ? Colors.white
            : (isDark ? Colors.white : Colors.black87));

    return SizedBox(
      width: width ?? double.infinity,
      height: height ?? 56,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: effectiveBackgroundColor,
          foregroundColor: effectiveTextColor,
          elevation: isPrimary ? (isDark ? 8 : 6) : 4, // Mayor elevación en tema oscuro
          shadowColor: isPrimary 
              ? (isDark ? const Color(0xFF1976D2).withOpacity(0.4) : Theme.of(context).primaryColor.withOpacity(0.3))
              : Colors.black.withOpacity(0.2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: isDark && isPrimary 
                ? const BorderSide(color: Color(0xFF42A5F5), width: 1) // Borde brillante en tema oscuro
                : BorderSide.none,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        ),
        child: isLoading
            ? SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(effectiveTextColor),
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 18),
                    const SizedBox(width: 6),
                  ],
                  Flexible(
                    child: Text(
                      text,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: effectiveTextColor,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

/// Botón primario con estilo destacado
class PrimaryButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final IconData? icon;
  final Color? backgroundColor;
  final Color? textColor;
  final double? width;
  final double? height;

  const PrimaryButton({
    super.key,
    required this.text,
    this.onPressed,
    this.isLoading = false,
    this.icon,
    this.backgroundColor,
    this.textColor,
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    return CustomButton(
      text: text,
      onPressed: onPressed,
      isLoading: isLoading,
      icon: icon,
      isPrimary: true,
      backgroundColor: backgroundColor,
      textColor: textColor,
      width: width,
      height: height,
    );
  }
}

/// Botón secundario con estilo sutil
class SecondaryButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final IconData? icon;
  final Color? backgroundColor;
  final Color? textColor;
  final double? width;
  final double? height;

  const SecondaryButton({
    super.key,
    required this.text,
    this.onPressed,
    this.isLoading = false,
    this.icon,
    this.backgroundColor,
    this.textColor,
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    return CustomButton(
      text: text,
      onPressed: onPressed,
      isLoading: isLoading,
      icon: icon,
      isPrimary: false,
      backgroundColor: backgroundColor,
      textColor: textColor,
      width: width,
      height: height,
    );
  }
}

/// Botón de guardar específico para formularios
class SaveButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isUpdate;

  const SaveButton({
    super.key,
    required this.text,
    this.onPressed,
    this.isLoading = false,
    this.isUpdate = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return CustomButton(
      text: text,
      onPressed: onPressed,
      isLoading: isLoading,
      icon: isUpdate ? Icons.update : Icons.save,
      isPrimary: true,
      backgroundColor: isDark 
          ? const Color(0xFF0D47A1) // Azul más oscuro y contrastante
          : Theme.of(context).primaryColor,
    );
  }
}

/// Botón con estilo neón para tema oscuro
class NeonButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final IconData? icon;

  const NeonButton({
    super.key,
    required this.text,
    this.onPressed,
    this.isLoading = false,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Container(
      decoration: isDark 
          ? BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              gradient: const LinearGradient(
                colors: [Color(0xFF1976D2), Color(0xFF42A5F5)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF42A5F5).withOpacity(0.3),
                  blurRadius: 8,
                  spreadRadius: 2,
                ),
              ],
            )
          : null,
      child: CustomButton(
        text: text,
        onPressed: onPressed,
        isLoading: isLoading,
        icon: icon,
        isPrimary: true,
        backgroundColor: isDark ? Colors.transparent : null,
      ),
    );
  }
}
