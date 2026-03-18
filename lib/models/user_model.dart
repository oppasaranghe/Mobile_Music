class UserModel {

  final String id;
  final String username;
  final String password;
  final String role;

  UserModel({
    required this.id,
    required this.username,
    required this.password,
    required this.role,
  });

  factory UserModel.fromMap(String id, Map<String, dynamic> map) {
    return UserModel(
      id: id,
      username: map['username'] ?? "",
      password: map['password'] ?? "",
      role: map['role'] ?? "user",
    );
  }

  Map<String, dynamic> toMap() {
    return {
      "username": username,
      "password": password,
      "role": role,
    };
  }
}