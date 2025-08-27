import 'package:equatable/equatable.dart';

class User extends Equatable {
  final int id;
  final String name;
  final String email;
  final String role;
  final int? organizerId;
  final String? profilePicture;
  final DateTime? createdAt;

  const User({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.organizerId,
    this.profilePicture,
    this.createdAt,
  });

  bool get isUsher => role == 'usher';
  bool get isOrganizer => role == 'organizer';
  bool get isAdmin => role == 'admin' || role == 'superadmin';
  bool get canCheckIn => isUsher || isOrganizer || isAdmin;

  @override
  List<Object?> get props => [
        id,
        name,
        email,
        role,
        organizerId,
        profilePicture,
        createdAt,
      ];

  @override
  String toString() {
    return 'User(id: $id, name: $name, email: $email, role: $role)';
  }
}
