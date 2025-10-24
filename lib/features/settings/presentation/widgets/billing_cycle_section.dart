import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/financial_settings.dart';
import '../bloc/settings_bloc.dart';
import '../bloc/settings_event.dart';

class BillingCycleSection extends StatelessWidget {
  final FinancialSettings settings;

  const BillingCycleSection({
    super.key,
    required this.settings,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: ExpansionTile(
        leading: const Icon(Icons.calendar_today, color: Colors.indigo),
        title: const Text(
          'Ciclo de Facturación',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text('Día ${settings.billingCycleDay} de cada mes'),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Seleccione el día del mes en que comienza su ciclo de presupuesto:',
                  style: TextStyle(fontSize: 14),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: List.generate(31, (index) {
                    final day = index + 1;
                    final isSelected = day == settings.billingCycleDay;
                    return ChoiceChip(
                      label: Text('$day'),
                      selected: isSelected,
                      onSelected: (selected) {
                        if (selected) {
                          context.read<SettingsBloc>().add(
                                UpdateBillingCycleDay(day),
                              );
                        }
                      },
                    );
                  }),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue[50],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline, color: Colors.blue[700]),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'El presupuesto mensual se reiniciará automáticamente en este día cada mes.',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.blue[700],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

