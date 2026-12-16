import 'package:flutter/material.dart';

import '../rewards_state.dart';

/// Colour of each level's badge.
Color levelColor(RewardLevel level) => switch (level) {
      RewardLevel.bronze => const Color(0xFFD99A5B),
      RewardLevel.silver => const Color(0xFFD9D9D9),
      RewardLevel.gold => const Color(0xFFFFC94A),
    };

/// Bank-card style summary: cashback balance, level and progress.
class RewardsCard extends StatelessWidget {
  final RewardsState state;
  final VoidCallback? onTap;

  const RewardsCard({super.key, required this.state, this.onTap});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final next = state.nextLevel;

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(24),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: const ValueKey('rewards-card'),
        onTap: onTap,
        child: Ink(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF2B1B16), Color(0xFF6B3F27), Color(0xFFB9784A)],
            ),
          ),
          child: Stack(
            children: [
              // decorative circles in the corner
              const Positioned(right: -40, top: -50, child: _Circle(size: 170)),
              const Positioned(right: 30, bottom: -60, child: _Circle(size: 120)),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'BeanBox Rewards',
                            style: textTheme.titleSmall?.copyWith(
                              color: Colors.white70,
                              letterSpacing: 0.4,
                            ),
                          ),
                        ),
                        _LevelChip(level: state.level),
                      ],
                    ),
                    const SizedBox(height: 18),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        '\$${state.balance.toStringAsFixed(2)}',
                        key: const ValueKey('rewards-balance'),
                        style: textTheme.displaySmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Text(
                      'Cashback balance · ${state.level.percent}% on every order',
                      style: textTheme.bodySmall?.copyWith(color: Colors.white70),
                    ),
                    const SizedBox(height: 18),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: state.progress,
                        minHeight: 8,
                        backgroundColor: Colors.white24,
                        valueColor: AlwaysStoppedAnimation(
                            levelColor(next ?? state.level)),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      next == null
                          ? 'Top level reached — enjoy ${state.level.percent}% cashback!'
                          : 'Spend \$${state.amountToNextLevel.toStringAsFixed(2)} '
                              'more to reach ${next.title} (${next.percent}%)',
                      style: textTheme.bodySmall?.copyWith(color: Colors.white),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LevelChip extends StatelessWidget {
  final RewardLevel level;

  const _LevelChip({required this.level});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.black26,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: levelColor(level)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.workspace_premium, size: 16, color: levelColor(level)),
          const SizedBox(width: 4),
          Text(
            level.title,
            style: TextStyle(
              color: levelColor(level),
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _Circle extends StatelessWidget {
  final double size;

  const _Circle({required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: Color(0x14FFFFFF), // white, 8 % opacity
      ),
    );
  }
}
