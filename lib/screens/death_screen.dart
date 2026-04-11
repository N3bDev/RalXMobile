import 'package:flutter/material.dart';

import '../config/theme.dart';
import '../models/run_stats.dart';

/// Overlay shown when the player dies, displaying run results.
class DeathScreen extends StatelessWidget {
  final RunStats runStats;
  final VoidCallback onRetry;
  final VoidCallback onQuit;

  const DeathScreen({
    super.key,
    required this.runStats,
    required this.onRetry,
    required this.onQuit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: RalxTheme.background.withValues(alpha: 0.85),
      child: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Title
              const Text(
                'WRECKED',
                style: TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.w900,
                  color: RalxTheme.enemy,
                  letterSpacing: 6,
                  shadows: [
                    Shadow(color: RalxTheme.enemy, blurRadius: 20),
                  ],
                ),
              ),
              const SizedBox(height: 40),

              // Stats card
              Container(
                padding: const EdgeInsets.all(24),
                margin: const EdgeInsets.symmetric(horizontal: 40),
                decoration: BoxDecoration(
                  color: RalxTheme.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: RalxTheme.wall.withValues(alpha: 0.5),
                  ),
                ),
                child: Column(
                  children: [
                    _statRow(
                      Icons.flag,
                      'Flags',
                      '${runStats.flagsCollected} / ${runStats.totalFlags}',
                      RalxTheme.flag,
                    ),
                    const SizedBox(height: 16),
                    _statRow(
                      Icons.timer,
                      'Time',
                      '${runStats.survivalTime.toStringAsFixed(1)}s',
                      RalxTheme.textSecondary,
                    ),
                    const Divider(
                      color: RalxTheme.wall,
                      height: 32,
                    ),
                    _statRow(
                      Icons.monetization_on,
                      'Earned',
                      '+${runStats.currencyEarned}',
                      RalxTheme.currency,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),

              // Retry button
              SizedBox(
                width: 200,
                child: ElevatedButton(
                  onPressed: onRetry,
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.replay, size: 24),
                      SizedBox(width: 8),
                      Text('RETRY'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Quit to menu
              SizedBox(
                width: 200,
                child: TextButton(
                  onPressed: onQuit,
                  style: TextButton.styleFrom(
                    foregroundColor: RalxTheme.textSecondary,
                  ),
                  child: const Text('MAIN MENU'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statRow(IconData icon, String label, String value, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                color: RalxTheme.textSecondary,
                fontSize: 16,
              ),
            ),
          ],
        ),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
