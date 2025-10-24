import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/router/app_router.dart';
import '../bloc/transaction_bloc.dart';
import '../bloc/transaction_event.dart';
import '../bloc/transaction_state.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/usecases/add_transaction.dart';
import '../../../../shared/widgets/balance_alert_dialog.dart';
import '../../../../core/utils/balance_validator.dart';
import '../../../categories/presentation/bloc/category_bloc.dart';
import '../../../categories/presentation/bloc/category_event.dart';
import '../../../categories/presentation/bloc/category_state.dart';
import '../../../categories/domain/entities/category.dart';
import '../../../../shared/theme/form_styles.dart';
import '../../../../shared/widgets/custom_button.dart';

class AddTransactionPage extends StatefulWidget {
  final Transaction? transaction;

  const AddTransactionPage({
    super.key,
    this.transaction,
  });

  @override
  State<AddTransactionPage> createState() => _AddTransactionPageState();
}

class _AddTransactionPageState extends State<AddTransactionPage> {
  final _formKey = GlobalKey<FormState>();
  late TransactionType _selectedType;
  late double _amount;
  late String _description;
  late String _categoryId;
  late DateTime _selectedDate;
  late PaymentMethod _paymentMethod;

  @override
  void initState() {
    super.initState();
    if (widget.transaction != null) {
      _selectedType = widget.transaction!.type;
      _amount = widget.transaction!.amount;
      _description = widget.transaction!.description;
      _categoryId = widget.transaction!.categoryId;
      _selectedDate = widget.transaction!.date;
      _paymentMethod = widget.transaction!.paymentMethod ?? PaymentMethod.cash;
    } else {
      _selectedType = TransactionType.expense;
      _amount = 0.0;
      _description = '';
      _categoryId = 'cat1'; // Categoría por defecto
      _selectedDate = DateTime.now();
      _paymentMethod = PaymentMethod.cash;
    }
    
    // Cargar categorías reales
    context.read<CategoryBloc>().add(const LoadCategories());
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CategoryBloc, CategoryState>(
      builder: (context, categoryState) {
        List<Category> availableCategories = [];
        
        if (categoryState is CategoryLoaded) {
          availableCategories = categoryState.categories
              .where((cat) => cat.canBeUsedFor(_selectedType))
              .toList();
        } else {
          // Fallback a categorías básicas si no están cargadas
          availableCategories = [
            Category(
              id: 'cat1', 
              name: 'Alimentación', 
              icon: 'fastfood', 
              color: 0xFFF44336, 
              type: TransactionType.expense,
              isDefault: true,
              isIncome: false,
              isExpense: true,
              isActive: true,
              createdAt: DateTime.now(),
            ),
            Category(
              id: 'cat2', 
              name: 'Transporte', 
              icon: 'directions_bus', 
              color: 0xFF2196F3, 
              type: TransactionType.expense,
              isDefault: true,
              isIncome: false,
              isExpense: true,
              isActive: true,
              createdAt: DateTime.now(),
            ),
            Category(
              id: 'cat3', 
              name: 'Salario', 
              icon: 'attach_money', 
              color: 0xFF4CAF50, 
              type: TransactionType.income,
              isDefault: true,
              isIncome: true,
              isExpense: false,
              isActive: true,
              createdAt: DateTime.now(),
            ),
          ].where((cat) => cat.canBeUsedFor(_selectedType)).toList();
        }
        
        if (!availableCategories.any((cat) => cat.id == _categoryId) && availableCategories.isNotEmpty) {
          _categoryId = availableCategories.first.id;
        }
        
        return Scaffold(
          appBar: AppBar(
            title: Text(
              widget.transaction != null ? 'Editar Transacción' : 'Nueva Transacción',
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
              if (state is TransactionSuccess) {
                // Mostrar mensaje de éxito
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.message),
                    backgroundColor: Colors.green,
                  ),
                );
                // Navegar de vuelta a la lista (ya se recargó automáticamente en el BLoC)
                context.go(AppRouter.home);
              } else if (state is TransactionError) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.message),
                    backgroundColor: Colors.red,
                  ),
                );
              } else if (state is TransactionValidationRequired) {
                _showBalanceAlert(context, state.validationResult);
              }
            },
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Tipo de transacción - Mantener el estilo con colores
                    _buildTransactionTypeSection(),
                    const SizedBox(height: 24),
                    
                    // Formulario de transacción - Usar estilo de editar perfil
                    _buildTransactionDetailsSection(availableCategories),
                    const SizedBox(height: 32),
                    
                    // Botón de guardar
                    _buildSaveButton(),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  /// Sección de tipo de transacción con estilo de colores
  Widget _buildTransactionTypeSection() {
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
  Widget _buildTransactionDetailsSection(List<Category> availableCategories) {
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
            
            // Campo de monto
            TextFormField(
              initialValue: _amount == 0.0 ? '' : _amount.toString(),
              decoration: FormStyles.moneyDecoration(
                context: context,
                labelText: 'Monto',
                hintText: 'Ingresa el monto',
                prefixText: 'S/. ',
              ),
              keyboardType: TextInputType.number,
              onChanged: (value) {
                _amount = double.tryParse(value) ?? 0.0;
              },
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Por favor ingresa un monto';
                }
                if (double.tryParse(value) == null) {
                  return 'Por favor ingresa un número válido';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            
            // Campo de descripción
            TextFormField(
              initialValue: _description,
              decoration: FormStyles.inputDecoration(
                context: context,
                labelText: 'Descripción',
                hintText: 'Ingresa una descripción',
                prefixIcon: Icons.description,
              ),
              onChanged: (value) => _description = value,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Por favor ingresa una descripción';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            
            // Campo de categoría
            DropdownButtonFormField<String>(
              value: _categoryId.isEmpty ? null : _categoryId,
              decoration: FormStyles.inputDecoration(
                context: context,
                labelText: 'Categoría',
                hintText: 'Selecciona una categoría',
                prefixIcon: Icons.category,
              ),
              items: availableCategories.map((category) {
                return DropdownMenuItem(
                  value: category.id,
                  child: Row(
                    children: [
                      Icon(
                        _getIconData(category.icon),
                        color: Color(category.color),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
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
              onChanged: (value) => setState(() => _categoryId = value ?? ''),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Por favor selecciona una categoría';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            
            // Campo de método de pago
            DropdownButtonFormField<PaymentMethod>(
              value: _paymentMethod,
              decoration: FormStyles.inputDecoration(
                context: context,
                labelText: 'Método de Pago',
                hintText: 'Selecciona el método de pago',
                prefixIcon: Icons.payment,
              ),
              items: PaymentMethod.values.map((method) {
                return DropdownMenuItem<PaymentMethod>(
                  value: method,
                  child: Text(method.paymentMethodString),
                );
              }).toList(),
              onChanged: (value) => setState(() => _paymentMethod = value!),
            ),
            const SizedBox(height: 16),
            
            // Campo de fecha
            GestureDetector(
              onTap: () async {
                final DateTime? picked = await showDatePicker(
                  context: context,
                  initialDate: _selectedDate,
                  firstDate: DateTime(2000),
                  lastDate: DateTime.now(),
                );
                if (picked != null && picked != _selectedDate) {
                  setState(() {
                    _selectedDate = picked;
                  });
                }
              },
              child: TextFormField(
                enabled: false,
                initialValue: DateFormat('dd/MM/yyyy').format(_selectedDate),
                decoration: FormStyles.dateDecoration(
                  context: context,
                  labelText: 'Fecha',
                  hintText: 'Selecciona una fecha',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Botón de guardar con estilo consistente
  Widget _buildSaveButton() {
    return SaveButton(
      text: widget.transaction != null ? 'Actualizar Transacción' : 'Crear Transacción',
      onPressed: _saveTransaction,
      isUpdate: widget.transaction != null,
    );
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
      case 'casino':
        return Icons.casino;
      case 'sell':
        return Icons.sell;
      case 'money_off':
        return Icons.money_off;
      case 'restaurant':
        return Icons.restaurant;
      case 'directions_car':
        return Icons.directions_car;
      case 'build':
        return Icons.build;
      case 'more_horiz':
        return Icons.more_horiz;
      case 'work':
        return Icons.work;
      case 'laptop':
        return Icons.laptop;
      case 'business':
        return Icons.business;
      default:
        return Icons.category;
    }
  }

  void _saveTransaction() {
    if (_formKey.currentState!.validate()) {
      final now = DateTime.now();
      final transaction = widget.transaction?.copyWith(
        amount: _amount,
        description: _description,
        categoryId: _categoryId,
        type: _selectedType,
        date: _selectedDate,
        updatedAt: now,
        paymentMethod: _paymentMethod,
      ) ?? Transaction(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        amount: _amount,
        description: _description,
        categoryId: _categoryId,
        type: _selectedType,
        date: _selectedDate,
        createdAt: now,
        updatedAt: now,
        paymentMethod: _paymentMethod,
      );

      if (widget.transaction != null) {
        context.read<TransactionBloc>().add(UpdateTransaction(transaction));
      } else {
        // Usar la nueva validación con alertas de balance
        context.read<TransactionBloc>().add(ValidateAndAddTransaction(transaction));
      }
    }
  }

  void _showBalanceAlert(BuildContext context, TransactionValidationResult validationResult) {
    BalanceAlertDialog.show(
      context,
      validationResult.balanceValidation,
      onConfirm: () {
        // Solo confirmar si es una advertencia de balance bajo
        if (validationResult.balanceValidation.alertType == BalanceAlertType.lowBalance) {
          // Confirmar la transacción a pesar de la advertencia
          context.read<TransactionBloc>().add(
            ConfirmTransactionWithAlert(validationResult.transaction),
          );
            } else {
              // Para "Fondos Insuficientes", solo cerrar el diálogo sin guardar
              context.go(AppRouter.home);
            }
      },
      onCancel: () {
        // Cancelar la transacción
        context.go(AppRouter.home);
      },
    );
  }
}
