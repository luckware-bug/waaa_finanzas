import 'package:flutter/material.dart';
import '../utils/adaptive_images.dart';

class AdaptiveCreditCard extends StatelessWidget {
  final String cardNumber;
  final String cardHolderName;
  final String expiryDate;
  final String cardType;
  final double? balance;
  final String? currencySymbol;
  final VoidCallback? onTap;
  final bool isPremium;
  final bool isDebit;
  final bool isCredit;

  const AdaptiveCreditCard({
    super.key,
    required this.cardNumber,
    required this.cardHolderName,
    required this.expiryDate,
    this.cardType = 'VISA',
    this.balance,
    this.currencySymbol = '\$',
    this.onTap,
    this.isPremium = false,
    this.isDebit = false,
    this.isCredit = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 180,
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: _getCardGradient(context),
          borderRadius: BorderRadius.circular(20),
          boxShadow: AdaptiveImages.getCardShadow(context),
          border: Border.all(
            color: AdaptiveImages.getCardBorder(context),
            width: 1,
          ),
        ),
        child: Stack(
          children: [
            // Elementos decorativos de fondo
            _buildBackgroundDecorations(context),
            
            // Contenido principal
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header de la tarjeta
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        cardType,
                        style: AdaptiveImages.getCardTitleStyle(context),
                      ),
                      _buildCardLogo(context),
                    ],
                  ),
                  
                  const SizedBox(height: 12),
                  
                  // Número de tarjeta
                  Text(
                    _formatCardNumber(cardNumber),
                    style: AdaptiveImages.getCardNumberStyle(context),
                  ),
                  
                  const SizedBox(height: 8),
                  
                  // Información del titular
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'CARD HOLDER',
                            style: AdaptiveImages.getCardDateStyle(context),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            cardHolderName.toUpperCase(),
                            style: AdaptiveImages.getCardNameStyle(context),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            'VALID THRU',
                            style: AdaptiveImages.getCardDateStyle(context),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            expiryDate,
                            style: AdaptiveImages.getCardNameStyle(context),
                          ),
                        ],
                      ),
                    ],
                  ),
                  
                  // Balance si está disponible
                  if (balance != null) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AdaptiveImages.getDecorationColor(context)
                            .withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.account_balance_wallet,
                            size: 14,
                            color: AdaptiveImages.getCardText(context),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Balance: $currencySymbol${balance!.toStringAsFixed(2)}',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: AdaptiveImages.getCardText(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBackgroundDecorations(BuildContext context) {
    return Stack(
      children: [
        // Círculo decorativo superior derecho
        Positioned(
          top: -50,
          right: -50,
          child: Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AdaptiveImages.getDecorationColor(context)
                  .withOpacity(AdaptiveImages.getDecorationOpacity(context)),
            ),
          ),
        ),
        
        // Círculo decorativo inferior izquierdo
        Positioned(
          bottom: -30,
          left: -30,
          child: Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AdaptiveImages.getDecorationColor(context)
                  .withOpacity(AdaptiveImages.getDecorationOpacity(context) * 0.5),
            ),
          ),
        ),
        
        // Líneas decorativas
        Positioned(
          top: 20,
          right: 20,
          child: Container(
            width: 60,
            height: 2,
            decoration: BoxDecoration(
              color: AdaptiveImages.getDecorationColor(context)
                  .withOpacity(AdaptiveImages.getDecorationOpacity(context)),
              borderRadius: BorderRadius.circular(1),
            ),
          ),
        ),
        
        Positioned(
          top: 30,
          right: 20,
          child: Container(
            width: 40,
            height: 2,
            decoration: BoxDecoration(
              color: AdaptiveImages.getDecorationColor(context)
                  .withOpacity(AdaptiveImages.getDecorationOpacity(context) * 0.7),
              borderRadius: BorderRadius.circular(1),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCardLogo(BuildContext context) {
    if (isPremium) {
      return Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AdaptiveImages.getDecorationColor(context)
              .withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          Icons.diamond,
          color: AdaptiveImages.getCardAccent(context),
          size: 24,
        ),
      );
    }
    
    // Logo genérico de tarjeta
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AdaptiveImages.getDecorationColor(context)
            .withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(
        Icons.credit_card,
        color: AdaptiveImages.getCardAccent(context),
        size: 24,
      ),
    );
  }

  LinearGradient _getCardGradient(BuildContext context) {
    if (isPremium) {
      return AdaptiveImages.getPremiumCardGradient(context);
    } else if (isDebit) {
      return AdaptiveImages.getDebitCardGradient(context);
    } else if (isCredit) {
      return AdaptiveImages.getCreditCardGradient(context);
    } else {
      return AdaptiveImages.getCardGradient(context);
    }
  }

  String _formatCardNumber(String number) {
    // Formatear el número de tarjeta con espacios cada 4 dígitos
    String formatted = '';
    for (int i = 0; i < number.length; i += 4) {
      if (i + 4 <= number.length) {
        formatted += number.substring(i, i + 4) + ' ';
      } else {
        formatted += number.substring(i);
      }
    }
    return formatted.trim();
  }
}

class AdaptiveCardPreview extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color? color;
  final VoidCallback? onTap;

  const AdaptiveCardPreview({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AdaptiveImages.getCardBackground(context),
          borderRadius: BorderRadius.circular(12),
          boxShadow: AdaptiveImages.getCardShadow(context),
          border: Border.all(
            color: AdaptiveImages.getCardBorder(context),
            width: 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: (color ?? AdaptiveImages.getCardAccent(context))
                        .withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    icon,
                    color: color ?? AdaptiveImages.getCardAccent(context),
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AdaptiveImages.getCardTitleStyle(context),
                      ),
                      Text(
                        subtitle,
                        style: AdaptiveImages.getCardSubtitleStyle(context),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
