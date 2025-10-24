import 'package:hive/hive.dart';
import 'package:injectable/injectable.dart';
import '../models/category_model.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../transactions/domain/entities/transaction.dart';

abstract class CategoryLocalDataSource {
  Future<void> init();
  Future<List<CategoryModel>> getAllCategories();
  Future<CategoryModel> getCategoryById(String id);
  Future<void> saveCategory(CategoryModel category);
  Future<void> updateCategory(CategoryModel category);
  Future<void> deleteCategory(String id);
  Future<List<CategoryModel>> getCategoriesByType(bool isIncome);
  Future<void> initializeDefaultCategories();
}

@LazySingleton(as: CategoryLocalDataSource)
class CategoryLocalDataSourceImpl implements CategoryLocalDataSource {
  late Box<CategoryModel> _categoryBox;

  @override
  Future<void> init() async {
    try {
      _categoryBox = await Hive.openBox<CategoryModel>(AppConstants.categoriesBox);
      await initializeDefaultCategories();
    } catch (e) {
      // Si hay error de tipo de datos, limpiar y reinicializar
      try {
        await _categoryBox.close();
      } catch (_) {
        // Ignorar errores al cerrar
      }
      await Hive.deleteBoxFromDisk(AppConstants.categoriesBox);
      _categoryBox = await Hive.openBox<CategoryModel>(AppConstants.categoriesBox);
      await initializeDefaultCategories();
    }
  }

  @override
  Future<List<CategoryModel>> getAllCategories() async {
    return _categoryBox.values.toList()
      ..sort((a, b) => a.name.compareTo(b.name));
  }

  @override
  Future<CategoryModel> getCategoryById(String id) async {
    final category = _categoryBox.get(id);
    if (category == null) {
      throw Exception('Category with id $id not found');
    }
    return category;
  }

  @override
  Future<void> saveCategory(CategoryModel category) async {
    await _categoryBox.put(category.id, category);
  }

  @override
  Future<void> updateCategory(CategoryModel category) async {
    await _categoryBox.put(category.id, category);
  }

  @override
  Future<void> deleteCategory(String id) async {
    await _categoryBox.delete(id);
  }

  @override
  Future<List<CategoryModel>> getCategoriesByType(bool isIncome) async {
    return _categoryBox.values
        .where((category) => 
          isIncome ? category.isIncome : category.isExpense
        )
        .toList()
      ..sort((a, b) => a.name.compareTo(b.name));
  }

