import 'package:flutter_test/flutter_test.dart';
import 'package:ralx_mobile/game/map/maze_generator.dart';

void main() {
  group('MazeGenerator', () {
    test('generates a maze with correct dimensions', () {
      final generator = MazeGenerator(seed: 42);
      final map = generator.generate(rows: 10, cols: 10);

      expect(map.rows, 10);
      expect(map.cols, 10);
    });

    test('all cells are visited after generation', () {
      final generator = MazeGenerator(seed: 42);
      final map = generator.generate(rows: 10, cols: 10);

      for (int r = 0; r < map.rows; r++) {
        for (int c = 0; c < map.cols; c++) {
          expect(map.cellAt(r, c).visited, isTrue,
              reason: 'Cell ($r, $c) should be visited');
        }
      }
    });

    test('every cell has at least one open wall', () {
      final generator = MazeGenerator(seed: 42);
      final map = generator.generate(rows: 10, cols: 10);

      for (int r = 0; r < map.rows; r++) {
        for (int c = 0; c < map.cols; c++) {
          expect(map.cellAt(r, c).openCount, greaterThan(0),
              reason: 'Cell ($r, $c) should have at least one opening');
        }
      }
    });

    test('places correct number of flags', () {
      final generator = MazeGenerator(seed: 42);
      final map = generator.generate(rows: 15, cols: 15, flagCount: 5);

      expect(map.flagPositions.length, 5);
    });

    test('places correct number of fuel pickups', () {
      final generator = MazeGenerator(seed: 42);
      final map = generator.generate(rows: 15, cols: 15, fuelCount: 4);

      expect(map.fuelPositions.length, 4);
    });

    test('places correct number of enemy spawns', () {
      final generator = MazeGenerator(seed: 42);
      final map = generator.generate(rows: 15, cols: 15, enemyCount: 3);

      expect(map.enemySpawnPositions.length, 3);
    });

    test('player start is set', () {
      final generator = MazeGenerator(seed: 42);
      final map = generator.generate(rows: 10, cols: 10);

      expect(map.playerStart.x, 1);
      expect(map.playerStart.y, 1);
    });

    test('deterministic with same seed', () {
      final map1 = MazeGenerator(seed: 123).generate(rows: 10, cols: 10);
      final map2 = MazeGenerator(seed: 123).generate(rows: 10, cols: 10);

      for (int r = 0; r < 10; r++) {
        for (int c = 0; c < 10; c++) {
          final c1 = map1.cellAt(r, c);
          final c2 = map2.cellAt(r, c);
          expect(c1.openNorth, c2.openNorth);
          expect(c1.openSouth, c2.openSouth);
          expect(c1.openEast, c2.openEast);
          expect(c1.openWest, c2.openWest);
        }
      }
    });

    test('different seed produces different maze', () {
      final map1 = MazeGenerator(seed: 1).generate(rows: 10, cols: 10);
      final map2 = MazeGenerator(seed: 999).generate(rows: 10, cols: 10);

      var differences = 0;
      for (int r = 0; r < 10; r++) {
        for (int c = 0; c < 10; c++) {
          final c1 = map1.cellAt(r, c);
          final c2 = map2.cellAt(r, c);
          if (c1.openNorth != c2.openNorth ||
              c1.openSouth != c2.openSouth ||
              c1.openEast != c2.openEast ||
              c1.openWest != c2.openWest) {
            differences++;
          }
        }
      }
      expect(differences, greaterThan(0));
    });
  });
}
