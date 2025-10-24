import 'package:hive/hive.dart';
import '../../domain/entities/user.dart';

part 'user_model.g.dart';

@HiveType(typeId: 6)
class UserModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String email;

  @HiveField(3)
  String? phone;

  @HiveField(4)
  String? location;

  @HiveField(5)
  DateTime? birthDate;

  @HiveField(6)
  String? profileImagePath;

  @HiveField(7)
  bool emailNotifications;

  @HiveField(8)
  bool pushNotifications;

  @HiveField(9)
  bool isDarkMode;

  @HiveField(10)
  DateTime createdAt;

  @HiveField(11)
  DateTime updatedAt;

  UserModel({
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

  factory UserModel.fromEntity(User user) {
    return UserModel(
      id: user.id,
      name: user.name,
      email: user.email,
      phone: user.phone,
      location: user.location,
      birthDate: user.birthDate,
      profileImagePath: user.profileImagePath,
      emailNotifications: user.emailNotifications,
      pushNotifications: user.pushNotifications,
      isDarkMode: user.isDarkMode,
      createdAt: user.createdAt,
      updatedAt: user.updatedAt,
    );
  }

  User toEntity() {
    return User(
      id: id,
      name: name,
      email: email,
      phone: phone,
      location: location,
      birthDate: birthDate,
      profileImagePath: profileImagePath,
      emailNotifications: emailNotifications,
      pushNotifications: pushNotifications,
      isDarkMode: isDarkMode,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  UserModel copyWith({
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
    return UserModel(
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
}
