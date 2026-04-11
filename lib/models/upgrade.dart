import '../config/game_config.dart';

enum UpgradeType {
  fuelTank,
  speed,
}

class UpgradeDefinition {
  final UpgradeType type;
  final String name;
  final String description;
  final int maxLevel;
  final List<int> costs;

  const UpgradeDefinition({
    required this.type,
    required this.name,
    required this.description,
    required this.maxLevel,
    required this.costs,
  });

  int costForLevel(int level) {
    if (level < 0 || level >= maxLevel) return -1;
    return costs[level];
  }

  static const List<UpgradeDefinition> all = [
    UpgradeDefinition(
      type: UpgradeType.fuelTank,
      name: 'Fuel Tank',
      description: 'Increases maximum fuel capacity',
      maxLevel: GameConfig.fuelUpgradeMaxLevel,
      costs: GameConfig.fuelUpgradeCosts,
    ),
    UpgradeDefinition(
      type: UpgradeType.speed,
      name: 'Turbo Engine',
      description: 'Increases base movement speed',
      maxLevel: GameConfig.speedUpgradeMaxLevel,
      costs: GameConfig.speedUpgradeCosts,
    ),
  ];
}
