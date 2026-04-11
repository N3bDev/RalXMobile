import 'package:flutter_test/flutter_test.dart';
import 'package:ralx_mobile/config/game_config.dart';
import 'package:ralx_mobile/game/systems/difficulty.dart';

void main() {
  group('Difficulty', () {
    test('tier 0 for first runs', () {
      final d = Difficulty.fromRuns(0);
      expect(d.tier, 0);
      expect(d.mazeRows, GameConfig.mazeRows);
      expect(d.mazeCols, GameConfig.mazeColumns);
      expect(d.enemyCount, GameConfig.enemyCount);
      expect(d.enemySpeed, GameConfig.enemySpeed);
    });

    test('tier increases every N runs', () {
      final d = Difficulty.fromRuns(GameConfig.runsPerDifficultyTier);
      expect(d.tier, 1);
    });

    test('tier caps at max', () {
      final d = Difficulty.fromRuns(999);
      expect(d.tier, GameConfig.maxDifficultyTier);
    });

    test('enemy count scales up with tier', () {
      final d0 = Difficulty.fromRuns(0);
      final d10 = Difficulty.fromRuns(10);
      expect(d10.enemyCount, greaterThanOrEqualTo(d0.enemyCount));
    });

    test('enemy speed scales up with tier', () {
      final d0 = Difficulty.fromRuns(0);
      final d10 = Difficulty.fromRuns(10);
      expect(d10.enemySpeed, greaterThan(d0.enemySpeed));
    });

    test('maze size scales up with tier', () {
      final d0 = Difficulty.fromRuns(0);
      final d15 = Difficulty.fromRuns(15);
      expect(d15.mazeRows, greaterThanOrEqualTo(d0.mazeRows));
    });

    test('fuel pickups decrease but have a minimum', () {
      final d = Difficulty.fromRuns(999);
      expect(d.fuelPickupCount, greaterThanOrEqualTo(3));
    });

    test('values scale monotonically', () {
      int prevEnemies = 0;
      double prevSpeed = 0;
      for (int runs = 0; runs <= 50; runs += 5) {
        final d = Difficulty.fromRuns(runs);
        expect(d.enemyCount, greaterThanOrEqualTo(prevEnemies));
        expect(d.enemySpeed, greaterThanOrEqualTo(prevSpeed));
        prevEnemies = d.enemyCount;
        prevSpeed = d.enemySpeed;
      }
    });
  });
}
