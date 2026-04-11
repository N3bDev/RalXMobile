import 'package:flutter_test/flutter_test.dart';
import 'package:ralx_mobile/game/systems/fuel_system.dart';

void main() {
  group('FuelSystem', () {
    test('starts at max fuel', () {
      final system = FuelSystem(maxFuel: 100.0, drainRate: 5.0);
      expect(system.fuel, 100.0);
      expect(system.fuelPercent, 1.0);
      expect(system.isEmpty, isFalse);
    });

    test('drains fuel over time', () {
      final system = FuelSystem(maxFuel: 100.0, drainRate: 10.0);
      system.update(1.0); // 1 second
      expect(system.fuel, 90.0);
      expect(system.fuelPercent, 0.9);
    });

    test('returns true when fuel just ran out', () {
      final system = FuelSystem(maxFuel: 10.0, drainRate: 10.0);
      final result = system.update(1.0); // drains all fuel
      expect(result, isTrue);
      expect(system.isEmpty, isTrue);
    });

    test('returns false when fuel was already empty', () {
      final system = FuelSystem(maxFuel: 10.0, drainRate: 10.0);
      system.update(1.0); // drain all
      final result = system.update(1.0); // already empty
      expect(result, isFalse);
    });

    test('addFuel restores fuel clamped to max', () {
      final system = FuelSystem(maxFuel: 100.0, drainRate: 10.0);
      system.update(5.0); // drain 50
      expect(system.fuel, 50.0);

      system.addFuel(30.0);
      expect(system.fuel, 80.0);

      system.addFuel(50.0); // would exceed max
      expect(system.fuel, 100.0);
    });

    test('reset restores to max', () {
      final system = FuelSystem(maxFuel: 100.0, drainRate: 10.0);
      system.update(5.0);
      expect(system.fuel, 50.0);

      system.reset();
      expect(system.fuel, 100.0);
      expect(system.fuelPercent, 1.0);
    });
  });
}
