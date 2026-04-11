import 'package:flutter/foundation.dart';

import '../../config/game_config.dart';

/// Manages fuel consumption during a run.
class FuelSystem {
  double _fuel;
  final double maxFuel;
  final double drainRate;
  final double efficiency;

  /// Notifies HUD only when fuel percent changes meaningfully.
  final ValueNotifier<double> fuelPercentNotifier = ValueNotifier(1.0);

  FuelSystem({
    required this.maxFuel,
    this.drainRate = GameConfig.fuelDrainRate,
    this.efficiency = 1.0,
  }) : _fuel = maxFuel;

  double get fuel => _fuel;
  double get fuelPercent => _fuel / maxFuel;
  bool get isEmpty => _fuel <= 0;

  /// Drain fuel over time. Returns true if fuel just ran out.
  bool update(double dt) {
    if (_fuel <= 0) return false;

    _fuel -= drainRate * efficiency * dt;
    if (_fuel <= 0) {
      _fuel = 0;
      fuelPercentNotifier.value = 0;
      return true; // just ran out
    }
    fuelPercentNotifier.value = fuelPercent;
    return false;
  }

  void addFuel(double amount) {
    _fuel = (_fuel + amount).clamp(0, maxFuel);
    fuelPercentNotifier.value = fuelPercent;
  }

  void reset() {
    _fuel = maxFuel;
    fuelPercentNotifier.value = 1.0;
  }
}
