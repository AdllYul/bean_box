import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../rewards_cubit.dart';
import '../rewards_state.dart';

/// Bottom sheet before paying. Returns `true` / `false` (use cashback
/// balance or not) when the user taps Pay, or null if dismissed.
class CheckoutSheet extends StatefulWidget {
  final double total;
  final int itemCount;

  const CheckoutSheet({super.key, required this.total, required this.itemCount});

  @override
  State<CheckoutSheet> createState() => _CheckoutSheetState();
}

class _CheckoutSheetState extends State<CheckoutSheet> {
  bool _useBalance = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // read: the sheet only needs the values once, it redraws via setState
    final rewardsCubit = context.read<RewardsCubit>();
    final balance = rewardsCubit.state.balance;

    final discount = _useBalance
        ? (balance < widget.total ? balance : widget.total)
        : 0.0;
    final toPay = roundCents(widget.total - discount);
    final earned = rewardsCubit.cashbackFor(toPay);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Checkout', style: theme.textTheme.titleLarge),
            const SizedBox(height: 16),
            _Row('Items', '${widget.itemCount}'),
            _Row('Order total', '\$${widget.total.toStringAsFixed(2)}'),
            if (balance > 0) ...[
              const SizedBox(height: 4),
              SwitchListTile(
                key: const ValueKey('checkout-use-balance'),
                contentPadding: EdgeInsets.zero,
                title: const Text('Pay with cashback'),
                subtitle: Text('Balance \$${balance.toStringAsFixed(2)}'),
                value: _useBalance,
                onChanged: (value) => setState(() => _useBalance = value),
              ),
              if (_useBalance)
                _Row('Cashback used', '−\$${discount.toStringAsFixed(2)}'),
            ],
            const Divider(height: 24),
            _Row('To pay', '\$${toPay.toStringAsFixed(2)}', bold: true),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(Icons.savings_outlined,
                      color: theme.colorScheme.onPrimaryContainer),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'You will earn +\$${earned.toStringAsFixed(2)} cashback '
                      '(${rewardsCubit.state.level.percent}%)',
                      style: TextStyle(
                        color: theme.colorScheme.onPrimaryContainer,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              key: const ValueKey('checkout-pay'),
              onPressed: () => Navigator.pop(context, _useBalance),
              icon: const Icon(Icons.lock_outline),
              label: Text('Pay \$${toPay.toStringAsFixed(2)}'),
            ),
            const SizedBox(height: 4),
            Text(
              'Demo payment — no real money is charged.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;

  const _Row(this.label, this.value, {this.bold = false});

  @override
  Widget build(BuildContext context) {
    final style = bold
        ? Theme.of(context)
            .textTheme
            .titleMedium
            ?.copyWith(fontWeight: FontWeight.bold)
        : Theme.of(context).textTheme.bodyLarge;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style)),
          Text(value, style: style),
        ],
      ),
    );
  }
}

/// Shown after a successful checkout.
class OrderSuccessDialog extends StatelessWidget {
  final CheckoutResult result;

  const OrderSuccessDialog({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final newLevel = result.newLevel;

    return AlertDialog(
      icon: Icon(Icons.check_circle, color: theme.colorScheme.primary, size: 48),
      title: const Text('Order placed!'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Paid \$${result.paid.toStringAsFixed(2)}'
              '${result.discount > 0 ? ' · cashback used \$${result.discount.toStringAsFixed(2)}' : ''}'),
          const SizedBox(height: 12),
          Text(
            '+\$${result.earned.toStringAsFixed(2)} cashback',
            key: const ValueKey('order-earned'),
            style: theme.textTheme.headlineSmall?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (newLevel != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '🎉 You reached ${newLevel.title}! '
                'Now ${newLevel.percent}% cashback on every order.',
                textAlign: TextAlign.center,
                style: TextStyle(color: theme.colorScheme.onPrimaryContainer),
              ),
            ),
          ],
        ],
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Great'),
        ),
      ],
    );
  }
}
