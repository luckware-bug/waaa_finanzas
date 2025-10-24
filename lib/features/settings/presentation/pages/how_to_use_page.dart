import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class HowToUsePage extends StatefulWidget {
  const HowToUsePage({super.key});

  @override
  State<HowToUsePage> createState() => _HowToUsePageState();
}

class _HowToUsePageState extends State<HowToUsePage> {
  final List<FeatureSection> _featureSections = [
    FeatureSection(
      title: '🏠 Dashboard Principal',
      icon: Icons.dashboard,
      color: Colors.blue,
      features: [
        'Balance total en tiempo real',
        'Resumen mensual de ingresos y gastos',
        'Estado del presupuesto',
        'Resumen de tarjetas',
        'Transacciones recurrentes activas',
        'Últimas transacciones',
        'Acciones rápidas',
      ],
    ),
    FeatureSection(
      title: '💰 Gestión de Transacciones',
      icon: Icons.account_balance_wallet,
      color: Colors.green,
      features: [
        'Registrar ingresos y gastos',
        'Categorización automática',
        'Múltiples métodos de pago',
        'Notas y etiquetas',
        'Validación de saldo insuficiente',
        'Historial completo',
      ],
    ),
    FeatureSection(
      title: '🔄 Transacciones Recurrentes',
      icon: Icons.repeat,
      color: Colors.orange,
      features: [
        'Configurar pagos automáticos',
        'Sueldos mensuales',
        'Gastos fijos (alquiler, servicios)',
        'Frecuencias: diaria, semanal, mensual, anual',
        'Modo automático y manual',
        'Validación de saldo antes de ejecutar',
        'Gestión de transacciones pendientes',
      ],
    ),
    FeatureSection(
      title: '📊 Reportes Financieros',
      icon: Icons.analytics,
      color: Colors.purple,
      features: [
        'Reportes diarios, semanales, mensuales y anuales',
        'Gráficos de ingresos vs gastos',
        'Análisis por categorías',
        'Tendencias financieras',
        'Exportación de datos',
      ],
    ),
    FeatureSection(
      title: '🏷️ Gestión de Categorías',
      icon: Icons.category,
      color: Colors.teal,
      features: [
        'Categorías predefinidas',
        'Categorías personalizadas',
        'Categorías duales (ingresos y gastos)',
        'Iconos y colores personalizables',
        'Categoría "Apuestas" especial',
      ],
    ),
    FeatureSection(
      title: '💳 Gestión de Tarjetas',
      icon: Icons.credit_card,
      color: Colors.indigo,
      features: [
        'Registro de tarjetas de débito y crédito',
        'Seguimiento de saldo y crédito disponible',
        'Información de bancos',
        'Estados de tarjetas',
        'Últimos 4 dígitos',
        'Fechas de expiración',
      ],
    ),
    FeatureSection(
      title: '⚙️ Configuración',
      icon: Icons.settings,
      color: Colors.grey,
      features: [
        'Presupuesto mensual',
        'Metas de ahorro',
        'Configuración de moneda',
        'Ciclo de facturación',
        'Notificaciones',
        'Seguridad',
        'Perfil de usuario',
      ],
    ),
  ];

