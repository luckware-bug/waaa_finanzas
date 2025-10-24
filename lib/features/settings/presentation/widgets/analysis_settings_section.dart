import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/financial_settings.dart';
import '../bloc/settings_bloc.dart';
import '../bloc/settings_event.dart';

class AnalysisSettingsSection extends StatelessWidget {
  final FinancialSettings settings;

  const AnalysisSettingsSection({
    super.key,
    required this.settings,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: ExpansionTile(
        leading: const Icon(Icons.analytics, color: Colors.teal),
        title: const Text(
          'Análisis Financiero',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        children: [
          SwitchListTile(
            title: const Text('Análisis de Gastos'),
            subtitle: const Text('Ver gráficos y estadísticas de gastos'),
            value: settings.enableExpenseAnalysis,
            onChanged: (value) {
              context.read<SettingsBloc>().add(
                    UpdateAnalysisSettings(
                      enableExpenseAnalysis: value,
                      enableIncomeAnalysis: settings.enableIncomeAnalysis,
                      enableTrendAnalysis: settings.enableTrendAnalysis,
                    ),
                  );
            },
          ),
          SwitchListTile(
            title: const Text('Análisis de Ingresos'),
            subtitle: const Text('Ver gráficos y estadísticas de ingresos'),
            value: settings.enableIncomeAnalysis,
            onChanged: (value) {
              context.read<SettingsBloc>().add(
                    UpdateAnalysisSettings(
                      enableExpenseAnalysis: settings.enableExpenseAnalysis,
                      enableIncomeAnalysis: value,
                      enableTrendAnalysis: settings.enableTrendAnalysis,
                    ),
                  );
            },
          ),
          SwitchListTile(
            title: const Text('Análisis de Tendencias'),
            subtitle: const Text('Ver tendencias y proyecciones'),
            value: settings.enableTrendAnalysis,
            onChanged: (value) {
              context.read<SettingsBloc>().add(
                    UpdateAnalysisSettings(
                      enableExpenseAnalysis: settings.enableExpenseAnalysis,
                      enableIncomeAnalysis: settings.enableIncomeAnalysis,
                      enableTrendAnalysis: value,
                    ),
                  );
            },
          ),
        ],
      ),
    );
  }
}

