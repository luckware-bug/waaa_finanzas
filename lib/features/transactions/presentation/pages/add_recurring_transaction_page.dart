import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../bloc/transaction_bloc.dart';
import '../bloc/transaction_event.dart';
import '../bloc/transaction_state.dart';
import '../../domain/entities/transaction.dart';
import '../../../categories/domain/entities/category.dart';
import '../../../categories/presentation/bloc/category_bloc.dart';
import '../../../categories/presentation/bloc/category_event.dart';
import '../../../categories/presentation/bloc/category_state.dart';
import '../../../../shared/theme/form_styles.dart';

class AddRecurringTransactionPage extends StatefulWidget {
  final String? transactionId;
  
  const AddRecurringTransactionPage({super.key, this.transactionId});

  @override
  State<AddRecurringTransactionPage> createState() => _AddRecurringTransactionPageState();
}

class _AddRecurringTransactionPageState extends State<AddRecurringTransactionPage> {
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();
  final _amountController = TextEditingController();
  final _notesController = TextEditingController();
  final _startDateController = TextEditingController();

  TransactionType _selectedType = TransactionType.expense;
  Category? _selectedCategory;
  RecurringPattern _selectedPattern = RecurringPattern.monthly;
  DateTime? _startDate;
  bool _isActive = true;
  PaymentMethod _selectedPaymentMethod = PaymentMethod.cash;
  ExecutionMode _selectedExecutionMode = ExecutionMode.automatic;
  String? _transactionCategoryId; // Para almacenar el ID de la categoría de la transacción
  DateTime? _originalCreatedAt; // Para almacenar la fecha de creación original

  @override
  void initState() {
    super.initState();
    context.read<CategoryBloc>().add(const LoadCategories());
    
    // Establecer la fecha actual por defecto
    _startDate = DateTime.now();
    _startDateController.text = DateFormat('dd/MM/yyyy').format(_startDate!);
    
    // Si estamos editando, cargar la transacción existente
    if (widget.transactionId != null) {
      _loadExistingTransaction();
    }
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _amountController.dispose();
    _notesController.dispose();
    _startDateController.dispose();
    super.dispose();
  }

  void _loadExistingTransaction() {
    // Cargar todas las transacciones para encontrar la que queremos editar
    context.read<TransactionBloc>().add(const LoadTransactions());
  }

  void _populateFormWithExistingTransaction(List<Transaction> transactions) {
    if (widget.transactionId == null) return;
    
    final transaction = transactions.firstWhere(
      (t) => t.id == widget.transactionId,
      orElse: () => throw Exception('Transacción no encontrada'),
    );

    // Poblar los campos del formulario
    _descriptionController.text = transaction.description;
    _amountController.text = transaction.amount.toString();
    _notesController.text = transaction.notes ?? '';
    _startDateController.text = DateFormat('dd/MM/yyyy').format(transaction.date);
    
    // Almacenar el ID de la categoría y fecha de creación para establecerla cuando se carguen las categorías
    _transactionCategoryId = transaction.categoryId;
    _originalCreatedAt = transaction.createdAt;
    
    // Establecer los valores seleccionados
    setState(() {
      _selectedType = transaction.type;
      _selectedPattern = transaction.recurringPattern ?? RecurringPattern.monthly;
      _startDate = transaction.date;
      _isActive = transaction.isActive;
      _selectedPaymentMethod = transaction.paymentMethod ?? PaymentMethod.cash;
      _selectedExecutionMode = transaction.executionMode ?? ExecutionMode.automatic;
    });
  }

