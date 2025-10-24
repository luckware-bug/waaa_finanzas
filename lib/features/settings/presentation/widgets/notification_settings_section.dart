import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/financial_settings.dart';
import '../bloc/settings_bloc.dart';
import '../bloc/settings_event.dart';

class NotificationSettingsSection extends StatelessWidget {
  final FinancialSettings settings;

  const NotificationSettingsSection({
    super.key,
    required this.settings,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: ExpansionTile(
        leading: const Icon(Icons.notifications, color: Colors.purple),
        title: const Text(
          'Notificaciones y Alertas',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          '${_countEnabled()} activadas',
        ),
        children: [
          SwitchListTile(
            title: const Text('Alertas de Presupuesto'),
            subtitle: const Text('Notificar cuando se alcancen los umbrales'),
            value: settings.enableBudgetAlerts,
            onChanged: (value) {
              context.read<SettingsBloc>().add(
                    UpdateNotificationSettings(
                      enableBudgetAlerts: value,
                      enableDailyReminders: settings.enableDailyReminders,
                      enableWeeklySummary: settings.enableWeeklySummary,
                      enableMonthlySummary: settings.enableMonthlySummary,
                    ),
                  );
            },
          ),
          SwitchListTile(
            title: const Text('Recordatorios Diarios'),
            subtitle: const Text('Recordar registrar gastos diarios'),
            value: settings.enableDailyReminders,
            onChanged: (value) {
              context.read<SettingsBloc>().add(
                    UpdateNotificationSettings(
                      enableBudgetAlerts: settings.enableBudgetAlerts,
                      enableDailyReminders: value,
                      enableWeeklySummary: settings.enableWeeklySummary,
                      enableMonthlySummary: settings.enableMonthlySummary,
                    ),
                  );
            },
          ),
          SwitchListTile(
            title: const Text('Resumen Semanal'),
            subtitle: const Text('Recibir resumen de gastos semanales'),
            value: settings.enableWeeklySummary,
            onChanged: (value) {
              context.read<SettingsBloc>().add(
                    UpdateNotificationSettings(
                      enableBudgetAlerts: settings.enableBudgetAlerts,
                      enableDailyReminders: settings.enableDailyReminders,
                      enableWeeklySummary: value,
                      enableMonthlySummary: settings.enableMonthlySummary,
                    ),
                  );
            },
          ),
          SwitchListTile(
            title: const Text('Resumen Mensual'),
            subtitle: const Text('Recibir resumen de gastos mensuales'),
            value: settings.enableMonthlySummary,
            onChanged: (value) {
              context.read<SettingsBloc>().add(
                    UpdateNotificationSettings(
                      enableBudgetAlerts: settings.enableBudgetAlerts,
                      enableDailyReminders: settings.enableDailyReminders,
                      enableWeeklySummary: settings.enableWeeklySummary,
                      enableMonthlySummary: value,
                    ),
                  );
            },
          ),
        ],
      ),
    );
  }

  int _countEnabled() {
    int count = 0;
    if (settings.enableBudgetAlerts) count++;
    if (settings.enableDailyReminders) count++;
    if (settings.enableWeeklySummary) count++;
    if (settings.enableMonthlySummary) count++;
    return count;
  }
}

