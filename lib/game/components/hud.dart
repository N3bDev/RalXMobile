import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../config/game_config.dart';
import '../../config/theme.dart';

/// Flutter widget overlay for the in-game HUD.
/// Uses ValueListenableBuilder to only rebuild when values change.
class GameHud extends StatelessWidget {
  final ValueListenable<double> fuelPercentNotifier;
  final ValueListenable<int> flagNotifier;
  final ValueListenable<int> armorNotifier;
  final int totalFlags;

  /// Minimap data (optional — null before game loads).
  final Widget? minimapWidget;

  const GameHud({
    super.key,
    required this.fuelPercentNotifier,
    required this.flagNotifier,
    required this.armorNotifier,
    required this.totalFlags,
    this.minimapWidget,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Stack(
        children: [
          // Top-left: fuel bar + flag counter + armor
          Positioned(
            left: GameConfig.hudPadding,
            top: GameConfig.hudPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ValueListenableBuilder<double>(
                  valueListenable: fuelPercentNotifier,
                  builder: (_, percent, __) => _buildFuelBar(percent),
                ),
                const SizedBox(height: 8),
                ValueListenableBuilder<int>(
                  valueListenable: flagNotifier,
                  builder: (_, flags, __) => _buildFlagCounter(flags),
                ),
                const SizedBox(height: 8),
                ValueListenableBuilder<int>(
                  valueListenable: armorNotifier,
                  builder: (_, armor, __) =>
                      armor > 0 ? _buildArmorIndicator(armor) : const SizedBox(),
                ),
              ],
            ),
          ),

          // Top-right: minimap
          if (minimapWidget != null)
            Positioned(
              right: GameConfig.minimapMargin,
              top: GameConfig.minimapMargin,
              child: minimapWidget!,
            ),
        ],
      ),
    );
  }

  Widget _buildFuelBar(double percent) {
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
          child: Container(
            width: GameConfig.fuelBarWidth * percent.clamp(0, 1),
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

  Widget _buildFlagCounter(int flagsCollected) {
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
            '$flagsCollected / $totalFlags',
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

  Widget _buildArmorIndicator(int armorHits) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: RalxTheme.hudBackground,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(armorHits, (_) {
          return const Padding(
            padding: EdgeInsets.only(right: 4),
            child: Icon(Icons.shield, color: RalxTheme.textPrimary, size: 18),
          );
        }),
      ),
    );
  }
}
