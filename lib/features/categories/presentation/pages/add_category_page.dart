import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../bloc/category_bloc.dart';
import '../bloc/category_event.dart';
import '../bloc/category_state.dart';
import '../../domain/entities/category.dart';
import '../../../transactions/domain/entities/transaction.dart';
import '../../../../shared/theme/form_styles.dart';
import '../../../../shared/widgets/custom_button.dart';

class AddCategoryPage extends StatefulWidget {
  final Category? category;

  const AddCategoryPage({
    super.key,
    this.category,
  });

  @override
  State<AddCategoryPage> createState() => _AddCategoryPageState();
}

class _AddCategoryPageState extends State<AddCategoryPage> {
  final _formKey = GlobalKey<FormState>();
  late String _name;
  late String _icon;
  late int _color;
  late String _categoryType;

  // Lista de iconos disponibles
  final List<String> _availableIcons = [
    'attach_money',
    'trending_up',
    'card_giftcard',
    'fastfood',
    'directions_bus',
    'home',
    'movie',
    'local_hospital',
    'school',
    'shopping_cart',
    'work',
    'restaurant',
    'sports',
    'car_rental',
    'flight',
    'hotel',
    'phone',
    'wifi',
    'electric_bolt',
    'water_drop',
    // Iconos para categorías duales
    'casino',
    'sell',
    'money_off',
    'directions_car',
    'build',
    'more_horiz',
    'checkroom',
    'laptop',
    'business',
  ];

  // Lista de colores disponibles
  final List<int> _availableColors = [
    0xFF4CAF50, // Verde
    0xFF2196F3, // Azul
    0xFFF44336, // Rojo
    0xFFFF9800, // Naranja
    0xFF9C27B0, // Púrpura
    0xFF00BCD4, // Cian
    0xFFE91E63, // Rosa
    0xFF8BC34A, // Verde claro
    0xFFFFC107, // Amarillo
    0xFF607D8B, // Azul gris
  ];

