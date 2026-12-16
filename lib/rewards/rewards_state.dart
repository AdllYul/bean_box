import 'package:equatable/equatable.dart';

/// Loyalty levels: the more you spend, the bigger the cashback.
/// (Enhanced enum: every value carries its own data.)
enum RewardLevel {
  bronze('Bronze', 0, 0.03),
  silver('Silver', 30, 0.05),
  gold('Gold', 100, 0.07);

  final String title;
  final double minSpent; // total spent ($) needed to reach this level
  final double cashbackRate; // 0.05 = 5 %

  const RewardLevel(this.title, this.minSpent, this.cashbackRate);

  int get percent => (cashbackRate * 100).round();
}

/// One achievement badge, unlocked by a simple condition.
class Achievement {
  final String title;
  final String description;
  final bool unlocked;

  const Achievement(this.title, this.description, {required this.unlocked});
}

/// Immutable rewards state: everything is stored, levels are calculated.
class RewardsState extends Equatable {
  final double balance; // cashback that can be spent ($)
  final double totalSpent; // money paid for all orders ($)
  final int orders; // number of orders
  final int items; // number of items bought

  const RewardsState({
    this.balance = 0,
    this.totalSpent = 0,
    this.orders = 0,
    this.items = 0,
  });

  /// Current level = the highest one whose threshold is reached.
  RewardLevel get level =>
      RewardLevel.values.lastWhere((l) => totalSpent >= l.minSpent);

  /// Next level, or null on the top level.
  RewardLevel? get nextLevel {
    final index = level.index + 1;
    return index < RewardLevel.values.length
        ? RewardLevel.values[index]
        : null;
  }

  /// 0.0 … 1.0 progress from the current level to the next one.
  double get progress {
    final next = nextLevel;
    if (next == null) return 1;
    final value =
        (totalSpent - level.minSpent) / (next.minSpent - level.minSpent);
    return value.clamp(0.0, 1.0);
  }

  /// How much more to spend to reach the next level.
  double get amountToNextLevel {
    final next = nextLevel;
    return next == null ? 0 : roundCents(next.minSpent - totalSpent);
  }

  List<Achievement> get achievements => [
        Achievement('First sip', 'Place your first order',
            unlocked: orders >= 1),
        Achievement('Regular', 'Place 5 orders', unlocked: orders >= 5),
        Achievement('Coffee lover', 'Buy 10 items', unlocked: items >= 10),
        Achievement('Silver member', 'Spend \$30',
            unlocked: level.index >= RewardLevel.silver.index),
        Achievement('Gold member', 'Spend \$100',
            unlocked: level == RewardLevel.gold),
      ];

  RewardsState copyWith({
    double? balance,
    double? totalSpent,
    int? orders,
    int? items,
  }) {
    return RewardsState(
      balance: balance ?? this.balance,
      totalSpent: totalSpent ?? this.totalSpent,
      orders: orders ?? this.orders,
      items: items ?? this.items,
    );
  }

  Map<String, dynamic> toJson() => {
        'balance': balance,
        'totalSpent': totalSpent,
        'orders': orders,
        'items': items,
      };

  factory RewardsState.fromJson(Map<String, dynamic> json) {
    return RewardsState(
      balance: (json['balance'] as num? ?? 0).toDouble(),
      totalSpent: (json['totalSpent'] as num? ?? 0).toDouble(),
      orders: (json['orders'] as num? ?? 0).toInt(),
      items: (json['items'] as num? ?? 0).toInt(),
    );
  }

  @override
  List<Object?> get props => [balance, totalSpent, orders, items];
}

/// Money math with doubles can give 0.30000000000000004 -> keep cents only.
double roundCents(double value) => (value * 100).round() / 100;
