class Budget {
  final String id;
  final String userId;
  final double monthlyLimit;
  final double currentSpent;
  final DateTime periodStart;
  final DateTime periodEnd;
  final String currency;

  Budget({
    required this.id,
    required this.userId,
    required this.monthlyLimit,
    this.currentSpent = 0,
    required this.periodStart,
    required this.periodEnd,
    this.currency = 'USD',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'monthly_limit': monthlyLimit,
      'current_spent': currentSpent,
      'period_start': periodStart.toIso8601String(),
      'period_end': periodEnd.toIso8601String(),
      'currency': currency,
    };
  }

  factory Budget.fromMap(Map<String, dynamic> map) {
    return Budget(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      monthlyLimit: (map['monthly_limit'] as num).toDouble(),
      currentSpent: (map['current_spent'] as num?)?.toDouble() ?? 0,
      periodStart: DateTime.parse(map['period_start'] as String),
      periodEnd: DateTime.parse(map['period_end'] as String),
      currency: map['currency'] as String? ?? 'USD',
    );
  }

  Budget copyWith({
    String? id,
    String? userId,
    double? monthlyLimit,
    double? currentSpent,
    DateTime? periodStart,
    DateTime? periodEnd,
    String? currency,
  }) {
    return Budget(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      monthlyLimit: monthlyLimit ?? this.monthlyLimit,
      currentSpent: currentSpent ?? this.currentSpent,
      periodStart: periodStart ?? this.periodStart,
      periodEnd: periodEnd ?? this.periodEnd,
      currency: currency ?? this.currency,
    );
  }

  double get remainingBudget => monthlyLimit - currentSpent;
  double get percentUsed => monthlyLimit > 0 ? (currentSpent / monthlyLimit) * 100 : 0;
  bool get isOverBudget => currentSpent > monthlyLimit;
}
