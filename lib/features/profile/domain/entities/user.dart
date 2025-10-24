import 'package:equatable/equatable.dart';

/// Entidad que representa el perfil de usuario
class User extends Equatable {
  final String id;
  final String name;
  final String email;
  final String? phone;
  final String? location;
  final DateTime? birthDate;
  final String? profileImagePath;
  final bool emailNotifications;
  final bool pushNotifications;
  final bool isDarkMode;
  final DateTime createdAt;
  final DateTime updatedAt;

  const User({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    this.location,
    this.birthDate,
    this.profileImagePath,
    this.emailNotifications = true,
    this.pushNotifications = true,
    this.isDarkMode = false,
    required this.createdAt,
    required this.updatedAt,
  });

  User copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? location,
    DateTime? birthDate,
    String? profileImagePath,
    bool? emailNotifications,
    bool? pushNotifications,
    bool? isDarkMode,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      location: location ?? this.location,
      birthDate: birthDate ?? this.birthDate,
      profileImagePath: profileImagePath ?? this.profileImagePath,
      emailNotifications: emailNotifications ?? this.emailNotifications,
      pushNotifications: pushNotifications ?? this.pushNotifications,
      isDarkMode: isDarkMode ?? this.isDarkMode,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        email,
        phone,
        location,
        birthDate,
        profileImagePath,
        emailNotifications,
        pushNotifications,
        isDarkMode,
        createdAt,
        updatedAt,
      ];
}
