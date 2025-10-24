import 'package:equatable/equatable.dart';
import '../../domain/entities/category.dart';

abstract class CategoryState extends Equatable {
  const CategoryState();

  @override
  List<Object?> get props => [];
}

class CategoryInitial extends CategoryState {
  const CategoryInitial();
}

class CategoryLoading extends CategoryState {
  const CategoryLoading();
}

class CategoryLoaded extends CategoryState {
  final List<Category> categories;
  final List<Category> filteredCategories;

  const CategoryLoaded({
    required this.categories,
    required this.filteredCategories,
  });

  @override
  List<Object?> get props => [categories, filteredCategories];

  CategoryLoaded copyWith({
    List<Category>? categories,
    List<Category>? filteredCategories,
  }) {
    return CategoryLoaded(
      categories: categories ?? this.categories,
      filteredCategories: filteredCategories ?? this.filteredCategories,
    );
  }
}

class CategoryError extends CategoryState {
  final String message;

  const CategoryError(this.message);

  @override
  List<Object?> get props => [message];
}

class CategorySuccess extends CategoryState {
  final String message;

  const CategorySuccess(this.message);

  @override
  List<Object?> get props => [message];
}
