import 'dart:math';

import '../../config/game_config.dart';
import 'tile_map.dart';

/// Generates a maze using the recursive backtracker algorithm
/// (randomized depth-first search) and places game entities.
class MazeGenerator {
  final Random _rng;

  MazeGenerator({int? seed}) : _rng = Random(seed);

  /// Generates a complete [TileMap] with maze paths and entity placements.
  TileMap generate({
    int rows = GameConfig.mazeRows,
    int cols = GameConfig.mazeColumns,
    int flagCount = GameConfig.flagCount,
    int fuelCount = GameConfig.fuelPickupCount,
    int enemyCount = GameConfig.enemyCount,
  }) {
    final map = TileMap(rows: rows, cols: cols);

    // -- Step 1: Carve the maze using recursive backtracker --
    _carveMaze(map);

    // -- Step 2: Place player start (top-left area) --
    map.playerStart = const Point(1, 1);

    // -- Step 3: Collect dead ends and intersections for entity placement --
    final deadEnds = <Point<int>>[];
    final openCells = <Point<int>>[];

    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        final cell = map.cellAt(r, c);
        final point = Point(r, c);

        // Skip cells near player start
        if (r <= 2 && c <= 2) continue;

        if (cell.isDeadEnd) {
          deadEnds.add(point);
        } else if (cell.openCount >= 2) {
          openCells.add(point);
        }
      }
    }

    deadEnds.shuffle(_rng);
    openCells.shuffle(_rng);

    // -- Step 4: Place flags (prefer dead ends — reward exploration) --
    final flagCandidates = [...deadEnds, ...openCells];
    for (int i = 0; i < flagCount && i < flagCandidates.length; i++) {
      map.flagPositions.add(flagCandidates[i]);
    }

    // Remove placed flags from candidate pools
    final usedPositions = <Point<int>>{...map.flagPositions};

    // -- Step 5: Place fuel pickups (spread across the map) --
    final fuelCandidates =
        openCells.where((p) => !usedPositions.contains(p)).toList();
    fuelCandidates.shuffle(_rng);
    for (int i = 0; i < fuelCount && i < fuelCandidates.length; i++) {
      map.fuelPositions.add(fuelCandidates[i]);
      usedPositions.add(fuelCandidates[i]);
    }

    // -- Step 6: Place enemy spawns (far from player start) --
    final enemyCandidates = openCells
        .where((p) =>
            !usedPositions.contains(p) && _distFromStart(p) > rows * 0.3)
        .toList();
    enemyCandidates.sort(
        (a, b) => _distFromStart(b).compareTo(_distFromStart(a)));
    for (int i = 0; i < enemyCount && i < enemyCandidates.length; i++) {
      map.enemySpawnPositions.add(enemyCandidates[i]);
    }

    return map;
  }

  /// Carves passages using iterative DFS with an explicit stack.
  void _carveMaze(TileMap map) {
    final stack = <MazeCell>[];
    final start = map.cellAt(0, 0);
    start.visited = true;
    stack.add(start);

    while (stack.isNotEmpty) {
      final current = stack.last;
      final neighbors = map.unvisitedNeighbors(current);

      if (neighbors.isEmpty) {
        stack.removeLast();
      } else {
        final next = neighbors[_rng.nextInt(neighbors.length)];
        map.openWallBetween(current, next);
        next.visited = true;
        stack.add(next);
      }
    }
  }

  double _distFromStart(Point<int> p) {
    return sqrt((p.x * p.x + p.y * p.y).toDouble());
  }
}
