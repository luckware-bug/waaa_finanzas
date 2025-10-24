import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/financial_settings.dart';
import '../bloc/settings_bloc.dart';
import '../bloc/settings_event.dart';

class SavingsSettingsSection extends StatefulWidget {
  final FinancialSettings settings;

  const SavingsSettingsSection({
    super.key,
    required this.settings,
  });

  @override
  State<SavingsSettingsSection> createState() => _SavingsSettingsSectionState();
}

class _SavingsSettingsSectionState extends State<SavingsSettingsSection> {
  late TextEditingController _savingsGoalController;
  late TextEditingController _emergencyFundController;

  @override
  void initState() {
    super.initState();
    _savingsGoalController = TextEditingController(
      text: widget.settings.savingsGoal.toStringAsFixed(2),
    );
    _emergencyFundController = TextEditingController(
      text: widget.settings.emergencyFund.toStringAsFixed(2),
    );
  }

  @override
  void dispose() {
    _savingsGoalController.dispose();
    _emergencyFundController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: ExpansionTile(
        leading: const Icon(Icons.savings, color: Colors.green),
        title: const Text(
          'Metas de Ahorro',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          'Meta mensual: ${widget.settings.currencySymbol}${widget.settings.savingsGoal.toStringAsFixed(2)}',
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                TextField(
                  controller: _savingsGoalController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                  ],
                  decoration: InputDecoration(
                    labelText: 'Meta de Ahorro Mensual',
                    prefixIcon: const Icon(Icons.trending_up),
                    border: const OutlineInputBorder(),
                    helperText: 'Cuánto desea ahorrar cada mes',
                    suffix: Text(widget.settings.currency),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _emergencyFundController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                  ],
                  decoration: InputDecoration(
                    labelText: 'Fondo de Emergencia Objetivo',
                    prefixIcon: const Icon(Icons.emergency),
                    border: const OutlineInputBorder(),
                    helperText: 'Recomendado: 3-6 meses de gastos',
                    suffix: Text(widget.settings.currency),
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      final savingsGoal = double.tryParse(_savingsGoalController.text) ?? 0;
                      final emergencyFund = double.tryParse(_emergencyFundController.text) ?? 0;
                      context.read<SettingsBloc>().add(
                            UpdateSavingsSettings(
                              savingsGoal: savingsGoal,
                              emergencyFund: emergencyFund,
                            ),
                          );
                    },
                    icon: const Icon(Icons.save),
                    label: const Text('Guardar Metas'),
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

