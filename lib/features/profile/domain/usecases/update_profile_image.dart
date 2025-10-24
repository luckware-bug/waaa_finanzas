import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../repositories/user_repository.dart';

@injectable
class UpdateProfileImage {
  final UserRepository repository;

  UpdateProfileImage(this.repository);

  Future<Either<Failure, void>> call(String imagePath) async {
    if (imagePath.trim().isEmpty) {
      return Left(ValidationFailure('La ruta de la imagen no puede estar vacía'));
    }

    return await repository.updateProfileImage(imagePath);
  }
}
