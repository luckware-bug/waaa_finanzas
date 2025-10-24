import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../entities/category.dart';
import '../repositories/category_repository.dart';

@injectable
class GetCategories {
  final CategoryRepository repository;

  GetCategories(this.repository);

  Future<Either<Failure, List<Category>>> call() async {
    return await repository.getAllCategories();
  }
}

@injectable
class GetCategoriesByType {
  final CategoryRepository repository;

  GetCategoriesByType(this.repository);

  Future<Either<Failure, List<Category>>> call(bool isIncome) async {
    return await repository.getCategoriesByType(isIncome);
  }
}

@injectable
class GetCategoryById {
  final CategoryRepository repository;

  GetCategoryById(this.repository);

  Future<Either<Failure, Category>> call(String id) async {
    return await repository.getCategoryById(id);
  }
}
