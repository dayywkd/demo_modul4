import 'package:hive/hive.dart';

part 'user_model.g.dart';

@HiveType(typeId: 0) // pastikan unik: 0:User, 1:MenuItem, 2:CartItem, 3:Order
class UserModel {
  @HiveField(0)
  final String uid;

  @HiveField(1)
  final String email;

  @HiveField(2)
  final String name;

  @HiveField(3)
  final String role;

  const UserModel({
    required this.uid,
    required this.email,
    required this.name,
    required this.role,
  });

  /// Untuk kirim / simpan ke Supabase / API
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'name': name,
      'role': role,
    };
  }

  /// Untuk baca dari Supabase / JSON
  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      // Supabase sering pakai 'id' sebagai user id (auth.users / profiles)
      uid: map['uid'] ?? map['id'] ?? map['user_id'] ?? '',
      email: map['email'] ?? '',
      // Bisa 'name' atau 'full_name' tergantung skema tabelmu
      name: map['name'] ?? map['full_name'] ?? '',
      role: map['role'] ?? map['user_role'] ?? 'user',
    );
  }

  /// Opsional: biar gampang update sebagian field
  UserModel copyWith({
    String? uid,
    String? email,
    String? name,
    String? role,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      name: name ?? this.name,
      role: role ?? this.role,
    );
  }
}
