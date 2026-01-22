class DailyStat {
  final String date;
  final double dayIncome;
  final double dayExpense;
  final List<TransactionStat> transactions;

  DailyStat({
    required this.date,
    required this.dayIncome,
    required this.dayExpense,
    required this.transactions,
  });

  factory DailyStat.fromJson(Map<String, dynamic> json) {
    return DailyStat(
      date: json['_id'],
      dayIncome: (json['dayIncome'] as num?)?.toDouble() ?? 0.0,
      dayExpense: (json['dayExpense'] as num?)?.toDouble() ?? 0.0,
      transactions: (json['transactions'] as List<dynamic>?)
              ?.map((t) => TransactionStat.fromJson(t))
              .toList() ??
          [],
    );
  }
}

class MonthlyStat {
  final String month;
  final double monthIncome;
  final double monthExpense;
  final List<TransactionStat> transactions;

  MonthlyStat({
    required this.month,
    required this.monthIncome,
    required this.monthExpense,
    required this.transactions,
  });

  factory MonthlyStat.fromJson(Map<String, dynamic> json) {
    return MonthlyStat(
      month: json['_id'],
      monthIncome: (json['monthIncome'] as num?)?.toDouble() ?? 0.0,
      monthExpense: (json['monthExpense'] as num?)?.toDouble() ?? 0.0,
      transactions: (json['transactions'] as List<dynamic>?)
              ?.map((t) => TransactionStat.fromJson(t))
              .toList() ??
          [],
    );
  }
}

class TransactionStat {
  final String userId;
  final String type;
  final double total;
  final int count;

  TransactionStat({
    required this.userId,
    required this.type,
    required this.total,
    required this.count,
  });

  factory TransactionStat.fromJson(Map<String, dynamic> json) {
    return TransactionStat(
      userId: json['userId'],
      type: json['type'],
      total: (json['total'] as num).toDouble(),
      count: json['count'],
    );
  }
}

class UserStat {
  final String userId;
  final String username;
  final String? avatar;
  final String color;
  final double income;
  final double expense;
  final int transactionCount;

  UserStat({
    required this.userId,
    required this.username,
    this.avatar,
    required this.color,
    required this.income,
    required this.expense,
    required this.transactionCount,
  });

  factory UserStat.fromJson(Map<String, dynamic> json) {
    return UserStat(
      userId: json['userId'],
      username: json['username'],
      avatar: json['avatar'],
      color: json['color'],
      income: (json['income'] as num).toDouble(),
      expense: (json['expense'] as num).toDouble(),
      transactionCount: json['transactionCount'],
    );
  }
}

class MonthStatistics {
  final String month;
  final List<DailyStat> dailyStats;
  final List<UserStat> userStats;
  final double totalIncome;
  final double totalExpense;

  MonthStatistics({
    required this.month,
    required this.dailyStats,
    required this.userStats,
    required this.totalIncome,
    required this.totalExpense,
  });

  factory MonthStatistics.fromJson(Map<String, dynamic> json) {
    return MonthStatistics(
      month: json['month'],
      dailyStats: (json['dailyStats'] as List<dynamic>?)
              ?.map((d) => DailyStat.fromJson(d))
              .toList() ??
          [],
      userStats: (json['userStats'] as List<dynamic>?)
              ?.map((u) => UserStat.fromJson(u))
              .toList() ??
          [],
      totalIncome: (json['totals']?['totalIncome'] as num?)?.toDouble() ?? 0.0,
      totalExpense:
          (json['totals']?['totalExpense'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class YearStatistics {
  final String year;
  final List<MonthlyStat> monthlyStats;
  final List<UserStat> userStats;
  final double totalIncome;
  final double totalExpense;

  YearStatistics({
    required this.year,
    required this.monthlyStats,
    required this.userStats,
    required this.totalIncome,
    required this.totalExpense,
  });

  factory YearStatistics.fromJson(Map<String, dynamic> json) {
    return YearStatistics(
      year: json['year'],
      monthlyStats: (json['monthlyStats'] as List<dynamic>?)
              ?.map((m) => MonthlyStat.fromJson(m))
              .toList() ??
          [],
      userStats: (json['userStats'] as List<dynamic>?)
              ?.map((u) => UserStat.fromJson(u))
              .toList() ??
          [],
      totalIncome: (json['totals']?['totalIncome'] as num?)?.toDouble() ?? 0.0,
      totalExpense:
          (json['totals']?['totalExpense'] as num?)?.toDouble() ?? 0.0,
    );
  }
}
