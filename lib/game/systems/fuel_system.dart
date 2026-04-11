import '../../config/game_config.dart';

/// Manages fuel consumption during a run.
class FuelSystem {
  double _fuel;
  final double maxFuel;
  final double drainRate;

  FuelSystem({
    required this.maxFuel,
    this.drainRate = GameConfig.fuelDrainRate,
  }) : _fuel = maxFuel;

  double get fuel => _fuel;
  double get fuelPercent => _fuel / maxFuel;
  bool get isEmpty => _fuel <= 0;

  /// Drain fuel over time. Returns true if fuel just ran out.
  bool update(double dt) {
    if (_fuel <= 0) return false;

    _fuel -= drainRate * dt;
    if (_fuel <= 0) {
      _fuel = 0;
      return true; // just ran out
    }
    return false;
  }

  void addFuel(double amount) {
    _fuel = (_fuel + amount).clamp(0, maxFuel);
  }

  void reset() {
    _fuel = maxFuel;
  }
}
