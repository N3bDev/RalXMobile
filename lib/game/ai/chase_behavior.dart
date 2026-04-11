import 'dart:collection';
import 'dart:math';

import 'package:flame/components.dart';

import '../../config/game_config.dart';
import '../map/tile_map.dart';

/// Greedy best-first pathfinding on the maze grid.
/// Returns the next direction an enemy should move to reach the target.
class ChaseBehavior {
  final TileMap map;

  ChaseBehavior({required this.map});

  /// Find the next grid cell to move toward when chasing [target]
  /// from [current] position.
  /// Returns the world-space position of the next cell center, or null
  /// if no path exists.
  Vector2? getNextPosition(Vector2 current, Vector2 target) {
    final ts = GameConfig.tileSize;
    final startCol = (current.x / ts).floor().clamp(0, map.cols - 1);
    final startRow = (current.y / ts).floor().clamp(0, map.rows - 1);
    final endCol = (target.x / ts).floor().clamp(0, map.cols - 1);
    final endRow = (target.y / ts).floor().clamp(0, map.rows - 1);

    if (startRow == endRow && startCol == endCol) {
      return target; // Same cell, move directly toward target
    }

    // BFS to find shortest path
    final path = _bfs(startRow, startCol, endRow, endCol);
    if (path == null || path.length < 2) return null;

    // Return center of the next cell in the path
    final next = path[1];
    return Vector2(
      next.y * ts + ts / 2,
      next.x * ts + ts / 2,
    );
  }

  /// BFS shortest path. Returns list of Point(row, col) from start to end.
  List<Point<int>>? _bfs(int startRow, int startCol, int endRow, int endCol) {
    final start = Point(startRow, startCol);
    final end = Point(endRow, endCol);

    final visited = <Point<int>>{start};
    final parent = <Point<int>, Point<int>>{};
    final queue = Queue<Point<int>>()..add(start);

    while (queue.isNotEmpty) {
      final current = queue.removeFirst();
      if (current == end) {
        return _reconstructPath(parent, start, end);
      }

      for (final neighbor in _getPassableNeighbors(current)) {
        if (!visited.contains(neighbor)) {
          visited.add(neighbor);
          parent[neighbor] = current;
          queue.add(neighbor);
        }
      }
    }

    return null; // No path found
  }

  List<Point<int>> _getPassableNeighbors(Point<int> pos) {
    final cell = map.cellAt(pos.x, pos.y);
    final neighbors = <Point<int>>[];

    if (cell.openNorth && pos.x > 0) {
      neighbors.add(Point(pos.x - 1, pos.y));
    }
    if (cell.openSouth && pos.x < map.rows - 1) {
      neighbors.add(Point(pos.x + 1, pos.y));
    }
    if (cell.openWest && pos.y > 0) {
      neighbors.add(Point(pos.x, pos.y - 1));
    }
    if (cell.openEast && pos.y < map.cols - 1) {
      neighbors.add(Point(pos.x, pos.y + 1));
    }

    return neighbors;
  }

  List<Point<int>> _reconstructPath(
    Map<Point<int>, Point<int>> parent,
    Point<int> start,
    Point<int> end,
  ) {
    final path = <Point<int>>[];
    var current = end;
    while (current != start) {
      path.add(current);
      current = parent[current]!;
    }
    path.add(start);
    return path.reversed.toList();
  }
}
