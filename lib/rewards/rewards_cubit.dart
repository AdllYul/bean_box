import 'dart:math' as math;

import 'package:flutter_bloc/flutter_bloc.dart';

import 'rewards_state.dart';
import 'rewards_storage.dart';

/// What happened at checkout (shown in the success dialog).
class CheckoutResult {
  final double paid; // money actually paid
  final double discount; // cashback balance used
  final double earned; // new cashback earned
  final RewardLevel? newLevel; // set if the user reached a new level

  const CheckoutResult({
    required this.paid,
    required this.discount,
    required this.earned,
    this.newLevel,
  });
}

/// Loyalty program: cashback balance, levels and stats.
class RewardsCubit extends Cubit<RewardsState> {
  final RewardsStorage? storage;

  RewardsCubit({this.storage})
      : super(storage?.load() ?? const RewardsState());

  /// Cashback the user would get for paying [amount] at the current level.
  double cashbackFor(double amount) =>
      roundCents(amount * state.level.cashbackRate);

  /// Places an order (simulated payment) and updates the rewards.
  CheckoutResult checkout({
    required double total,
    required int itemCount,
    bool useBalance = false,
  }) {
    final before = state;

    // 1. pay part of the order with the cashback balance (if chosen)
    final discount =
        useBalance ? roundCents(math.min(before.balance, total)) : 0.0;
    final paid = roundCents(total - discount);

    // 2. cashback is earned on the money actually paid, at the current level
    final earned = cashbackFor(paid);

    // 3. new immutable state
    final after = before.copyWith(
      balance: roundCents(before.balance - discount + earned),
      totalSpent: roundCents(before.totalSpent + paid),
      orders: before.orders + 1,
      items: before.items + itemCount,
    );

    emit(after);
    storage?.save(after);

    return CheckoutResult(
      paid: paid,
      discount: discount,
      earned: earned,
      newLevel: after.level != before.level ? after.level : null,
    );
  }
}
