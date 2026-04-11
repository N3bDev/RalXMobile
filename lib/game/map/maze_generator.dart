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
    double breakableWallChance = GameConfig.breakableWallChance,
  }) {
    final map = TileMap(rows: rows, cols: cols);

    // -- Step 1: Carve the maze using recursive backtracker --
    _carveMaze(map);

    // -- Step 2: Place breakable walls --
    _placeBreakableWalls(map, breakableWallChance);

    // -- Step 3: Place player start (top-left area) --
    map.playerStart = const Point(1, 1);

    // -- Step 4: Collect dead ends and intersections for entity placement --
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

    // -- Step 5: Place flags (prefer dead ends — reward exploration) --
    final flagCandidates = [...deadEnds, ...openCells];
    for (int i = 0; i < flagCount && i < flagCandidates.length; i++) {
      map.flagPositions.add(flagCandidates[i]);
    }

    // Remove placed flags from candidate pools
    final usedPositions = <Point<int>>{...map.flagPositions};

    // -- Step 6: Place fuel pickups (spread across the map) --
    final fuelCandidates =
        openCells.where((p) => !usedPositions.contains(p)).toList();
    fuelCandidates.shuffle(_rng);
    for (int i = 0; i < fuelCount && i < fuelCandidates.length; i++) {
      map.fuelPositions.add(fuelCandidates[i]);
      usedPositions.add(fuelCandidates[i]);
    }

    // -- Step 7: Place enemy spawns (far from player start) --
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

  /// Mark a percentage of closed internal walls as breakable.
  /// These create shortcuts through the maze for players with the
  /// Wall Breaker upgrade.
  void _placeBreakableWalls(TileMap map, double chance) {
    if (chance <= 0) return;

    final closedWalls = <WallEdge>[];

    // Collect all closed internal walls
    for (int r = 0; r < map.rows; r++) {
      for (int c = 0; c < map.cols; c++) {
        final cell = map.cellAt(r, c);

        // Check south wall (between r,c and r+1,c)
        if (r < map.rows - 1 && !cell.openSouth) {
          closedWalls.add(WallEdge(r, c, r + 1, c));
        }
        // Check east wall (between r,c and r,c+1)
        if (c < map.cols - 1 && !cell.openEast) {
          closedWalls.add(WallEdge(r, c, r, c + 1));
        }
      }
    }

    // Shuffle and select a percentage
    closedWalls.shuffle(_rng);
    final count = (closedWalls.length * chance).round();

    for (int i = 0; i < count && i < closedWalls.length; i++) {
      map.breakableWalls.add(closedWalls[i]);
    }
  }

  double _distFromStart(Point<int> p) {
    return sqrt((p.x * p.x + p.y * p.y).toDouble());
  }
}
