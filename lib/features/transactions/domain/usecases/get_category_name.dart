import 'package:injectable/injectable.dart';
import '../../../categories/domain/repositories/category_repository.dart';

@singleton
class GetCategoryName {
  final CategoryRepository _categoryRepository;

  GetCategoryName(this._categoryRepository);

  Future<String> call(String categoryId) async {
    final result = await _categoryRepository.getCategoryById(categoryId);
    return result.fold(
      (failure) => 'Categoría no encontrada',
      (category) => category.name,
    );
  }

  /// Método para obtener múltiples nombres de categorías de una vez
  Future<Map<String, String>> getCategoryNames(List<String> categoryIds) async {
    final Map<String, String> categoryNames = {};
    
    for (String categoryId in categoryIds) {
      final result = await _categoryRepository.getCategoryById(categoryId);
      result.fold(
        (failure) => categoryNames[categoryId] = 'Categoría no encontrada',
        (category) => categoryNames[categoryId] = category.name,
      );
    }
    
    return categoryNames;
  }
}
