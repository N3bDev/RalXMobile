import '../config/game_config.dart';
import 'upgrade.dart';

/// Persistent player data that survives between runs.
class PlayerData {
  int currency;
  Map<UpgradeType, int> upgradeLevels;
  int totalRuns;
  int totalFlagsCollected;
  int bestFlagsInRun;

  PlayerData({
    this.currency = 0,
    Map<UpgradeType, int>? upgradeLevels,
    this.totalRuns = 0,
    this.totalFlagsCollected = 0,
    this.bestFlagsInRun = 0,
  }) : upgradeLevels = upgradeLevels ??
            {for (final type in UpgradeType.values) type: 0};

  int getUpgradeLevel(UpgradeType type) => upgradeLevels[type] ?? 0;

  // -- Computed stats from upgrades --

  double get maxFuel =>
      GameConfig.baseFuelMax +
      getUpgradeLevel(UpgradeType.fuelTank) * GameConfig.fuelUpgradeIncrement;

  double get playerSpeed =>
      GameConfig.playerSpeed +
      getUpgradeLevel(UpgradeType.speed) * GameConfig.speedUpgradeIncrement;

  int get armorHits =>
      getUpgradeLevel(UpgradeType.armor) * GameConfig.armorHitsPerLevel;

  double get fuelDrainMultiplier =>
      1.0 -
      getUpgradeLevel(UpgradeType.fuelEfficiency) *
          GameConfig.fuelEfficiencyReductionPerLevel;

  double get radarRange =>
      GameConfig.radarBaseRange +
      getUpgradeLevel(UpgradeType.radarRange) * GameConfig.radarRangePerLevel;

  bool get canBreakWalls => getUpgradeLevel(UpgradeType.wallBreaker) > 0;

  double get wallBreakFuelCost {
    final level = getUpgradeLevel(UpgradeType.wallBreaker);
    if (level <= 0) return double.infinity;
    return GameConfig.fuelCostToBreak -
        (level - 1) * GameConfig.breakFuelReductionPerLevel;
  }

  // -- Purchase --

  bool canAfford(int cost) => currency >= cost;

  bool purchaseUpgrade(UpgradeDefinition def) {
    final currentLevel = getUpgradeLevel(def.type);
    if (currentLevel >= def.maxLevel) return false;

    final cost = def.costForLevel(currentLevel);
    if (cost < 0 || !canAfford(cost)) return false;

    currency -= cost;
    upgradeLevels[def.type] = currentLevel + 1;
    return true;
  }

  // -- Serialization --

  Map<String, dynamic> toJson() => {
        'currency': currency,
        'upgradeLevels': {
          for (final entry in upgradeLevels.entries)
            entry.key.name: entry.value,
        },
        'totalRuns': totalRuns,
        'totalFlagsCollected': totalFlagsCollected,
        'bestFlagsInRun': bestFlagsInRun,
      };

  factory PlayerData.fromJson(Map<String, dynamic> json) {
    final upgradeMap = <UpgradeType, int>{};
    final rawUpgrades = json['upgradeLevels'] as Map<String, dynamic>?;
    if (rawUpgrades != null) {
      for (final type in UpgradeType.values) {
        upgradeMap[type] = (rawUpgrades[type.name] as int?) ?? 0;
      }
    } else {
      for (final type in UpgradeType.values) {
        upgradeMap[type] = 0;
      }
    }

    return PlayerData(
      currency: (json['currency'] as int?) ?? 0,
      upgradeLevels: upgradeMap,
      totalRuns: (json['totalRuns'] as int?) ?? 0,
      totalFlagsCollected: (json['totalFlagsCollected'] as int?) ?? 0,
      bestFlagsInRun: (json['bestFlagsInRun'] as int?) ?? 0,
    );
  }
}
