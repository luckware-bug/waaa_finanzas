import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/user_repository.dart';
import '../datasources/user_local_datasource.dart';
import '../models/user_model.dart';

@LazySingleton(as: UserRepository)
class UserRepositoryImpl implements UserRepository {
  final UserLocalDataSource localDataSource;

  UserRepositoryImpl(this.localDataSource);

  @override
  Future<Either<Failure, User>> getUser() async {
    try {
      final userModel = await localDataSource.getUser();
      if (userModel == null) {
        // Crear un usuario por defecto si no existe
        final defaultUser = UserModel(
          id: 'default_user',
          name: 'Usuario Ejemplo',
          email: 'usuario@ejemplo.com',
          phone: '+51 999 999 999',
          location: 'Lima, Perú',
          birthDate: DateTime(1990, 1, 1),
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        await localDataSource.saveUser(defaultUser);
        return Right(defaultUser.toEntity());
      }
      return Right(userModel.toEntity());
    } catch (e) {
      return Left(CacheFailure());
    }
  }

  @override
  Future<Either<Failure, void>> saveUser(User user) async {
    try {
      final model = UserModel.fromEntity(user);
      await localDataSource.saveUser(model);
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure());
    }
  }

  @override
  Future<Either<Failure, void>> updateUser(User user) async {
    try {
      final model = UserModel.fromEntity(user);
      await localDataSource.updateUser(model);
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure());
    }
  }

  @override
  Future<Either<Failure, void>> deleteUser() async {
    try {
      await localDataSource.deleteUser();
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure());
    }
  }

  @override
  Future<Either<Failure, void>> updateProfileImage(String imagePath) async {
    try {
      await localDataSource.updateProfileImage(imagePath);
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure());
    }
  }
}
