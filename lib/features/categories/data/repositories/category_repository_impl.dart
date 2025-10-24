import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/category.dart';
import '../../domain/repositories/category_repository.dart';
import '../datasources/category_local_datasource.dart';
import '../models/category_model.dart';
import '../../../transactions/domain/entities/transaction.dart';

@LazySingleton(as: CategoryRepository)
class CategoryRepositoryImpl implements CategoryRepository {
  final CategoryLocalDataSource localDataSource;

  CategoryRepositoryImpl(this.localDataSource);

  @override
  Future<Either<Failure, List<Category>>> getAllCategories() async {
    try {
      final categoryModels = await localDataSource.getAllCategories();
      return Right(categoryModels.map((model) => model.toEntity()).toList());
    } catch (e) {
      return Left(CacheFailure());
    }
  }

  @override
  Future<Either<Failure, Category>> getCategoryById(String id) async {
    try {
      final categoryModel = await localDataSource.getCategoryById(id);
      return Right(categoryModel.toEntity());
    } catch (e) {
      return Left(CacheFailure());
    }
  }

  @override
  Future<Either<Failure, void>> saveCategory(Category category) async {
    try {
      await localDataSource.saveCategory(CategoryModel.fromEntity(category));
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure());
    }
  }

  @override
  Future<Either<Failure, void>> updateCategory(Category category) async {
    try {
      await localDataSource.updateCategory(CategoryModel.fromEntity(category));
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure());
    }
  }

  @override
  Future<Either<Failure, void>> deleteCategory(String id) async {
    try {
      await localDataSource.deleteCategory(id);
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure());
    }
  }

  @override
  Future<Either<Failure, List<Category>>> getCategoriesByType(bool isIncome) async {
    try {
      final categoryModels = await localDataSource.getCategoriesByType(isIncome);
      return Right(categoryModels.map((model) => model.toEntity()).toList());
    } catch (e) {
      return Left(CacheFailure());
    }
  }

  /// Obtiene categorías que pueden usarse para el tipo de transacción especificado
  Future<Either<Failure, List<Category>>> getCategoriesForTransactionType(TransactionType type) async {
    try {
      final allCategories = await localDataSource.getAllCategories();
      final filteredCategories = allCategories.where((model) {
        final entity = model.toEntity();
        return entity.canBeUsedFor(type);
      }).toList();
      
      return Right(filteredCategories.map((model) => model.toEntity()).toList());
    } catch (e) {
      return Left(CacheFailure());
    }
  }

  /// Obtiene categorías duales (que pueden usarse tanto para ingresos como gastos)
  Future<Either<Failure, List<Category>>> getDualPurposeCategories() async {
    try {
      final allCategories = await localDataSource.getAllCategories();
      final dualCategories = allCategories.where((model) {
        final entity = model.toEntity();
        return entity.isDualPurpose;
      }).toList();
      
      return Right(dualCategories.map((model) => model.toEntity()).toList());
    } catch (e) {
      return Left(CacheFailure());
    }
  }
}
