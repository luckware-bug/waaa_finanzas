import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/financial_settings.dart';
import '../bloc/settings_bloc.dart';
import '../bloc/settings_event.dart';

class BudgetSettingsSection extends StatefulWidget {
  final FinancialSettings settings;

  const BudgetSettingsSection({
    super.key,
    required this.settings,
  });

  @override
  State<BudgetSettingsSection> createState() => _BudgetSettingsSectionState();
}

class _BudgetSettingsSectionState extends State<BudgetSettingsSection> {
  late TextEditingController _budgetController;
  late double _warningThreshold;
  late double _criticalThreshold;

  @override
  void initState() {
    super.initState();
    _budgetController = TextEditingController(
      text: widget.settings.monthlyBudget.toStringAsFixed(2),
    );
    _warningThreshold = widget.settings.warningThreshold;
    _criticalThreshold = widget.settings.criticalThreshold;
  }

  @override
  void dispose() {
    _budgetController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: ExpansionTile(
        leading: const Icon(Icons.account_balance_wallet, color: Colors.blue),
        title: const Text(
          'Presupuesto Mensual',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          widget.settings.monthlyBudget > 0
              ? '${widget.settings.currencySymbol}${widget.settings.monthlyBudget.toStringAsFixed(2)}'
              : 'No configurado',
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Campo de presupuesto
                TextField(
                  controller: _budgetController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                  ],
                  decoration: InputDecoration(
                    labelText: 'Presupuesto Mensual',
                    prefixIcon: const Icon(Icons.attach_money),
                    border: const OutlineInputBorder(),
                    helperText: 'Monto máximo que planea gastar por mes',
                    suffix: Text(widget.settings.currency),
                  ),
                ),
                const SizedBox(height: 24),

                // Umbral de advertencia
                Text(
                  'Nivel de Advertencia: ${_warningThreshold.toInt()}%',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  'Monto: ${widget.settings.currencySymbol}${(double.tryParse(_budgetController.text) ?? 0) * (_warningThreshold / 100)}',
                  style: TextStyle(color: Colors.grey[600], fontSize: 12),
                ),
                Slider(
                  value: _warningThreshold,
                  min: 50,
                  max: 100,
                  divisions: 50,
                  label: '${_warningThreshold.toInt()}%',
                  activeColor: Colors.orange,
                  onChanged: (value) {
                    setState(() {
                      _warningThreshold = value;
                      if (_warningThreshold >= _criticalThreshold) {
                        _criticalThreshold = _warningThreshold + 5;
                        if (_criticalThreshold > 100) {
                          _criticalThreshold = 100;
                          _warningThreshold = 95;
                        }
                      }
                    });
                  },
                ),
                const SizedBox(height: 16),

                // Umbral crítico
                Text(
                  'Nivel Crítico: ${_criticalThreshold.toInt()}%',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  'Monto: ${widget.settings.currencySymbol}${(double.tryParse(_budgetController.text) ?? 0) * (_criticalThreshold / 100)}',
                  style: TextStyle(color: Colors.grey[600], fontSize: 12),
                ),
                Slider(
                  value: _criticalThreshold,
                  min: 70,
                  max: 100,
                  divisions: 30,
                  label: '${_criticalThreshold.toInt()}%',
                  activeColor: Colors.red,
                  onChanged: (value) {
                    setState(() {
                      _criticalThreshold = value;
                      if (_criticalThreshold <= _warningThreshold) {
                        _warningThreshold = _criticalThreshold - 5;
                        if (_warningThreshold < 50) {
                          _warningThreshold = 50;
                          _criticalThreshold = 55;
                        }
                      }
                    });
                  },
                ),
                const SizedBox(height: 16),

                // Indicador visual
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _buildStatusIndicator(
                            'Bien',
                            Colors.green,
                            '0-${_warningThreshold.toInt()}%',
                          ),
                          _buildStatusIndicator(
                            'Advertencia',
                            Colors.orange,
                            '${_warningThreshold.toInt()}-${_criticalThreshold.toInt()}%',
                          ),
                          _buildStatusIndicator(
                            'Crítico',
                            Colors.red,
                            '${_criticalThreshold.toInt()}%+',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Botón de guardar
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      final budget = double.tryParse(_budgetController.text) ?? 0;
                      context.read<SettingsBloc>().add(
                            UpdateBudgetSettings(
                              monthlyBudget: budget,
                              warningThreshold: _warningThreshold,
                              criticalThreshold: _criticalThreshold,
                            ),
                          );
                    },
                    icon: const Icon(Icons.save),
                    label: const Text('Guardar Presupuesto'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusIndicator(String label, Color color, String range) {
    return Column(
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          range,
          style: TextStyle(
            fontSize: 10,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }
}

