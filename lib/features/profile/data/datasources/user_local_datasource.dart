import 'package:hive/hive.dart';
import 'package:injectable/injectable.dart';
import '../models/user_model.dart';
import '../../../../core/constants/app_constants.dart';

abstract class UserLocalDataSource {
  Future<void> init();
  Future<UserModel?> getUser();
  Future<void> saveUser(UserModel user);
  Future<void> updateUser(UserModel user);
  Future<void> deleteUser();
  Future<void> updateProfileImage(String imagePath);
}

@LazySingleton(as: UserLocalDataSource)
class UserLocalDataSourceImpl implements UserLocalDataSource {
  late Box<UserModel> _userBox;

  @override
  Future<void> init() async {
    try {
      _userBox = await Hive.openBox<UserModel>(AppConstants.userBox);
    } catch (e) {
      // Si hay error al abrir la caja, la eliminamos y creamos una nueva
      await Hive.deleteBoxFromDisk(AppConstants.userBox);
      _userBox = await Hive.openBox<UserModel>(AppConstants.userBox);
    }
  }

  @override
  Future<UserModel?> getUser() async {
    // Buscar el primer usuario (solo habrá uno)
    if (_userBox.isNotEmpty) {
      return _userBox.values.first;
    }
    return null;
  }

  @override
  Future<void> saveUser(UserModel user) async {
    // Limpiar la caja antes de guardar (solo un usuario)
    await _userBox.clear();
    await _userBox.put('current_user', user);
  }

  @override
  Future<void> updateUser(UserModel user) async {
    await _userBox.put('current_user', user);
  }

  @override
  Future<void> deleteUser() async {
    await _userBox.clear();
  }

  @override
  Future<void> updateProfileImage(String imagePath) async {
    final user = await getUser();
    if (user != null) {
      final updatedUser = user.copyWith(
        profileImagePath: imagePath,
        updatedAt: DateTime.now(),
      );
      await updateUser(updatedUser);
    }
  }
}
