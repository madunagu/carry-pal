enum UserType {
  customer,
  driver,
  admin,
}

class User {
  final String id;
  final String name;
  final String email;
  final String? phone;
  final UserType type;
  final String? avatarUrl;

  User({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    required this.type,
    this.avatarUrl,
  });
}

