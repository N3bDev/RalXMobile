import 'package:flutter_test/flutter_test.dart';
import 'package:ralx_mobile/game/map/maze_generator.dart';
import 'package:ralx_mobile/game/map/tile_map.dart';

void main() {
  group('WallEdge', () {
    test('canonical form normalizes order', () {
      final e1 = WallEdge(1, 2, 3, 4);
      final e2 = WallEdge(3, 4, 1, 2);
      expect(e1, equals(e2));
      expect(e1.hashCode, equals(e2.hashCode));
    });

    test('different edges are not equal', () {
      final e1 = WallEdge(1, 2, 3, 4);
      final e2 = WallEdge(1, 2, 3, 5);
      expect(e1, isNot(equals(e2)));
    });
  });

  group('TileMap breakable walls', () {
    test('isWallBreakable returns true for breakable walls', () {
      final map = TileMap(rows: 5, cols: 5);
      map.breakableWalls.add(WallEdge(1, 1, 1, 2));

      expect(map.isWallBreakable(1, 1, 1, 2), isTrue);
      expect(map.isWallBreakable(1, 2, 1, 1), isTrue); // reversed order
    });

    test('isWallBreakable returns false for non-breakable walls', () {
      final map = TileMap(rows: 5, cols: 5);
      expect(map.isWallBreakable(1, 1, 1, 2), isFalse);
    });

    test('breakWall opens the passage', () {
      final map = TileMap(rows: 5, cols: 5);
      map.breakableWalls.add(WallEdge(1, 1, 1, 2));

      // Before breaking: wall is closed
      expect(map.cellAt(1, 1).openEast, isFalse);
      expect(map.cellAt(1, 2).openWest, isFalse);

      final broke = map.breakWall(1, 1, 1, 2);
      expect(broke, isTrue);

      // After breaking: passage is open
      expect(map.cellAt(1, 1).openEast, isTrue);
      expect(map.cellAt(1, 2).openWest, isTrue);

      // No longer breakable
      expect(map.isWallBreakable(1, 1, 1, 2), isFalse);
    });

    test('breakWall fails for non-breakable wall', () {
      final map = TileMap(rows: 5, cols: 5);
      final broke = map.breakWall(1, 1, 1, 2);
      expect(broke, isFalse);
    });
  });

  group('MazeGenerator breakable walls', () {
    test('generates breakable walls', () {
      final gen = MazeGenerator(seed: 42);
      final map = gen.generate(
        rows: 15,
        cols: 15,
        breakableWallChance: 0.15,
      );
      expect(map.breakableWalls.length, greaterThan(0));
    });

    test('no breakable walls when chance is 0', () {
      final gen = MazeGenerator(seed: 42);
      final map = gen.generate(
        rows: 15,
        cols: 15,
        breakableWallChance: 0.0,
      );
      expect(map.breakableWalls.length, 0);
    });

    test('breakable walls are actual closed walls', () {
      final gen = MazeGenerator(seed: 42);
      final map = gen.generate(
        rows: 15,
        cols: 15,
        breakableWallChance: 0.2,
      );

      for (final edge in map.breakableWalls) {
        final cell1 = map.cellAt(edge.row1, edge.col1);
        final cell2 = map.cellAt(edge.row2, edge.col2);

        // The wall between them should be closed
        if (edge.row1 == edge.row2) {
          // Horizontal neighbors
          if (edge.col1 < edge.col2) {
            expect(cell1.openEast, isFalse,
                reason: 'Breakable wall should be a closed wall');
          }
        } else {
          // Vertical neighbors
          if (edge.row1 < edge.row2) {
            expect(cell1.openSouth, isFalse,
                reason: 'Breakable wall should be a closed wall');
          }
        }
      }
    });
  });
}
