class User {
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

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as int,
      name: json['name'] as String,
      email: json['email'] as String,
      role: json['role'] as String,
      organizerId: json['organizer_id'] as int?,
      profilePicture: json['profile_picture'] as String?,
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'role': role,
      'organizer_id': organizerId,
      'profile_picture': profilePicture,
      'created_at': createdAt?.toIso8601String(),
    };
  }

  bool get isUsher => role == 'usher';
  bool get isOrganizer => role == 'organizer';
  bool get isAdmin => role == 'admin' || role == 'superadmin';

  @override
  String toString() {
    return 'User(id: $id, name: $name, email: $email, role: $role)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is User && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
