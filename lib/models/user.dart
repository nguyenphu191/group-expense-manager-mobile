class User {
  final String id;
  final String email;
  final String username;
  final String? avatar;
  final String userCode;

  User({
    required this.id,
    required this.email,
    required this.username,
    this.avatar,
    required this.userCode,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['_id'] ?? json['id'],
      email: json['email'],
      username: json['username'],
      avatar: json['avatar'],
      userCode: json['userCode'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'username': username,
      'avatar': avatar,
      'userCode': userCode,
    };
  }

  User copyWith({
    String? id,
    String? email,
    String? username,
    String? avatar,
    String? userCode,
  }) {
    return User(
      id: id ?? this.id,
      email: email ?? this.email,
      username: username ?? this.username,
      avatar: avatar ?? this.avatar,
      userCode: userCode ?? this.userCode,
    );
  }
}
