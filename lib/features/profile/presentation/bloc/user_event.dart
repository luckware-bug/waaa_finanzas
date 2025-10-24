import 'package:equatable/equatable.dart';
import '../../domain/entities/user.dart';

abstract class UserEvent extends Equatable {
  const UserEvent();

  @override
  List<Object?> get props => [];
}

class LoadUser extends UserEvent {
  const LoadUser();
}

class UpdateUserProfile extends UserEvent {
  final User user;

  const UpdateUserProfile(this.user);

  @override
  List<Object?> get props => [user];
}

class UpdateUserImage extends UserEvent {
  final String imagePath;

  const UpdateUserImage(this.imagePath);

  @override
  List<Object?> get props => [imagePath];
}
