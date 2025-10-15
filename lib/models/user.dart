class User {
  final String username;
  final String token;
  final DateTime? lastLogin;

  User({
    required this.username,
    required this.token,
    this.lastLogin,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      username: json['username'] ?? '',
      token: json['token'] ?? '',
      lastLogin: json['lastLogin'] != null 
          ? DateTime.parse(json['lastLogin']) 
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'username': username,
      'token': token,
      'lastLogin': lastLogin?.toIso8601String(),
    };
  }
}
