import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/user.dart';

part 'user_model.g.dart';

@JsonSerializable()
class UserModel extends User {
  const UserModel({
    required super.id,
    required super.name,
    required super.email,
    required super.role,
    super.organizerId,
    super.profilePicture,
    super.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) => _$UserModelFromJson(json);

  Map<String, dynamic> toJson() => _$UserModelToJson(this);

  factory UserModel.fromEntity(User user) {
    return UserModel(
      id: user.id,
      name: user.name,
      email: user.email,
      role: user.role,
      organizerId: user.organizerId,
      profilePicture: user.profilePicture,
      createdAt: user.createdAt,
    );
  }

  User toEntity() {
    return User(
      id: id,
      name: name,
      email: email,
      role: role,
      organizerId: organizerId,
      profilePicture: profilePicture,
      createdAt: createdAt,
    );
  }
}
