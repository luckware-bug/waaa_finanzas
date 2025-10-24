import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/financial_settings.dart';
import '../bloc/settings_bloc.dart';
import '../bloc/settings_event.dart';

class SecuritySettingsSection extends StatelessWidget {
  final FinancialSettings settings;

  const SecuritySettingsSection({
    super.key,
    required this.settings,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: ExpansionTile(
        leading: const Icon(Icons.security, color: Colors.red),
        title: const Text(
          'Seguridad y Privacidad',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        children: [
          SwitchListTile(
            title: const Text('Autenticación Biométrica'),
            subtitle: const Text('Requerir huella o Face ID al abrir'),
            value: settings.requireBiometrics,
            onChanged: (value) {
              context.read<SettingsBloc>().add(
                    UpdateSecuritySettings(
                      requireBiometrics: value,
                      enableBackup: settings.enableBackup,
                    ),
                  );
            },
          ),
          SwitchListTile(
            title: const Text('Backup Automático'),
            subtitle: const Text('Respaldar datos automáticamente'),
            value: settings.enableBackup,
            onChanged: (value) {
              context.read<SettingsBloc>().add(
                    UpdateSecuritySettings(
                      requireBiometrics: settings.requireBiometrics,
                      enableBackup: value,
                    ),
                  );
            },
          ),
        ],
      ),
    );
  }
}

