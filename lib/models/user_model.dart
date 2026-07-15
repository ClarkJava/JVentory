import 'package:cloud_firestore/cloud_firestore.dart';

enum UserRole { owner, warehouse }

enum UserStatus { active, inactive }

class UserModel {
  final String id;
  final String name;
  final String email;
  final UserRole role;
  final UserStatus status;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.status,
  });

  factory UserModel.fromMap(String id, Map<String, dynamic> map) {
    return UserModel(
      id: id,
      name: map['name'] as String? ?? '',
      email: map['email'] as String? ?? '',
      role: (map['role'] as String?) == 'warehouse'
          ? UserRole.warehouse
          : UserRole.owner,
      status: (map['status'] as String?) == 'inactive'
          ? UserStatus.inactive
          : UserStatus.active,
    );
  }

  factory UserModel.fromDoc(DocumentSnapshot doc) {
    return UserModel.fromMap(doc.id, doc.data() as Map<String, dynamic>);
  }

  Map<String, dynamic> toMap() => {
    'name': name,
    'email': email,
    'role': role.name,
    'status': status.name,
  };

  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    UserRole? role,
    UserStatus? status,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      status: status ?? this.status,
    );
  }

  String get roleLabel =>
      role == UserRole.owner ? 'Owner' : 'Warehouse';

  String get statusLabel =>
      status == UserStatus.active ? 'Active' : 'Inactive';
}
