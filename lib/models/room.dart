import 'user.dart';

class RoomMember {
  final String userId;
  final String color;
  final DateTime joinedAt;
  final User? user;

  RoomMember({
    required this.userId,
    required this.color,
    required this.joinedAt,
    this.user,
  });

  factory RoomMember.fromJson(Map<String, dynamic> json) {
    return RoomMember(
      userId: json['userId'] is String
          ? json['userId']
          : json['userId']['_id'] ?? json['userId']['id'],
      color: json['color'],
      joinedAt: DateTime.parse(json['joinedAt']),
      user: json['userId'] is Map
          ? User.fromJson(json['userId'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'color': color,
      'joinedAt': joinedAt.toIso8601String(),
    };
  }
}

class Room {
  final String id;
  final String name;
  final String createdBy;
  final List<RoomMember> members;
  final DateTime createdAt;
  final DateTime updatedAt;

  Room({
    required this.id,
    required this.name,
    required this.createdBy,
    required this.members,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Room.fromJson(Map<String, dynamic> json) {
    return Room(
      id: json['_id'] ?? json['id'],
      name: json['name'],
      createdBy: json['createdBy'] is String
          ? json['createdBy']
          : json['createdBy']['_id'] ?? json['createdBy']['id'],
      members: (json['members'] as List<dynamic>?)
              ?.map((member) => RoomMember.fromJson(member))
              .toList() ??
          [],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'createdBy': createdBy,
      'members': members.map((m) => m.toJson()).toList(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}
