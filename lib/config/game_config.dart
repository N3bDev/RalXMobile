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

  // -- HUD --
  static const double hudPadding = 16.0;
  static const double fuelBarWidth = 200.0;
  static const double fuelBarHeight = 20.0;
}