  @override
  Future<void> initializeDefaultCategories() async {
    // Verificar si ya existen categorías
    if (_categoryBox.isNotEmpty) return;

    final defaultCategories = [
      // Categorías de Gastos
      CategoryModel(
        id: 'cat_food',
        name: 'Alimentación',
        icon: 'restaurant',
        color: 0xFFFF6B6B,
        type: TransactionType.expense,
        isDefault: true,
        isIncome: false,
        isExpense: true,
        isActive: true,
        createdAt: DateTime.now(),
      ),
      CategoryModel(
        id: 'cat_transport',
        name: 'Transporte',
        icon: 'directions_car',
        color: 0xFF4ECDC4,
        type: TransactionType.expense,
        isDefault: true,
        isIncome: false,
        isExpense: true,
        isActive: true,
        createdAt: DateTime.now(),
      ),
      CategoryModel(
        id: 'cat_health',
        name: 'Salud',
        icon: 'local_hospital',
        color: 0xFF45B7D1,
        type: TransactionType.expense,
        isDefault: true,
        isIncome: false,
        isExpense: true,
        isActive: true,
        createdAt: DateTime.now(),
      ),
      CategoryModel(
        id: 'cat_entertainment',
        name: 'Ocio',
        icon: 'movie',
        color: 0xFF96CEB4,
        type: TransactionType.expense,
        isDefault: true,
        isIncome: false,
        isExpense: true,
        isActive: true,
        createdAt: DateTime.now(),
      ),
      CategoryModel(
        id: 'cat_education',
        name: 'Educación',
        icon: 'school',
        color: 0xFFFFEAA7,
        type: TransactionType.expense,
        isDefault: true,
        isIncome: false,
        isExpense: true,
        isActive: true,
        createdAt: DateTime.now(),
      ),
      CategoryModel(
        id: 'cat_clothing',
        name: 'Ropa',
        icon: 'checkroom',
        color: 0xFFDDA0DD,
        type: TransactionType.expense,
        isDefault: true,
        isIncome: false,
        isExpense: true,
        isActive: true,
        createdAt: DateTime.now(),
      ),
      CategoryModel(
        id: 'cat_home',
        name: 'Hogar',
        icon: 'home',
        color: 0xFF98D8C8,
        type: TransactionType.expense,
        isDefault: true,
        isIncome: false,
        isExpense: true,
        isActive: true,
        createdAt: DateTime.now(),
      ),
      CategoryModel(
        id: 'cat_services',
        name: 'Servicios',
        icon: 'build',
        color: 0xFFF7DC6F,
        type: TransactionType.expense,
        isDefault: true,
        isIncome: false,
        isExpense: true,
        isActive: true,
        createdAt: DateTime.now(),
      ),
      CategoryModel(
        id: 'cat_others',
        name: 'Otros',
        icon: 'more_horiz',
        color: 0xFFBB8FCE,
        type: TransactionType.expense,
        isDefault: true,
        isIncome: false,
        isExpense: true,
        isActive: true,
        createdAt: DateTime.now(),
      ),
      
      // Categorías de Ingresos
      CategoryModel(
        id: 'cat_salary',
        name: 'Salario',
        icon: 'work',
        color: 0xFF2ECC71,
        type: TransactionType.income,
        isDefault: true,
        isIncome: true,
        isExpense: false,
        isActive: true,
        createdAt: DateTime.now(),
      ),
      CategoryModel(
        id: 'cat_freelance',
        name: 'Freelance',
        icon: 'laptop',
        color: 0xFF3498DB,
        type: TransactionType.income,
        isDefault: true,
        isIncome: true,
        isExpense: false,
        isActive: true,
        createdAt: DateTime.now(),
      ),
      CategoryModel(
        id: 'cat_business',
        name: 'Negocios',
        icon: 'business',
        color: 0xFFE74C3C,
        type: TransactionType.income,
        isDefault: true,
        isIncome: true,
        isExpense: false,
        isActive: true,
        createdAt: DateTime.now(),
      ),
      CategoryModel(
        id: 'cat_other_income',
        name: 'Otros Ingresos',
        icon: 'attach_money',
        color: 0xFF9B59B6,
        type: TransactionType.income,
        isDefault: true,
        isIncome: true,
        isExpense: false,
        isActive: true,
        createdAt: DateTime.now(),
      ),
    ];

    // Agregar categorías duales (pueden usarse tanto para ingresos como gastos)
    final dualCategories = [
      CategoryModel(
        id: 'cat_gambling',
        name: 'Apuestas',
        icon: 'casino',
        color: 0xFF9C27B0,
        type: TransactionType.income, // Tipo base, pero puede usarse para ambos
        isDefault: true,
        isIncome: true, // Puede usarse para ingresos
        isExpense: true, // Puede usarse para gastos
        isActive: true,
        createdAt: DateTime.now(),
      ),
      CategoryModel(
        id: 'cat_investments_dual',
        name: 'Inversiones',
        icon: 'trending_up',
        color: 0xFF4CAF50,
        type: TransactionType.income,
        isDefault: true,
        isIncome: true,
        isExpense: true,
        isActive: true,
        createdAt: DateTime.now(),
      ),
      CategoryModel(
        id: 'cat_sales',
        name: 'Ventas',
        icon: 'sell',
        color: 0xFF2196F3,
        type: TransactionType.income,
        isDefault: true,
        isIncome: true,
        isExpense: true,
        isActive: true,
        createdAt: DateTime.now(),
      ),
      CategoryModel(
        id: 'cat_refunds',
        name: 'Reembolsos',
        icon: 'money_off',
        color: 0xFFFF9800,
        type: TransactionType.income,
        isDefault: true,
        isIncome: true,
        isExpense: true,
        isActive: true,
        createdAt: DateTime.now(),
      ),
    ];

    // Combinar todas las categorías
    final allCategories = [...defaultCategories, ...dualCategories];

    for (final category in allCategories) {
      await _categoryBox.put(category.id, category);
    }
  }
}
