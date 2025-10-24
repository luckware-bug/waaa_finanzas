import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/card.dart' as CardEntity;
import '../../domain/entities/bank.dart';
import '../cubit/card_cubit.dart';
import '../cubit/bank_cubit.dart';
import '../../../../shared/theme/form_styles.dart';
import '../../../../shared/widgets/custom_button.dart';

class AddEditCardPage extends StatefulWidget {
  final CardEntity.Card? card;

  const AddEditCardPage({super.key, this.card});

  @override
  State<AddEditCardPage> createState() => _AddEditCardPageState();
}

class _AddEditCardPageState extends State<AddEditCardPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _cardNumberController = TextEditingController();
  final _balanceController = TextEditingController();
  final _creditLimitController = TextEditingController();
  final _availableCreditController = TextEditingController();
  final _notesController = TextEditingController();

  CardEntity.CardType _selectedType = CardEntity.CardType.debit;
  CardEntity.CardStatus _selectedStatus = CardEntity.CardStatus.active;
  Bank? _selectedBank;
  DateTime? _expiryDate;
  String? _selectedColor;

  final List<String> _colors = [
    '#FF6B6B', '#4ECDC4', '#45B7D1', '#96CEB4', '#FFEAA7',
    '#DDA0DD', '#98D8C8', '#F7DC6F', '#BB8FCE', '#85C1E9'
  ];

  @override
  void initState() {
    super.initState();
    context.read<BankCubit>().loadBanks();
    
    if (widget.card != null) {
      _initializeWithCard(widget.card!);
    }
  }

  void _initializeWithCard(CardEntity.Card card) {
    _nameController.text = card.name;
    _cardNumberController.text = card.cardNumber ?? '';
    _balanceController.text = card.balance.toString();
    _creditLimitController.text = card.creditLimit?.toString() ?? '';
    _availableCreditController.text = card.availableCredit?.toString() ?? '';
    _notesController.text = card.notes ?? '';
    _selectedType = card.type;
    _selectedStatus = card.status;
    _expiryDate = card.expiryDate;
    _selectedColor = card.color;
    
    // Buscar el banco correspondiente
    context.read<BankCubit>().loadBanks().then((_) {
      final banks = (context.read<BankCubit>().state as BankLoaded).banks;
      _selectedBank = banks.firstWhere(
        (bank) => bank.id == card.bankId,
        orElse: () => Bank(
          id: card.bankId,
          name: card.bankName,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
      );
      setState(() {});
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _cardNumberController.dispose();
    _balanceController.dispose();
    _creditLimitController.dispose();
    _availableCreditController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.card == null ? 'Agregar Tarjeta' : 'Editar Tarjeta'),
        backgroundColor: Theme.of(context).brightness == Brightness.dark
            ? const Color(0xFF1F2937)
            : Colors.white,
        foregroundColor: Theme.of(context).brightness == Brightness.dark
            ? Colors.white
            : const Color(0xFF1F2937),
        elevation: 0,
        actions: [
          TextButton(
            onPressed: _saveCard,
            child: Text(
              'Guardar',
              style: TextStyle(
                color: Theme.of(context).brightness == Brightness.dark
                    ? Colors.white
                    : Theme.of(context).primaryColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Información básica
              _buildBasicInfoSection(),
              const SizedBox(height: 20),
              
              // Información financiera
              _buildFinancialInfoSection(),
              const SizedBox(height: 20),
              
              // Información adicional
              _buildAdditionalInfoSection(),
              const SizedBox(height: 20),
              
              // Botón de guardar
              _buildSaveButton(),
            ],
          ),
        ),
      ),
    );
  }

  /// Sección de información básica con estilo de tarjeta
  Widget _buildBasicInfoSection() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.info_outline, color: Theme.of(context).primaryColor),
                const SizedBox(width: 12),
                Text(
                  'Información Básica',
                  style: FormStyles.sectionLabelStyle(context),
                ),
              ],
            ),
            const SizedBox(height: 20),
            
            // Nombre de la tarjeta
            TextFormField(
              controller: _nameController,
              decoration: FormStyles.inputDecoration(
                context: context,
                labelText: 'Nombre de la tarjeta',
                hintText: 'Ej: Tarjeta Principal',
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'El nombre es requerido';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            
            // Banco
            BlocBuilder<BankCubit, BankState>(
              builder: (context, state) {
                if (state is BankLoaded) {
                  return DropdownButtonFormField<Bank>(
                    value: _selectedBank,
                    decoration: FormStyles.inputDecoration(
                      context: context,
                      labelText: 'Banco',
                      hintText: 'Selecciona un banco',
                    ),
                    items: state.banks.map((bank) {
                      return DropdownMenuItem(
                        value: bank,
                        child: Text(bank.name),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedBank = value;
                      });
                    },
                    validator: (value) {
                      if (value == null) {
                        return 'Selecciona un banco';
                      }
                      return null;
                    },
                  );
                }
                return TextFormField(
                  decoration: FormStyles.inputDecoration(
                    context: context,
                    labelText: 'Banco',
                    hintText: 'Cargando bancos...',
                  ),
                  enabled: false,
                );
              },
            ),
            const SizedBox(height: 16),
            
            // Tipo de tarjeta
            DropdownButtonFormField<CardEntity.CardType>(
              value: _selectedType,
              decoration: FormStyles.inputDecoration(
                context: context,
                labelText: 'Tipo de tarjeta',
                hintText: 'Selecciona el tipo',
              ),
              items: CardEntity.CardType.values.map((type) {
                return DropdownMenuItem(
                  value: type,
                  child: Text(type == CardEntity.CardType.debit ? 'Débito' : 
                           type == CardEntity.CardType.credit ? 'Crédito' : 'Prepago'),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedType = value!;
                });
              },
            ),
            const SizedBox(height: 16),
            
            // Estado de la tarjeta
            DropdownButtonFormField<CardEntity.CardStatus>(
              value: _selectedStatus,
              decoration: FormStyles.inputDecoration(
                context: context,
                labelText: 'Estado',
                hintText: 'Selecciona el estado',
              ),
              items: CardEntity.CardStatus.values.map((status) {
                return DropdownMenuItem(
                  value: status,
                  child: Text(status == CardEntity.CardStatus.active ? 'Activa' :
                           status == CardEntity.CardStatus.inactive ? 'Inactiva' :
                           status == CardEntity.CardStatus.blocked ? 'Bloqueada' : 'Expirada'),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedStatus = value!;
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  /// Sección de información financiera con estilo de tarjeta
  Widget _buildFinancialInfoSection() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.account_balance_wallet, color: Theme.of(context).primaryColor),
                const SizedBox(width: 12),
                Text(
                  'Información Financiera',
                  style: FormStyles.sectionLabelStyle(context),
                ),
              ],
            ),
            const SizedBox(height: 20),
            
            // Saldo
            TextFormField(
              controller: _balanceController,
              decoration: FormStyles.moneyDecoration(
                context: context,
                labelText: 'Saldo',
                hintText: '0.00',
              ),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'El saldo es requerido';
                }
                if (double.tryParse(value) == null) {
                  return 'Ingresa un saldo válido';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            
            // Campos específicos para tarjetas de crédito
            if (_selectedType == CardEntity.CardType.credit) ...[
              TextFormField(
                controller: _creditLimitController,
                decoration: FormStyles.moneyDecoration(
                  context: context,
                  labelText: 'Límite de crédito',
                  hintText: '0.00',
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'El límite de crédito es requerido';
                  }
                  if (double.tryParse(value) == null) {
                    return 'Ingresa un límite válido';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              
              TextFormField(
                controller: _availableCreditController,
                decoration: FormStyles.moneyDecoration(
                  context: context,
                  labelText: 'Crédito disponible',
                  hintText: '0.00',
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'El crédito disponible es requerido';
                  }
                  if (double.tryParse(value) == null) {
                    return 'Ingresa un valor válido';
                  }
                  return null;
                },
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// Sección de información adicional con estilo de tarjeta
  Widget _buildAdditionalInfoSection() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.more_horiz, color: Theme.of(context).primaryColor),
                const SizedBox(width: 12),
                Text(
                  'Información Adicional',
                  style: FormStyles.sectionLabelStyle(context),
                ),
              ],
            ),
            const SizedBox(height: 20),
            
            // Número de tarjeta (últimos 4 dígitos)
            TextFormField(
              controller: _cardNumberController,
              decoration: FormStyles.inputDecoration(
                context: context,
                labelText: 'Últimos 4 dígitos',
                hintText: '1234',
              ),
              keyboardType: TextInputType.number,
              maxLength: 4,
            ),
            const SizedBox(height: 16),
            
            // Fecha de expiración
            InkWell(
              onTap: _selectExpiryDate,
              child: InputDecorator(
                decoration: FormStyles.inputDecoration(
                  context: context,
                  labelText: 'Fecha de expiración',
                  hintText: 'Seleccionar fecha',
                ),
                child: Text(
                  _expiryDate != null
                      ? '${_expiryDate!.month}/${_expiryDate!.year}'
                      : 'Seleccionar fecha',
                ),
              ),
            ),
            const SizedBox(height: 16),
            
            // Color de la tarjeta
            _buildColorSelector(),
            const SizedBox(height: 16),
            
            // Notas
            TextFormField(
              controller: _notesController,
              decoration: FormStyles.inputDecoration(
                context: context,
                labelText: 'Notas',
                hintText: 'Información adicional...',
              ),
              maxLines: 3,
            ),
          ],
        ),
      ),
    );
  }

  /// Botón de guardar con estilo consistente
  Widget _buildSaveButton() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return isDark 
        ? NeonButton(
            text: widget.card != null ? 'Actualizar Tarjeta' : 'Crear Tarjeta',
            onPressed: _saveCard,
            icon: widget.card != null ? Icons.update : Icons.credit_card,
          )
        : SaveButton(
            text: widget.card != null ? 'Actualizar Tarjeta' : 'Crear Tarjeta',
            onPressed: _saveCard,
            isUpdate: widget.card != null,
          );
  }

  Widget _buildColorSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Color de la tarjeta',
          style: FormStyles.formLabelStyle(context),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: _colors.map((color) {
            final isSelected = _selectedColor == color;
            return GestureDetector(
              onTap: () {
                setState(() {
                  _selectedColor = color;
                });
              },
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Color(int.parse(color.replaceAll('#', '0xFF'))),
                  shape: BoxShape.circle,
                  border: isSelected
                      ? Border.all(color: Colors.black, width: 3)
                      : null,
                ),
                child: isSelected
                    ? const Icon(Icons.check, color: Colors.white, size: 20)
                    : null,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Future<void> _selectExpiryDate() async {
    final now = DateTime.now();
    final firstDate = DateTime(now.year);
    final lastDate = DateTime(now.year + 20);
    
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: _expiryDate ?? DateTime(now.year + 5),
      firstDate: firstDate,
      lastDate: lastDate,
    );
    
    if (selectedDate != null) {
      setState(() {
        _expiryDate = selectedDate;
      });
    }
  }

  void _saveCard() {
    if (!_formKey.currentState!.validate() || _selectedBank == null) {
      return;
    }

    final card = CardEntity.Card(
      id: widget.card?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      name: _nameController.text.trim(),
      bankId: _selectedBank!.id,
      bankName: _selectedBank!.name,
      type: _selectedType,
      status: _selectedStatus,
      cardNumber: _cardNumberController.text.trim().isNotEmpty
          ? _cardNumberController.text.trim()
          : null,
      balance: double.parse(_balanceController.text),
      creditLimit: _selectedType == CardEntity.CardType.credit
          ? double.tryParse(_creditLimitController.text)
          : null,
      availableCredit: _selectedType == CardEntity.CardType.credit
          ? double.tryParse(_availableCreditController.text)
          : null,
      expiryDate: _expiryDate,
      color: _selectedColor,
      notes: _notesController.text.trim().isNotEmpty
          ? _notesController.text.trim()
          : null,
      createdAt: widget.card?.createdAt ?? DateTime.now(),
      updatedAt: DateTime.now(),
    );

    if (widget.card == null) {
      context.read<CardCubit>().createCard(card);
    } else {
      context.read<CardCubit>().updateCard(card);
    }

    Navigator.pop(context);
  }
}
