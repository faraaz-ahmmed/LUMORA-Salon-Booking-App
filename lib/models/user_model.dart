class UserModel {
  final String uid, name, email, role;
  const UserModel({required this.uid, required this.name, required this.email, required this.role});

  factory UserModel.fromMap(String uid, Map<String, dynamic> data) => UserModel(
    uid: uid,
    name: (data['name'] ?? 'User').toString(),
    email: (data['email'] ?? '').toString(),
    role: (data['role'] ?? 'customer').toString(),
  );

  Map<String, dynamic> toMap() => {
    'uid': uid, 'name': name, 'email': email, 'role': role,
  };
}
