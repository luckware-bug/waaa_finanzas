import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../entities/category.dart';
import '../repositories/category_repository.dart';

@injectable
class AddCategory {
  final CategoryRepository repository;

  AddCategory(this.repository);

  Future<Either<Failure, void>> call(Category category) async {
    // Validaciones básicas
    if (category.name.trim().isEmpty) {
      return Left(ValidationFailure('El nombre de la categoría es obligatorio'));
    }

    if (category.icon.trim().isEmpty) {
      return Left(ValidationFailure('El icono de la categoría es obligatorio'));
    }

    return await repository.saveCategory(category);
  }
}
