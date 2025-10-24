import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/financial_settings.dart';
import '../bloc/settings_bloc.dart';
import '../bloc/settings_event.dart';

class CurrencySettingsSection extends StatelessWidget {
  final FinancialSettings settings;

  const CurrencySettingsSection({
    super.key,
    required this.settings,
  });

  static const Map<String, Map<String, String>> currencies = {
    'USD': {'symbol': '\$', 'name': 'Dólar Estadounidense'},
    'EUR': {'symbol': '€', 'name': 'Euro'},
    'MXN': {'symbol': '\$', 'name': 'Peso Mexicano'},
    'PEN': {'symbol': 'S/', 'name': 'Sol Peruano'},
    'COP': {'symbol': '\$', 'name': 'Peso Colombiano'},
    'ARS': {'symbol': '\$', 'name': 'Peso Argentino'},
    'CLP': {'symbol': '\$', 'name': 'Peso Chileno'},
    'BRL': {'symbol': 'R\$', 'name': 'Real Brasileño'},
  };

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: ExpansionTile(
        leading: const Icon(Icons.attach_money, color: Colors.amber),
        title: const Text(
          'Divisa',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text('${currencies[settings.currency]?['name']} (${settings.currencySymbol})'),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: currencies.entries.map((entry) {
                final isSelected = entry.key == settings.currency;
                return RadioListTile<String>(
                  title: Text(entry.value['name']!),
                  subtitle: Text(entry.value['symbol']!),
                  value: entry.key,
                  groupValue: settings.currency,
                  selected: isSelected,
                  activeColor: Theme.of(context).primaryColor,
                  onChanged: (value) {
                    if (value != null) {
                      context.read<SettingsBloc>().add(
                            UpdateCurrencySettings(
                              currency: value,
                              currencySymbol: entry.value['symbol']!,
                            ),
                          );
                    }
                  },
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

