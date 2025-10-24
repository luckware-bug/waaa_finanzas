import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../domain/usecases/add_category.dart' as add_category;
import '../../domain/usecases/get_categories.dart';
import '../../domain/usecases/update_category.dart' as update_category;
import '../../domain/usecases/delete_category.dart' as delete_category;
import 'category_event.dart';
import 'category_state.dart';

@singleton
class CategoryBloc extends Bloc<CategoryEvent, CategoryState> {
  final add_category.AddCategory _addCategory;
  final GetCategories _getCategories;
  final GetCategoriesByType _getCategoriesByType;
  final update_category.UpdateCategory _updateCategory;
  final delete_category.DeleteCategory _deleteCategory;

  CategoryBloc(
    this._addCategory,
    this._getCategories,
    this._getCategoriesByType,
    this._updateCategory,
    this._deleteCategory,
  ) : super(const CategoryInitial()) {
    on<LoadCategories>(_onLoadCategories);
    on<AddCategory>(_onAddCategory);
    on<UpdateCategory>(_onUpdateCategory);
    on<DeleteCategory>(_onDeleteCategory);
    on<FilterCategoriesByType>(_onFilterCategoriesByType);
    on<ClearFilters>(_onClearFilters);
  }

  Future<void> _onLoadCategories(LoadCategories event, Emitter<CategoryState> emit) async {
    emit(const CategoryLoading());

    final result = await _getCategories();
    result.fold(
      (failure) => emit(CategoryError('Error al cargar categorías')),
      (categories) => emit(CategoryLoaded(
        categories: categories,
        filteredCategories: categories,
      )),
    );
  }

  Future<void> _onAddCategory(AddCategory event, Emitter<CategoryState> emit) async {
    final result = await _addCategory(event.category);
    result.fold(
      (failure) => emit(CategoryError('Error al agregar categoría')),
      (_) {
        emit(const CategorySuccess('Categoría agregada exitosamente'));
        add(const LoadCategories()); // Recargar categorías
      },
    );
  }

  Future<void> _onUpdateCategory(UpdateCategory event, Emitter<CategoryState> emit) async {
    final result = await _updateCategory(event.category);
    result.fold(
      (failure) => emit(CategoryError('Error al actualizar categoría')),
      (_) {
        emit(const CategorySuccess('Categoría actualizada exitosamente'));
        add(const LoadCategories()); // Recargar categorías
      },
    );
  }

  Future<void> _onDeleteCategory(DeleteCategory event, Emitter<CategoryState> emit) async {
    final result = await _deleteCategory(event.id);
    result.fold(
      (failure) => emit(CategoryError('Error al eliminar categoría')),
      (_) {
        emit(const CategorySuccess('Categoría eliminada exitosamente'));
        add(const LoadCategories()); // Recargar categorías
      },
    );
  }

  Future<void> _onFilterCategoriesByType(FilterCategoriesByType event, Emitter<CategoryState> emit) async {
    if (state is CategoryLoaded) {
      final currentState = state as CategoryLoaded;
      final result = await _getCategoriesByType(event.isIncome);
      result.fold(
        (failure) => emit(CategoryError('Error al filtrar categorías')),
        (filteredCategories) => emit(currentState.copyWith(filteredCategories: filteredCategories)),
      );
    }
  }

  Future<void> _onClearFilters(ClearFilters event, Emitter<CategoryState> emit) async {
    final currentState = state;
    if (currentState is CategoryLoaded) {
      emit(currentState.copyWith(
        filteredCategories: currentState.categories,
      ));
    }
  }
}
