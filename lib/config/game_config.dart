/// All tunable game constants in one place.
/// Adjust these to balance gameplay without touching game logic.
class GameConfig {
  GameConfig._();

  // -- Map --
  static const int mazeColumns = 25;
  static const int mazeRows = 25;
  static const double tileSize = 64.0;

  // -- Player --
  static const double playerSpeed = 200.0; // pixels per second
  static const double playerSize = 48.0;

  // -- Fuel --
  static const double baseFuelMax = 100.0;
  static const double fuelDrainRate = 4.0; // per second
  static const double fuelPickupAmount = 20.0;
  static const int fuelPickupCount = 8;

  // -- Flags --
  static const int flagCount = 10;
  static const int currencyPerFlag = 10;

  // -- Enemies --
  static const int enemyCount = 3;
  static const double enemySpeed = 140.0;
  static const double enemyDetectionRange = 300.0;
  static const double enemySize = 48.0;

  // -- Upgrades --
  static const double fuelUpgradeIncrement = 20.0;
  static const int fuelUpgradeMaxLevel = 5;
  static const List<int> fuelUpgradeCosts = [50, 120, 250, 500, 1000];

  static const double speedUpgradeIncrement = 30.0;
  static const int speedUpgradeMaxLevel = 5;
  static const List<int> speedUpgradeCosts = [60, 150, 300, 600, 1200];

  // -- Smoke Trail --
  static const double smokeInterval = 0.08; // seconds between puffs
  static const double smokeLifetime = 0.6; // seconds before fade out
  static const double smokeRadius = 8.0;

  // -- Collision --
  static const double collisionMargin = 2.0;
  static const double overlapFactor = 0.7;

  // -- Difficulty --
  static const int runsPerDifficultyTier = 5;
  static const int maxDifficultyTier = 10;
  static const int extraEnemiesPerTwoTiers = 1;
  static const double enemySpeedBoostPerTier = 0.05;
  static const int extraMazeSizePerThreeTiers = 2;
  static const int fewerFuelPerTwoTiers = 1;

  // -- Armor Upgrade --
  static const int armorUpgradeMaxLevel = 3;
  static const List<int> armorUpgradeCosts = [100, 300, 800];
  static const int armorHitsPerLevel = 1;

  // -- Fuel Efficiency Upgrade --
  static const int fuelEfficiencyMaxLevel = 5;
  static const List<int> fuelEfficiencyCosts = [40, 100, 200, 450, 900];
  static const double fuelEfficiencyReductionPerLevel = 0.10;

  // -- Radar Upgrade --
  static const int radarUpgradeMaxLevel = 5;
  static const List<int> radarUpgradeCosts = [30, 80, 180, 400, 850];
  static const double radarBaseRange = 3.0;
  static const double radarRangePerLevel = 2.0;

  // -- Wall Breaker Upgrade --
  static const int wallBreakerMaxLevel = 3;
  static const List<int> wallBreakerCosts = [80, 250, 600];
  static const double fuelCostToBreak = 8.0;
  static const double breakFuelReductionPerLevel = 3.0;

  // -- Breakable Walls --
  static const double breakableWallChance = 0.12;

  // -- HUD --
  static const double hudPadding = 16.0;
  static const double fuelBarWidth = 200.0;
  static const double fuelBarHeight = 20.0;
  static const double minimapSize = 120.0;
  static const double minimapMargin = 16.0;

  // -- Invincibility (after armor hit) --
  static const double invincibilityDuration = 1.0;
}