  final List<FutureFeature> _futureFeatures = [
    FutureFeature(
      title: '🔔 Notificaciones Inteligentes',
      description: 'Alertas personalizadas para gastos, metas y fechas importantes',
    ),
    FutureFeature(
      title: '📱 Integración Bancaria',
      description: 'Sincronización automática con cuentas bancarias',
    ),
    FutureFeature(
      title: '🎯 Metas de Ahorro Avanzadas',
      description: 'Configuración de objetivos específicos con seguimiento visual',
    ),
    FutureFeature(
      title: '📈 Análisis Predictivo',
      description: 'Predicciones de gastos y recomendaciones financieras',
    ),
    FutureFeature(
      title: '👥 Cuentas Familiares',
      description: 'Gestión compartida de finanzas familiares',
    ),
    FutureFeature(
      title: '💼 Integración con Contabilidad',
      description: 'Exportación para software contable profesional',
    ),
    FutureFeature(
      title: '🌍 Múltiples Monedas',
      description: 'Soporte para diferentes monedas y tipos de cambio',
    ),
    FutureFeature(
      title: '📊 Dashboard Avanzado',
      description: 'Widgets personalizables y métricas avanzadas',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text(
          'Cómo Usar la App',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Theme.of(context).brightness == Brightness.dark
            ? const Color(0xFF1F2937)
            : Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: _shareApp,
            tooltip: 'Compartir',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Encabezado de bienvenida
            _buildWelcomeHeader(),
            const SizedBox(height: 24),

            // Sección de características actuales
            _buildCurrentFeaturesSection(),
            const SizedBox(height: 32),

            // Sección de características futuras
            _buildFutureFeaturesSection(),
            const SizedBox(height: 32),

            // Sección de consejos
            _buildTipsSection(),
            const SizedBox(height: 32),

            // Sección de contacto
            _buildContactSection(),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomeHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Theme.of(context).primaryColor.withOpacity(0.1),
            Theme.of(context).primaryColor.withOpacity(0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Theme.of(context).primaryColor.withOpacity(0.2),
        ),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              Icons.school,
              size: 48,
              color: Theme.of(context).primaryColor,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            '¡Bienvenido a Waaa! Finance!',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).brightness == Brightness.dark
                  ? Colors.white
                  : const Color(0xFF1F2937),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Tu compañero personal para el control financiero',
            style: TextStyle(
              fontSize: 16,
              color: Theme.of(context).brightness == Brightness.dark
                  ? Colors.grey[300]
                  : const Color(0xFF6B7280),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentFeaturesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '🚀 Funcionalidades Actuales',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.white
                : const Color(0xFF1F2937),
          ),
        ),
        const SizedBox(height: 16),
        ..._featureSections.map((section) => _buildFeatureCard(section)),
      ],
    );
  }

  Widget _buildFeatureCard(FeatureSection section) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark
            ? const Color(0xFF374151)
            : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.black.withOpacity(0.3)
                : Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: section.color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  section.icon,
                  color: section.color,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  section.title,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).brightness == Brightness.dark
                        ? Colors.white
                        : const Color(0xFF1F2937),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...section.features.map((feature) => _buildFeatureItem(feature)),
        ],
      ),
    );
  }

  Widget _buildFeatureItem(String feature) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              feature,
              style: TextStyle(
                fontSize: 14,
                color: Theme.of(context).brightness == Brightness.dark
                    ? Colors.grey[300]
                    : const Color(0xFF6B7280),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFutureFeaturesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '🔮 Próximas Funcionalidades',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.white
                : const Color(0xFF1F2937),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Estamos trabajando en estas mejoras para ti:',
          style: TextStyle(
            fontSize: 14,
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.grey[400]
                : const Color(0xFF6B7280),
          ),
        ),
        const SizedBox(height: 16),
        ..._futureFeatures.map((feature) => _buildFutureFeatureCard(feature)),
      ],
    );
  }

  Widget _buildFutureFeatureCard(FutureFeature feature) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark
            ? const Color(0xFF374151).withOpacity(0.5)
            : Colors.grey.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Theme.of(context).brightness == Brightness.dark
              ? Colors.grey.withOpacity(0.3)
              : Colors.grey.withOpacity(0.2),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.orange.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.schedule,
              color: Colors.orange,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  feature.title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).brightness == Brightness.dark
                        ? Colors.white
                        : const Color(0xFF1F2937),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  feature.description,
                  style: TextStyle(
                    fontSize: 14,
                    color: Theme.of(context).brightness == Brightness.dark
                        ? Colors.grey[400]
                        : const Color(0xFF6B7280),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTipsSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.green.withOpacity(0.1),
            Colors.green.withOpacity(0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.green.withOpacity(0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.lightbulb,
                  color: Colors.green,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Text(
                '💡 Consejos para Mejor Uso',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).brightness == Brightness.dark
                      ? Colors.white
                      : const Color(0xFF1F2937),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildTipItem('Registra todas tus transacciones para tener un control preciso'),
          _buildTipItem('Configura transacciones recurrentes para automatizar pagos'),
          _buildTipItem('Revisa regularmente tus reportes para identificar patrones'),
          _buildTipItem('Establece un presupuesto mensual y respétalo'),
          _buildTipItem('Usa categorías específicas para mejor organización'),
          _buildTipItem('Revisa las transacciones pendientes regularmente'),
        ],
      ),
    );
  }

  Widget _buildTipItem(String tip) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          const Icon(
            Icons.check_circle,
            color: Colors.green,
            size: 16,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              tip,
              style: TextStyle(
                fontSize: 14,
                color: Theme.of(context).brightness == Brightness.dark
                    ? Colors.grey[300]
                    : const Color(0xFF6B7280),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark
            ? const Color(0xFF374151)
            : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.black.withOpacity(0.3)
                : Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.help_outline,
                  color: Colors.blue,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Text(
                '¿Necesitas Ayuda?',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).brightness == Brightness.dark
                      ? Colors.white
                      : const Color(0xFF1F2937),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Si tienes preguntas o necesitas soporte, no dudes en contactarnos:',
            style: TextStyle(
              fontSize: 14,
              color: Theme.of(context).brightness == Brightness.dark
                  ? Colors.grey[300]
                  : const Color(0xFF6B7280),
            ),
          ),
          const SizedBox(height: 16),
          _buildContactItem(Icons.email, 'Email', 'soporte@waaafinance.com'),
          _buildContactItem(Icons.phone, 'Teléfono', '+51 999 999 999'),
          _buildContactItem(Icons.chat, 'Chat en vivo', 'Disponible 24/7'),
        ],
      ),
    );
  }

  Widget _buildContactItem(IconData icon, String type, String contact) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(
            icon,
            color: Colors.blue,
            size: 16,
          ),
          const SizedBox(width: 12),
          Text(
            '$type: ',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Theme.of(context).brightness == Brightness.dark
                  ? Colors.white
                  : const Color(0xFF1F2937),
            ),
          ),
          Text(
            contact,
            style: TextStyle(
              fontSize: 14,
              color: Theme.of(context).brightness == Brightness.dark
                  ? Colors.grey[300]
                  : const Color(0xFF6B7280),
            ),
          ),
        ],
      ),
    );
  }

  void _shareApp() {
    // Implementar funcionalidad de compartir
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('¡Gracias por compartir Waaa! Finance!'),
        backgroundColor: Colors.green,
      ),
    );
  }
}

class FeatureSection {
  final String title;
  final IconData icon;
  final Color color;
  final List<String> features;

  FeatureSection({
    required this.title,
    required this.icon,
    required this.color,
    required this.features,
  });
}

class FutureFeature {
  final String title;
  final String description;

  FutureFeature({
    required this.title,
    required this.description,
  });
}
