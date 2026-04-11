import 'package:flutter_test/flutter_test.dart';
import 'package:ralx_mobile/models/player_data.dart';
import 'package:ralx_mobile/models/upgrade.dart';

void main() {
  group('PlayerData', () {
    test('default values', () {
      final data = PlayerData();
      expect(data.currency, 0);
      expect(data.totalRuns, 0);
      for (final type in UpgradeType.values) {
        expect(data.getUpgradeLevel(type), 0);
      }
    });

    test('serialization round-trip preserves all fields', () {
      final original = PlayerData(
        currency: 500,
        totalRuns: 10,
        totalFlagsCollected: 42,
        bestFlagsInRun: 8,
      );
      original.upgradeLevels[UpgradeType.fuelTank] = 3;
      original.upgradeLevels[UpgradeType.speed] = 2;
      original.upgradeLevels[UpgradeType.armor] = 1;
      original.upgradeLevels[UpgradeType.fuelEfficiency] = 4;
      original.upgradeLevels[UpgradeType.radarRange] = 2;
      original.upgradeLevels[UpgradeType.wallBreaker] = 1;

      final json = original.toJson();
      final restored = PlayerData.fromJson(json);

      expect(restored.currency, 500);
      expect(restored.totalRuns, 10);
      expect(restored.totalFlagsCollected, 42);
      expect(restored.bestFlagsInRun, 8);
      expect(restored.getUpgradeLevel(UpgradeType.fuelTank), 3);
      expect(restored.getUpgradeLevel(UpgradeType.speed), 2);
      expect(restored.getUpgradeLevel(UpgradeType.armor), 1);
      expect(restored.getUpgradeLevel(UpgradeType.fuelEfficiency), 4);
      expect(restored.getUpgradeLevel(UpgradeType.radarRange), 2);
      expect(restored.getUpgradeLevel(UpgradeType.wallBreaker), 1);
    });

    test('purchaseUpgrade deducts currency and increments level', () {
      final data = PlayerData(currency: 100);
      final fuelDef = UpgradeDefinition.all
          .firstWhere((d) => d.type == UpgradeType.fuelTank);

      final success = data.purchaseUpgrade(fuelDef);
      expect(success, isTrue);
      expect(data.getUpgradeLevel(UpgradeType.fuelTank), 1);
      expect(data.currency, 100 - fuelDef.costs[0]);
    });

    test('purchaseUpgrade fails when too expensive', () {
      final data = PlayerData(currency: 0);
      final fuelDef = UpgradeDefinition.all
          .firstWhere((d) => d.type == UpgradeType.fuelTank);

      final success = data.purchaseUpgrade(fuelDef);
      expect(success, isFalse);
      expect(data.getUpgradeLevel(UpgradeType.fuelTank), 0);
    });

    test('purchaseUpgrade fails when maxed', () {
      final data = PlayerData(currency: 99999);
      final fuelDef = UpgradeDefinition.all
          .firstWhere((d) => d.type == UpgradeType.fuelTank);

      // Buy all levels
      for (int i = 0; i < fuelDef.maxLevel; i++) {
        data.purchaseUpgrade(fuelDef);
      }

      final success = data.purchaseUpgrade(fuelDef);
      expect(success, isFalse);
      expect(data.getUpgradeLevel(UpgradeType.fuelTank), fuelDef.maxLevel);
    });

    test('maxFuel increases with fuel tank upgrades', () {
      final data = PlayerData();
      final baseFuel = data.maxFuel;

      data.upgradeLevels[UpgradeType.fuelTank] = 1;
      expect(data.maxFuel, greaterThan(baseFuel));
    });

    test('playerSpeed increases with speed upgrades', () {
      final data = PlayerData();
      final baseSpeed = data.playerSpeed;

      data.upgradeLevels[UpgradeType.speed] = 1;
      expect(data.playerSpeed, greaterThan(baseSpeed));
    });

    test('armorHits scales with armor upgrade', () {
      final data = PlayerData();
      expect(data.armorHits, 0);

      data.upgradeLevels[UpgradeType.armor] = 2;
      expect(data.armorHits, 2);
    });

    test('fuelDrainMultiplier decreases with efficiency upgrade', () {
      final data = PlayerData();
      expect(data.fuelDrainMultiplier, 1.0);

      data.upgradeLevels[UpgradeType.fuelEfficiency] = 3;
      expect(data.fuelDrainMultiplier, closeTo(0.7, 0.01));
    });

    test('radarRange increases with radar upgrade', () {
      final data = PlayerData();
      final baseRange = data.radarRange;

      data.upgradeLevels[UpgradeType.radarRange] = 2;
      expect(data.radarRange, greaterThan(baseRange));
    });

    test('canBreakWalls requires wall breaker level > 0', () {
      final data = PlayerData();
      expect(data.canBreakWalls, isFalse);

      data.upgradeLevels[UpgradeType.wallBreaker] = 1;
      expect(data.canBreakWalls, isTrue);
    });

    test('wallBreakFuelCost decreases with levels', () {
      final data = PlayerData();
      data.upgradeLevels[UpgradeType.wallBreaker] = 1;
      final cost1 = data.wallBreakFuelCost;

      data.upgradeLevels[UpgradeType.wallBreaker] = 2;
      final cost2 = data.wallBreakFuelCost;

      expect(cost2, lessThan(cost1));
    });

    test('fromJson handles missing upgrade types gracefully', () {
      // Simulate old save data without new upgrade types
      final json = {
        'currency': 100,
        'upgradeLevels': {'fuelTank': 2, 'speed': 1},
        'totalRuns': 5,
        'totalFlagsCollected': 20,
        'bestFlagsInRun': 6,
      };

      final data = PlayerData.fromJson(json);
      expect(data.currency, 100);
      expect(data.getUpgradeLevel(UpgradeType.fuelTank), 2);
      expect(data.getUpgradeLevel(UpgradeType.armor), 0);
      expect(data.getUpgradeLevel(UpgradeType.wallBreaker), 0);
    });
  });
}
