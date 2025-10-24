import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../domain/usecases/get_user.dart';
import '../../domain/usecases/update_user.dart';
import '../../domain/usecases/update_profile_image.dart';
import 'user_event.dart';
import 'user_state.dart';

@singleton
class UserBloc extends Bloc<UserEvent, UserState> {
  final GetUser _getUser;
  final UpdateUser _updateUser;
  final UpdateProfileImage _updateProfileImage;

  UserBloc(
    this._getUser,
    this._updateUser,
    this._updateProfileImage,
  ) : super(const UserInitial()) {
    on<LoadUser>(_onLoadUser);
    on<UpdateUserProfile>(_onUpdateUserProfile);
    on<UpdateUserImage>(_onUpdateUserImage);
  }

  Future<void> _onLoadUser(LoadUser event, Emitter<UserState> emit) async {
    emit(const UserLoading());
    
    final result = await _getUser();
    result.fold(
      (failure) => emit(UserError('Error al cargar el perfil de usuario')),
      (user) => emit(UserLoaded(user)),
    );
  }

  Future<void> _onUpdateUserProfile(UpdateUserProfile event, Emitter<UserState> emit) async {
    emit(const UserLoading());
    
    final result = await _updateUser(event.user);
    result.fold(
      (failure) => emit(UserError('Error al actualizar el perfil')),
      (_) {
        emit(const UserSuccess('Perfil actualizado exitosamente'));
        // Recargar los datos del usuario después de la actualización
        add(const LoadUser());
      },
    );
  }

  Future<void> _onUpdateUserImage(UpdateUserImage event, Emitter<UserState> emit) async {
    emit(const UserLoading());
    
    final result = await _updateProfileImage(event.imagePath);
    result.fold(
      (failure) => emit(UserError('Error al actualizar la imagen')),
      (_) {
        emit(const UserSuccess('Imagen actualizada exitosamente'));
        // Recargar los datos del usuario después de la actualización
        add(const LoadUser());
      },
    );
  }
}
