import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../entities/user.dart';
import '../repositories/user_repository.dart';

@injectable
class UpdateUser {
  final UserRepository repository;

  UpdateUser(this.repository);

  Future<Either<Failure, void>> call(User user) async {
    // Validaciones de negocio
    if (user.name.trim().isEmpty) {
      return Left(ValidationFailure('El nombre es obligatorio'));
    }

    if (user.email.trim().isEmpty) {
      return Left(ValidationFailure('El correo electrónico es obligatorio'));
    }

    if (!user.email.contains('@')) {
      return Left(ValidationFailure('El correo electrónico no es válido'));
    }

    // Actualizar la fecha de modificación
    final updatedUser = user.copyWith(updatedAt: DateTime.now());
    return await repository.updateUser(updatedUser);
  }
}
