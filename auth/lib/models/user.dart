import 'dart:convert';

class User {
  final String id;
  final String name;
  final String email;
  final String token;
  final String password;
  User({
    required this.id,
    required this.name,
    required this.email,
    required this.token,
    required this.password,
  });
  // For sending signup request
  Map<String, dynamic> toSignupMap() {
    return {'name': name, 'email': email, 'password': password};
  }

  // For local storage / app state
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'id': id,
      'email': email,
      'token': token,
      'password': password,
    };
  }

  factory User.fromMap(Map<String, dynamic> map) {
    // Case 1: API sends nested "user" object + separate token
    if (map.containsKey('user')) {
      final userData = map['user'] as Map<String, dynamic>;
      return User(
        id: userData['_id'] ?? userData['id'] ?? '',
        name: userData['name'] ?? '',
        email: userData['email'] ?? '',
        token: map['token'] ?? '', // token outside "user"
        password: userData['password'] ?? '',
      );
    }
    // Case 2: Flat user object
    return User(
      id: map['_id'] ?? map['id'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      token: map['token'] ?? '',
      password: map['password'] ?? '',
    );
  }

  String toJson() => json.encode(toMap());

  factory User.fromJson(String source) => User.fromMap(json.decode(source));
}
