import '../../config/game_config.dart';

/// Computes difficulty-scaled game parameters from the player's total runs.
class Difficulty {
  final int tier;
  final int mazeRows;
  final int mazeCols;
  final int enemyCount;
  final double enemySpeed;
  final int fuelPickupCount;

  Difficulty._({
    required this.tier,
    required this.mazeRows,
    required this.mazeCols,
    required this.enemyCount,
    required this.enemySpeed,
    required this.fuelPickupCount,
  });

  factory Difficulty.fromRuns(int totalRuns) {
    final tier = (totalRuns ~/ GameConfig.runsPerDifficultyTier)
        .clamp(0, GameConfig.maxDifficultyTier);

    final rows = GameConfig.mazeRows +
        (tier ~/ 3) * GameConfig.extraMazeSizePerThreeTiers;
    final cols = GameConfig.mazeColumns +
        (tier ~/ 3) * GameConfig.extraMazeSizePerThreeTiers;

    final enemies = GameConfig.enemyCount +
        (tier ~/ 2) * GameConfig.extraEnemiesPerTwoTiers;

    final speed = GameConfig.enemySpeed *
        (1.0 + tier * GameConfig.enemySpeedBoostPerTier);

    final fuel = (GameConfig.fuelPickupCount -
            (tier ~/ 2) * GameConfig.fewerFuelPerTwoTiers)
        .clamp(3, GameConfig.fuelPickupCount);

    return Difficulty._(
      tier: tier,
      mazeRows: rows,
      mazeCols: cols,
      enemyCount: enemies,
      enemySpeed: speed,
      fuelPickupCount: fuel,
    );
  }
}