  void _setSelectedCategoryFromTransaction(String categoryId, List<Category> categories) {
    if (widget.transactionId == null) return;
    
    final category = categories.firstWhere(
      (c) => c.id == categoryId,
      orElse: () => categories.first, // Fallback a la primera categoría
    );
    
    setState(() {
      _selectedCategory = category;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.transactionId != null 
              ? 'Editar Transacción Recurrente' 
              : 'Nueva Transacción Recurrente',
          style: TextStyle(
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.white
                : const Color(0xFF1F2937),
          ),
        ),
        backgroundColor: Theme.of(context).brightness == Brightness.dark
            ? const Color(0xFF1F2937)
            : Colors.white,
        foregroundColor: Theme.of(context).brightness == Brightness.dark
            ? Colors.white
            : const Color(0xFF1F2937),
        elevation: 0,
        actions: [
          TextButton(
            onPressed: _saveTransaction,
            child: Text(
              'Guardar',
              style: TextStyle(
                color: Theme.of(context).brightness == Brightness.dark
                    ? Colors.white
                    : Theme.of(context).primaryColor,
              ),
            ),
          ),
        ],
      ),
      body: BlocListener<TransactionBloc, TransactionState>(
        listener: (context, state) {
          if (state is TransactionLoaded && widget.transactionId != null) {
            _populateFormWithExistingTransaction(state.transactions);
          }
        },
        child: BlocBuilder<CategoryBloc, CategoryState>(
          builder: (context, categoryState) {
          if (categoryState is CategoryLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final categories = categoryState is CategoryLoaded 
              ? categoryState.categories 
              : <Category>[];

          // Si estamos editando y tenemos el ID de la categoría, establecer la categoría seleccionada
          if (widget.transactionId != null && 
              _transactionCategoryId != null && 
              _selectedCategory == null && 
              categories.isNotEmpty) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _setSelectedCategoryFromTransaction(_transactionCategoryId!, categories);
            });
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Tipo de transacción - Mantener el estilo con colores
                  _buildTypeSelector(),
                  const SizedBox(height: 24),
                  
                  // Formulario de transacción - Usar estilo de editar perfil
                  _buildTransactionDetailsSection(categories),
                  const SizedBox(height: 24),
                  
                  // Configuración de recurrencia - Usar estilo de editar perfil
                  _buildRecurrenceSettingsSection(),
                  const SizedBox(height: 24),
                  
                  // Botón de guardar
                  _buildSaveButton(),
                ],
              ),
            ),
          );
          },
        ),
      ),
    );
  }

  /// Selector de tipo de transacción con estilo de colores
  Widget _buildTypeSelector() {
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
                Icon(Icons.swap_horiz, color: Theme.of(context).primaryColor),
                const SizedBox(width: 12),
                Text(
                  'Tipo de Transacción',
                  style: FormStyles.sectionLabelStyle(context),
                ),
              ],
            ),
            const SizedBox(height: 20),
            
            // Selector con colores
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedType = TransactionType.income),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                      decoration: BoxDecoration(
                        color: _selectedType == TransactionType.income 
                            ? Colors.green.withOpacity(0.1) 
                            : Colors.grey.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: _selectedType == TransactionType.income 
                              ? Colors.green 
                              : Colors.grey.withOpacity(0.3),
                          width: 2,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.trending_up,
                            color: _selectedType == TransactionType.income ? Colors.green : Colors.grey,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Ingreso',
                            style: TextStyle(
                              color: _selectedType == TransactionType.income ? Colors.green : Colors.grey,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedType = TransactionType.expense),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                      decoration: BoxDecoration(
                        color: _selectedType == TransactionType.expense 
                            ? Colors.red.withOpacity(0.1) 
                            : Colors.grey.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: _selectedType == TransactionType.expense 
                              ? Colors.red 
                              : Colors.grey.withOpacity(0.3),
                          width: 2,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.trending_down,
                            color: _selectedType == TransactionType.expense ? Colors.red : Colors.grey,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Gasto',
                            style: TextStyle(
                              color: _selectedType == TransactionType.expense ? Colors.red : Colors.grey,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Sección de detalles de la transacción con estilo de editar perfil
  Widget _buildTransactionDetailsSection(List<Category> categories) {
    final filteredCategories = categories
        .where((c) => c.canBeUsedFor(_selectedType))
        .toList();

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
                Icon(Icons.edit, color: Theme.of(context).primaryColor),
                const SizedBox(width: 12),
                Text(
                  'Detalles de la Transacción',
                  style: FormStyles.sectionLabelStyle(context),
                ),
              ],
            ),
            const SizedBox(height: 20),
            
            // Campo de descripción
            TextFormField(
              controller: _descriptionController,
              decoration: FormStyles.inputDecoration(
                context: context,
                labelText: 'Descripción',
                hintText: 'Ej: Sueldo mensual, Alquiler, etc.',
                prefixIcon: Icons.description,
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Por favor ingresa una descripción';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            
            // Campo de monto
            TextFormField(
              controller: _amountController,
              decoration: FormStyles.moneyDecoration(
                context: context,
                labelText: 'Monto',
                hintText: '0.00',
                prefixText: 'S/. ',
              ),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Por favor ingresa un monto';
                }
                if (double.tryParse(value) == null) {
                  return 'Por favor ingresa un monto válido';
                }
                if (double.parse(value) <= 0) {
                  return 'El monto debe ser mayor a 0';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            
            // Campo de categoría
            DropdownButtonFormField<Category>(
              value: _selectedCategory,
              decoration: FormStyles.inputDecoration(
                context: context,
                labelText: 'Categoría',
                hintText: 'Selecciona una categoría',
              ),
              items: filteredCategories.map((category) {
                return DropdownMenuItem<Category>(
                  value: category,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _getIconData(category.icon),
                        color: Color(category.color),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(category.name),
                      ),
                      if (category.isDualPurpose)
                        Container(
                          margin: const EdgeInsets.only(left: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.blue.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Text(
                            'DUAL',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue,
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              }).toList(),
              onChanged: (value) => setState(() => _selectedCategory = value),
              validator: (value) {
                if (value == null) {
                  return 'Por favor selecciona una categoría';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            
            // Campo de método de pago
            DropdownButtonFormField<PaymentMethod>(
              value: _selectedPaymentMethod,
              decoration: FormStyles.inputDecoration(
                context: context,
                labelText: 'Método de Pago',
                hintText: 'Selecciona el método de pago',
              ),
              items: PaymentMethod.values.map((method) {
                return DropdownMenuItem<PaymentMethod>(
                  value: method,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _getPaymentMethodIcon(method),
                        color: Theme.of(context).primaryColor,
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(method.paymentMethodString),
                      ),
                    ],
                  ),
                );
              }).toList(),
              onChanged: (value) => setState(() => _selectedPaymentMethod = value!),
            ),
          ],
        ),
      ),
    );
  }

  /// Sección de configuración de recurrencia con estilo de editar perfil
  Widget _buildRecurrenceSettingsSection() {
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
                Icon(Icons.repeat, color: Theme.of(context).primaryColor),
                const SizedBox(width: 12),
                Text(
                  'Configuración de Recurrencia',
                  style: FormStyles.sectionLabelStyle(context),
                ),
              ],
            ),
            const SizedBox(height: 20),
            
            // Campo de modo de ejecución
            DropdownButtonFormField<ExecutionMode>(
              value: _selectedExecutionMode,
              decoration: FormStyles.inputDecoration(
                context: context,
                labelText: 'Modo de Ejecución',
                hintText: 'Selecciona el modo de ejecución',
              ),
              items: ExecutionMode.values.map((mode) {
                String label;
                IconData icon;
                switch (mode) {
                  case ExecutionMode.automatic:
                    label = 'Automático';
                    icon = Icons.autorenew;
                    break;
                  case ExecutionMode.manual:
                    label = 'Manual';
                    icon = Icons.touch_app;
                    break;
                }
                return DropdownMenuItem<ExecutionMode>(
                  value: mode,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        icon,
                        color: Theme.of(context).primaryColor,
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(label),
                      ),
                    ],
                  ),
                );
              }).toList(),
              onChanged: (value) => setState(() => _selectedExecutionMode = value!),
            ),
            const SizedBox(height: 8),
            
            // Descripción del modo de ejecución
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _selectedExecutionMode == ExecutionMode.automatic
                    ? Colors.blue.withOpacity(0.1)
                    : Colors.orange.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: _selectedExecutionMode == ExecutionMode.automatic
                      ? Colors.blue.withOpacity(0.3)
                      : Colors.orange.withOpacity(0.3),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    _selectedExecutionMode == ExecutionMode.automatic
                        ? Icons.autorenew
                        : Icons.touch_app,
                    color: _selectedExecutionMode == ExecutionMode.automatic
                        ? Colors.blue
                        : Colors.orange,
                    size: 16,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _selectedExecutionMode == ExecutionMode.automatic
                          ? 'Se ejecutará automáticamente en las fechas programadas'
                          : 'Requiere confirmación manual antes de cada ejecución',
                      style: TextStyle(
                        fontSize: 12,
                        color: _selectedExecutionMode == ExecutionMode.automatic
                            ? Colors.blue[700]
                            : Colors.orange[700],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            
            // Campo de frecuencia
            DropdownButtonFormField<RecurringPattern>(
              value: _selectedPattern,
              decoration: FormStyles.inputDecoration(
                context: context,
                labelText: 'Frecuencia',
                hintText: 'Selecciona la frecuencia',
              ),
              items: RecurringPattern.values.map((pattern) {
                String label;
                IconData icon;
                switch (pattern) {
                  case RecurringPattern.daily:
                    label = 'Diario';
                    icon = Icons.today;
                    break;
                  case RecurringPattern.weekly:
                    label = 'Semanal';
                    icon = Icons.date_range;
                    break;
                  case RecurringPattern.monthly:
                    label = 'Mensual';
                    icon = Icons.calendar_month;
                    break;
                  case RecurringPattern.yearly:
                    label = 'Anual';
                    icon = Icons.calendar_view_month;
                    break;
                }
                return DropdownMenuItem<RecurringPattern>(
                  value: pattern,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        icon,
                        color: Theme.of(context).primaryColor,
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(label),
                      ),
                    ],
                  ),
                );
              }).toList(),
              onChanged: (value) => setState(() => _selectedPattern = value!),
            ),
            const SizedBox(height: 16),
            
            // Campo de fecha de inicio
            GestureDetector(
              onTap: _selectStartDate,
              child: TextFormField(
                controller: _startDateController,
                enabled: false,
                decoration: FormStyles.dateDecoration(
                  context: context,
                  labelText: 'Fecha de Inicio',
                  hintText: 'Selecciona una fecha',
                  errorText: _startDate == null ? 'La fecha de inicio es obligatoria' : null,
                ),
              ),
            ),
            const SizedBox(height: 16),
            
            // Campo de activación
            Row(
              children: [
                Icon(
                  Icons.power_settings_new,
                  color: Theme.of(context).primaryColor,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Activar inmediatamente',
                        style: FormStyles.formLabelStyle(context),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'La transacción se ejecutará automáticamente',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: _isActive,
                  onChanged: (value) => setState(() => _isActive = value),
                  activeColor: Theme.of(context).primaryColor,
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Campo de notas
            TextFormField(
              controller: _notesController,
              decoration: FormStyles.inputDecoration(
                context: context,
                labelText: 'Notas (opcional)',
                hintText: 'Información adicional...',
                prefixIcon: Icons.note,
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
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _saveTransaction,
        style: ElevatedButton.styleFrom(
          backgroundColor: Theme.of(context).primaryColor,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 2,
        ),
        child: Text(
          widget.transactionId != null 
              ? 'Actualizar Transacción Recurrente'
              : 'Crear Transacción Recurrente',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Future<void> _selectStartDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _startDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (date != null) {
      setState(() {
        _startDate = date;
        _startDateController.text = DateFormat('dd/MM/yyyy').format(date);
      });
    }
  }

  void _saveTransaction() {
    if (_formKey.currentState!.validate()) {
      // Validar que se haya seleccionado una fecha de inicio
      if (_startDate == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Por favor selecciona una fecha de inicio'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }
      final transaction = Transaction(
        id: widget.transactionId ?? DateTime.now().millisecondsSinceEpoch.toString(),
        amount: double.parse(_amountController.text),
        description: _descriptionController.text,
        categoryId: _selectedCategory!.id,
        type: _selectedType,
        date: _startDate!,
        createdAt: _originalCreatedAt ?? DateTime.now(), // Mantener fecha original si es edición
        updatedAt: DateTime.now(),
        notes: _notesController.text.isEmpty ? null : _notesController.text,
        isRecurring: true,
        recurringPattern: _selectedPattern,
        nextRecurringDate: _calculateNextRecurringDate(),
        isActive: _isActive,
        paymentMethod: _selectedPaymentMethod,
        executionMode: _selectedExecutionMode,
        recurringStatus: _selectedExecutionMode == ExecutionMode.manual 
            ? RecurringStatus.pending 
            : RecurringStatus.active,
      );

      if (widget.transactionId != null) {
        // Actualizar transacción existente
        context.read<TransactionBloc>().add(UpdateTransaction(transaction));
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Transacción recurrente "${transaction.description}" actualizada exitosamente',
            ),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        // Crear nueva transacción
        context.read<TransactionBloc>().add(ValidateAndAddTransaction(transaction));
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Transacción recurrente "${transaction.description}" creada exitosamente',
            ),
            backgroundColor: Colors.green,
          ),
        );
      }
      
      context.pop();
    }
  }

  DateTime _calculateNextRecurringDate() {
    if (_startDate == null) return DateTime.now();
    
    switch (_selectedPattern) {
      case RecurringPattern.daily:
        return _startDate!.add(const Duration(days: 1));
      case RecurringPattern.weekly:
        return _startDate!.add(const Duration(days: 7));
      case RecurringPattern.monthly:
        return DateTime(_startDate!.year, _startDate!.month + 1, _startDate!.day);
      case RecurringPattern.yearly:
        return DateTime(_startDate!.year + 1, _startDate!.month, _startDate!.day);
    }
  }

  IconData _getIconData(String iconName) {
    switch (iconName) {
      case 'attach_money':
        return Icons.attach_money;
      case 'trending_up':
        return Icons.trending_up;
      case 'card_giftcard':
        return Icons.card_giftcard;
      case 'fastfood':
        return Icons.fastfood;
      case 'directions_bus':
        return Icons.directions_bus;
      case 'home':
        return Icons.home;
      case 'movie':
        return Icons.movie;
      case 'local_hospital':
        return Icons.local_hospital;
      case 'school':
        return Icons.school;
      case 'shopping_cart':
        return Icons.shopping_cart;
      case 'work':
        return Icons.work;
      case 'restaurant':
        return Icons.restaurant;
      case 'sports':
        return Icons.sports;
      case 'car_rental':
        return Icons.car_rental;
      case 'flight':
        return Icons.flight;
      case 'hotel':
        return Icons.hotel;
      case 'phone':
        return Icons.phone;
      case 'wifi':
        return Icons.wifi;
      case 'electric_bolt':
        return Icons.electric_bolt;
      case 'water_drop':
        return Icons.water_drop;
      default:
        return Icons.category;
    }
  }

  IconData _getPaymentMethodIcon(PaymentMethod method) {
    switch (method) {
      case PaymentMethod.cash:
        return Icons.payments;
      case PaymentMethod.debitCard:
        return Icons.credit_card;
      case PaymentMethod.creditCard:
        return Icons.credit_card;
      case PaymentMethod.bankTransfer:
        return Icons.account_balance;
      case PaymentMethod.yape:
        return Icons.phone_android;
      case PaymentMethod.plin:
        return Icons.phone_android;
      case PaymentMethod.bcp:
        return Icons.account_balance;
      case PaymentMethod.bbva:
        return Icons.account_balance;
      case PaymentMethod.scotiabank:
        return Icons.account_balance;
      case PaymentMethod.interbank:
        return Icons.account_balance;
      case PaymentMethod.deposit:
        return Icons.savings;
      case PaymentMethod.refund:
        return Icons.refresh;
      case PaymentMethod.check:
        return Icons.receipt;
      case PaymentMethod.crypto:
        return Icons.currency_bitcoin;
      case PaymentMethod.other:
        return Icons.more_horiz;
    }
  }
}
