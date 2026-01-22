import 'user.dart';

enum TransactionType {
  income,
  expense,
}

class Transaction {
  final String id;
  final String roomId;
  final String userId;
  final TransactionType type;
  final double amount;
  final String? description;
  final DateTime date;
  final DateTime createdAt;
  final DateTime updatedAt;
  final User? user;

  Transaction({
    required this.id,
    required this.roomId,
    required this.userId,
    required this.type,
    required this.amount,
    this.description,
    required this.date,
    required this.createdAt,
    required this.updatedAt,
    this.user,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['_id'] ?? json['id'],
      roomId: json['roomId'] is String
          ? json['roomId']
          : json['roomId']['_id'] ?? json['roomId']['id'],
      userId: json['userId'] is String
          ? json['userId']
          : json['userId']['_id'] ?? json['userId']['id'],
      type: json['type'] == 'income'
          ? TransactionType.income
          : TransactionType.expense,
      amount: (json['amount'] as num).toDouble(),
      description: json['description'],
      date: DateTime.parse(json['date']),
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
      user: json['userId'] is Map
          ? User.fromJson(json['userId'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'roomId': roomId,
      'userId': userId,
      'type': type == TransactionType.income ? 'income' : 'expense',
      'amount': amount,
      'description': description,
      'date': date.toIso8601String(),
    };
  }
}
