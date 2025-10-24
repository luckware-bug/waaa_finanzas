import 'package:injectable/injectable.dart';
import '../../../../core/constants/app_constants.dart';
import '../../domain/entities/category.dart';
import '../../../transactions/domain/entities/transaction.dart';
import '../datasources/category_local_datasource.dart';
import '../models/category_model.dart';

@injectable
class DualCategoryInitializer {
  final CategoryLocalDataSource _localDataSource;

  DualCategoryInitializer(this._localDataSource);

  /// Inicializa las categorías duales (que pueden usarse tanto para ingresos como gastos)
  Future<void> initializeDualCategories() async {
    final dualCategories = [
      _createDualCategory(
        name: 'Apuestas',
        icon: 'casino',
        color: 0xFF9C27B0, // Purple
      ),
      _createDualCategory(
        name: 'Inversiones',
        icon: 'trending_up',
        color: 0xFF4CAF50, // Green
      ),
      _createDualCategory(
        name: 'Ventas',
        icon: 'sell',
        color: 0xFF2196F3, // Blue
      ),
      _createDualCategory(
        name: 'Reembolsos',
        icon: 'money_off',
        color: 0xFFFF9800, // Orange
      ),
    ];

    for (final category in dualCategories) {
      try {
        // Verificar si la categoría ya existe
        final existingCategories = await _localDataSource.getAllCategories();
        final exists = existingCategories.any((cat) => cat.name == category.name);
        
        if (!exists) {
          await _localDataSource.saveCategory(CategoryModel.fromEntity(category));
        }
      } catch (e) {
        // Si hay error, continuar con la siguiente categoría
        continue;
      }
    }
  }

  /// Crea una categoría dual (puede usarse tanto para ingresos como gastos)
  Category _createDualCategory({
    required String name,
    required String icon,
    required int color,
  }) {
    final now = DateTime.now();
    return Category(
      id: 'dual_${name.toLowerCase()}_${now.millisecondsSinceEpoch}',
      name: name,
      icon: icon,
      color: color,
      type: TransactionType.income, // Tipo base, pero puede usarse para ambos
      isDefault: false,
      isIncome: true, // Puede usarse para ingresos
      isExpense: true, // Puede usarse para gastos
      isActive: true,
      createdAt: now,
    );
  }

  /// Verifica si las categorías duales están inicializadas
  Future<bool> areDualCategoriesInitialized() async {
    try {
      final categories = await _localDataSource.getAllCategories();
      final dualCategories = categories.where((cat) => 
        cat.isIncome && cat.isExpense
      ).toList();
      
      return dualCategories.length >= AppConstants.dualPurposeCategories.length;
    } catch (e) {
      return false;
    }
  }

  /// Obtiene las categorías duales existentes
  Future<List<Category>> getExistingDualCategories() async {
    try {
      final categories = await _localDataSource.getAllCategories();
      return categories.where((cat) => 
        cat.isIncome && cat.isExpense
      ).map((model) => model.toEntity()).toList();
    } catch (e) {
      return [];
    }
  }
}
