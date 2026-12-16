import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../rewards_cubit.dart';
import '../rewards_state.dart';
import '../widgets/rewards_card.dart';

/// Loyalty program details: card, levels, stats and achievements.
class RewardsScreen extends StatelessWidget {
  const RewardsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // watch in build: the screen updates after every checkout
    final rewards = context.watch<RewardsCubit>().state;

    return Scaffold(
      appBar: AppBar(title: const Text('BeanBox Rewards')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          RewardsCard(state: rewards),
          const SizedBox(height: 20),

          // ---- stats ----
          Row(
            children: [
              _StatTile(label: 'Orders', value: '${rewards.orders}'),
              const SizedBox(width: 12),
              _StatTile(label: 'Items', value: '${rewards.items}'),
              const SizedBox(width: 12),
              _StatTile(
                label: 'Spent',
                value: '\$${rewards.totalSpent.toStringAsFixed(0)}',
              ),
            ],
          ),
          const SizedBox(height: 24),

          // ---- levels ----
          Text('Levels', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (final level in RewardLevel.values)
                  ListTile(
                    leading: Icon(Icons.workspace_premium,
                        color: levelColor(level)),
                    title: Text(level.title),
                    subtitle: Text(level.minSpent == 0
                        ? 'From your first order'
                        : 'From \$${level.minSpent.toStringAsFixed(0)} spent'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${level.percent}%',
                          style: theme.textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        if (level == rewards.level) ...[
                          const SizedBox(width: 8),
                          Icon(Icons.check_circle,
                              color: theme.colorScheme.primary),
                        ],
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // ---- achievements ----
          Text('Achievements', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (final a in rewards.achievements)
                  ListTile(
                    leading: CircleAvatar(
                      backgroundColor: a.unlocked
                          ? theme.colorScheme.primary
                          : theme.colorScheme.surfaceContainerHighest,
                      child: Icon(
                        a.unlocked ? Icons.emoji_events : Icons.lock_outline,
                        color: a.unlocked
                            ? theme.colorScheme.onPrimary
                            : theme.colorScheme.outline,
                      ),
                    ),
                    title: Text(a.title),
                    subtitle: Text(a.description),
                    trailing: a.unlocked
                        ? Icon(Icons.check, color: theme.colorScheme.primary)
                        : null,
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Cashback is earned on the amount you actually pay and can be '
            'spent at checkout.',
            style: theme.textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final String label;
  final String value;

  const _StatTile({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Column(
            children: [
              Text(
                value,
                style: theme.textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 2),
              Text(label, style: theme.textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}
