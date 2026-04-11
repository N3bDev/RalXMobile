import 'package:flutter/material.dart';

import '../../config/game_config.dart';
import '../../config/theme.dart';
import '../systems/fuel_system.dart';
import '../systems/score_system.dart';

/// Flutter widget overlay for the in-game HUD.
/// Rendered on top of the Flame game canvas.
class GameHud extends StatelessWidget {
  final FuelSystem fuelSystem;
  final ScoreSystem scoreSystem;

  const GameHud({
    super.key,
    required this.fuelSystem,
    required this.scoreSystem,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(GameConfig.hudPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Fuel bar
            _buildFuelBar(),
            const SizedBox(height: 8),
            // Flag counter
            _buildFlagCounter(),
          ],
        ),
      ),
    );
  }

  Widget _buildFuelBar() {
    final percent = fuelSystem.fuelPercent;
    final color = percent > 0.5
        ? RalxTheme.fuelFull
        : percent > 0.25
            ? RalxTheme.fuelMid
            : RalxTheme.fuelLow;

    return Container(
      width: GameConfig.fuelBarWidth,
      height: GameConfig.fuelBarHeight,
      decoration: BoxDecoration(
        color: RalxTheme.hudBackground,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.5), width: 1),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Align(
          alignment: Alignment.centerLeft,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: GameConfig.fuelBarWidth * percent,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(10),
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.4),
                  blurRadius: 8,
                  spreadRadius: 1,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFlagCounter() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: RalxTheme.hudBackground,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.flag, color: RalxTheme.flag, size: 20),
          const SizedBox(width: 6),
          Text(
            '${scoreSystem.flagsCollected} / ${scoreSystem.totalFlags}',
            style: const TextStyle(
              color: RalxTheme.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