  @override
  void initState() {
    super.initState();
    if (widget.category != null) {
      _name = widget.category!.name;
      _icon = widget.category!.icon;
      _color = widget.category!.color;
      // Determinar el tipo de categoría basado en isIncome y isExpense
      if (widget.category!.isIncome && widget.category!.isExpense) {
        _categoryType = 'dual';
      } else if (widget.category!.isIncome) {
        _categoryType = 'income';
      } else {
        _categoryType = 'expense';
      }
    } else {
      _name = '';
      _icon = _availableIcons.first;
      _color = _availableColors.first;
      _categoryType = 'expense'; // Valor por defecto
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.category != null ? 'Editar Categoría' : 'Nueva Categoría',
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
            onPressed: _saveCategory,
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
      body: BlocListener<CategoryBloc, CategoryState>(
        listener: (context, state) {
          if (state is CategorySuccess) {
            // Mostrar mensaje de éxito
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.green,
              ),
            );
            // Navegar de vuelta a la lista
            context.go('/');
          } else if (state is CategoryError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Tipo de categoría - Mantener el estilo con colores
                _buildTransactionTypeSection(),
                const SizedBox(height: 24),
                
                // Formulario de categoría - Usar estilo de editar perfil
                _buildCategoryDetailsSection(),
                const SizedBox(height: 32),
                
                // Botón de guardar
                _buildSaveButton(),
              ],
            ),
          ),
        ),
      ),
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
      case 'casino':
        return Icons.casino;
      case 'sell':
        return Icons.sell;
      case 'money_off':
        return Icons.money_off;
      case 'directions_car':
        return Icons.directions_car;
      case 'build':
        return Icons.build;
      case 'more_horiz':
        return Icons.more_horiz;
      case 'checkroom':
        return Icons.checkroom;
      case 'laptop':
        return Icons.laptop;
      case 'business':
        return Icons.business;
      default:
        return Icons.category;
    }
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
                Icon(Icons.category, color: Theme.of(context).primaryColor),
                const SizedBox(width: 12),
                Text(
                  'Tipo de Categoría',
                  style: FormStyles.sectionLabelStyle(context),
                ),
              ],
            ),
            const SizedBox(height: 20),
            
            // Selector con colores como en el formulario de transacciones
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _categoryType = 'income'),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                      decoration: BoxDecoration(
                        color: _categoryType == 'income' 
                            ? Colors.green.withOpacity(0.1) 
                            : Colors.grey.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: _categoryType == 'income' 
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
                            color: _categoryType == 'income' ? Colors.green : Colors.grey,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Ingreso',
                            style: TextStyle(
                              color: _categoryType == 'income' ? Colors.green : Colors.grey,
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
                    onTap: () => setState(() => _categoryType = 'expense'),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                      decoration: BoxDecoration(
                        color: _categoryType == 'expense' 
                            ? Colors.red.withOpacity(0.1) 
                            : Colors.grey.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: _categoryType == 'expense' 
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
                            color: _categoryType == 'expense' ? Colors.red : Colors.grey,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Gasto',
                            style: TextStyle(
                              color: _categoryType == 'expense' ? Colors.red : Colors.grey,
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
            const SizedBox(height: 12),
            
            // Opción Dual
            GestureDetector(
              onTap: () => setState(() => _categoryType = 'dual'),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                decoration: BoxDecoration(
                  color: _categoryType == 'dual' 
                      ? Colors.blue.withOpacity(0.1) 
                      : Colors.grey.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _categoryType == 'dual' 
                        ? Colors.blue 
                        : Colors.grey.withOpacity(0.3),
                    width: 2,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.swap_horiz,
                      color: _categoryType == 'dual' ? Colors.blue : Colors.grey,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Dual (Ingresos y Gastos)',
                      style: TextStyle(
                        color: _categoryType == 'dual' ? Colors.blue : Colors.grey,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Sección de detalles de la categoría con estilo de editar perfil
  Widget _buildCategoryDetailsSection() {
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
                  'Detalles de la Categoría',
                  style: FormStyles.sectionLabelStyle(context),
                ),
              ],
            ),
            const SizedBox(height: 20),
            
            // Campo de nombre
            TextFormField(
              initialValue: _name,
              decoration: FormStyles.inputDecoration(
                context: context,
                labelText: 'Nombre de la categoría',
                hintText: 'Ingresa el nombre de la categoría',
                prefixIcon: Icons.category,
              ),
              onChanged: (value) => _name = value,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Por favor ingresa un nombre';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Campo de icono
            DropdownButtonFormField<String>(
              value: _icon,
              decoration: FormStyles.inputDecoration(
                context: context,
                labelText: 'Icono',
                hintText: 'Selecciona un icono',
                prefixIcon: Icons.emoji_emotions,
              ),
              items: _availableIcons.map((iconName) {
                return DropdownMenuItem(
                  value: iconName,
                  child: Row(
                    children: [
                      Icon(_getIconData(iconName)),
                      const SizedBox(width: 8),
                      Text(iconName),
                    ],
                  ),
                );
              }).toList(),
              onChanged: (value) => setState(() => _icon = value!),
            ),
            const SizedBox(height: 20),

            // Campo de color
            Text(
              'Color',
              style: FormStyles.formLabelStyle(context),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: _availableColors.map((color) {
                return GestureDetector(
                  onTap: () => setState(() => _color = color),
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: Color(color),
                      shape: BoxShape.circle,
                      border: _color == color
                          ? Border.all(color: Theme.of(context).primaryColor, width: 3)
                          : Border.all(color: Colors.grey.withOpacity(0.3), width: 1),
                      boxShadow: _color == color
                          ? [
                              BoxShadow(
                                color: Theme.of(context).primaryColor.withOpacity(0.3),
                                blurRadius: 8,
                                spreadRadius: 2,
                              ),
                            ]
                          : null,
                    ),
                    child: _color == color
                        ? Icon(
                            Icons.check,
                            color: Colors.white,
                            size: 20,
                          )
                        : null,
                  ),
                );
              }).toList(),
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
            text: widget.category != null ? 'Actualizar Categoría' : 'Crear Categoría',
            onPressed: _saveCategory,
            icon: widget.category != null ? Icons.update : Icons.add,
          )
        : SaveButton(
            text: widget.category != null ? 'Actualizar Categoría' : 'Crear Categoría',
            onPressed: _saveCategory,
            isUpdate: widget.category != null,
          );
  }

  void _saveCategory() {
    if (_formKey.currentState!.validate()) {
      final now = DateTime.now();
      
      // Determinar los valores de isIncome e isExpense basados en _categoryType
      bool isIncome;
      bool isExpense;
      TransactionType type;
      
      switch (_categoryType) {
        case 'income':
          isIncome = true;
          isExpense = false;
          type = TransactionType.income;
          break;
        case 'expense':
          isIncome = false;
          isExpense = true;
          type = TransactionType.expense;
          break;
        case 'dual':
          isIncome = true;
          isExpense = true;
          type = TransactionType.income; // Tipo base, pero puede usarse para ambos
          break;
        default:
          isIncome = false;
          isExpense = true;
          type = TransactionType.expense;
      }
      
      final category = widget.category?.copyWith(
        name: _name,
        icon: _icon,
        isIncome: isIncome,
        isExpense: isExpense,
        color: _color,
        type: type,
      ) ?? Category(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: _name,
        icon: _icon,
        color: _color,
        type: type,
        isDefault: false,
        createdAt: now,
        isIncome: isIncome,
        isExpense: isExpense,
        isActive: true,
      );

      if (widget.category != null) {
        context.read<CategoryBloc>().add(UpdateCategory(category));
      } else {
        context.read<CategoryBloc>().add(AddCategory(category));
      }
    }
  }
}
