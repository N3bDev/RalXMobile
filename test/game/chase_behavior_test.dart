import 'package:flutter_test/flutter_test.dart';
import 'package:flame/components.dart';
import 'package:ralx_mobile/config/game_config.dart';
import 'package:ralx_mobile/game/ai/chase_behavior.dart';
import 'package:ralx_mobile/game/map/maze_generator.dart';

void main() {
  group('ChaseBehavior', () {
    test('finds a path in a generated maze', () {
      final generator = MazeGenerator(seed: 42);
      final map = generator.generate(rows: 10, cols: 10);
      final behavior = ChaseBehavior(map: map);

      final ts = GameConfig.tileSize;
      final start = Vector2(ts / 2, ts / 2); // Cell (0,0)
      final target = Vector2(5 * ts + ts / 2, 5 * ts + ts / 2); // Cell (5,5)

      final next = behavior.getNextPosition(start, target);
      expect(next, isNotNull);
    });

    test('returns target when in same cell', () {
      final generator = MazeGenerator(seed: 42);
      final map = generator.generate(rows: 10, cols: 10);
      final behavior = ChaseBehavior(map: map);

      final ts = GameConfig.tileSize;
      final pos = Vector2(ts / 2, ts / 2);
      final target = Vector2(ts / 2 + 5, ts / 2 + 5);

      final next = behavior.getNextPosition(pos, target);
      expect(next, equals(target));
    });

    test('next position is adjacent cell center', () {
      final generator = MazeGenerator(seed: 42);
      final map = generator.generate(rows: 10, cols: 10);
      final behavior = ChaseBehavior(map: map);

      final ts = GameConfig.tileSize;
      final start = Vector2(ts / 2, ts / 2); // Cell (0,0) center
      final target = Vector2(9 * ts + ts / 2, 9 * ts + ts / 2);

      final next = behavior.getNextPosition(start, target);
      if (next != null) {
        // Next position should be the center of an adjacent cell
        final nextCol = ((next.x - ts / 2) / ts).round();
        final nextRow = ((next.y - ts / 2) / ts).round();
        // Should be one step away from (0,0)
        final dist = (nextCol - 0).abs() + (nextRow - 0).abs();
        expect(dist, equals(1));
      }
    });
  });
}
