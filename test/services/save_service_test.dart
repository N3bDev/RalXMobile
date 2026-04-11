import 'package:flutter_test/flutter_test.dart';
import 'package:ralx_mobile/models/player_data.dart';
import 'package:ralx_mobile/models/upgrade.dart';

void main() {
  group('PlayerData', () {
    test('default values', () {
      final data = PlayerData();
      expect(data.currency, 0);
      expect(data.totalRuns, 0);
      expect(data.getUpgradeLevel(UpgradeType.fuelTank), 0);
      expect(data.getUpgradeLevel(UpgradeType.speed), 0);
    });

    test('serialization round-trip', () {
      final original = PlayerData(
        currency: 500,
        totalRuns: 10,
        totalFlagsCollected: 42,
        bestFlagsInRun: 8,
      );
      original.upgradeLevels[UpgradeType.fuelTank] = 3;
      original.upgradeLevels[UpgradeType.speed] = 2;

      final json = original.toJson();
      final restored = PlayerData.fromJson(json);

      expect(restored.currency, 500);
      expect(restored.totalRuns, 10);
      expect(restored.totalFlagsCollected, 42);
      expect(restored.bestFlagsInRun, 8);
      expect(restored.getUpgradeLevel(UpgradeType.fuelTank), 3);
      expect(restored.getUpgradeLevel(UpgradeType.speed), 2);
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
  });
}
