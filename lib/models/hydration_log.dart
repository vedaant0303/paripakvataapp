class HydrationLog {
  final String id;
  final String userId;
  final int amountMl;
  final DateTime logDate;
  final String logTime;
  final DateTime createdAt;

  HydrationLog({
    required this.id,
    required this.userId,
    required this.amountMl,
    required this.logDate,
    required this.logTime,
    required this.createdAt,
  });

  // Convert ml to other units
  double get amountOz => amountMl / 29.5735; // fluid ounces
  double get amountCups => amountMl / 240.0; // cups

  factory HydrationLog.fromJson(Map<String, dynamic> json) {
    return HydrationLog(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      amountMl: json['amount_ml'] as int,
      logDate: DateTime.parse(json['log_date'] as String),
      logTime: json['log_time'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'amount_ml': amountMl,
      'log_date': logDate.toIso8601String().split('T')[0],
      'log_time': logTime,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
