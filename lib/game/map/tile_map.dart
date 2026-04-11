import 'dart:math';

/// Represents a single cell in the maze grid.
class MazeCell {
  final int row;
  final int col;

  /// Which walls are open (passable).
  bool openNorth;
  bool openSouth;
  bool openEast;
  bool openWest;

  bool visited;

  MazeCell({
    required this.row,
    required this.col,
    this.openNorth = false,
    this.openSouth = false,
    this.openEast = false,
    this.openWest = false,
    this.visited = false,
  });

  /// Number of open passages from this cell.
  int get openCount =>
      (openNorth ? 1 : 0) +
      (openSouth ? 1 : 0) +
      (openEast ? 1 : 0) +
      (openWest ? 1 : 0);

  /// Whether this cell is a dead end (only one opening).
  bool get isDeadEnd => openCount == 1;
}

/// Identifies the wall edge between two adjacent cells (canonical form).
class WallEdge {
  final int row1, col1, row2, col2;

  WallEdge(int r1, int c1, int r2, int c2)
      : row1 = (r1 < r2 || (r1 == r2 && c1 < c2)) ? r1 : r2,
        col1 = (r1 < r2 || (r1 == r2 && c1 < c2)) ? c1 : c2,
        row2 = (r1 < r2 || (r1 == r2 && c1 < c2)) ? r2 : r1,
        col2 = (r1 < r2 || (r1 == r2 && c1 < c2)) ? c2 : c1;

  @override
  bool operator ==(Object other) =>
      other is WallEdge &&
      row1 == other.row1 &&
      col1 == other.col1 &&
      row2 == other.row2 &&
      col2 == other.col2;

  @override
  int get hashCode => Object.hash(row1, col1, row2, col2);
}

/// The maze grid — a 2D array of [MazeCell]s plus placement data
/// for game entities (flags, fuel, enemies, player start).
class TileMap {
  final int rows;
  final int cols;
  final List<List<MazeCell>> cells;

  late final Point<int> playerStart;
  final List<Point<int>> flagPositions = [];
  final List<Point<int>> fuelPositions = [];
  final List<Point<int>> enemySpawnPositions = [];

  /// Set of breakable walls (walls that are closed but can be broken).
  final Set<WallEdge> breakableWalls = {};

  TileMap({required this.rows, required this.cols})
      : cells = List.generate(
          rows,
          (r) => List.generate(cols, (c) => MazeCell(row: r, col: c)),
        );

  MazeCell cellAt(int row, int col) => cells[row][col];

  bool inBounds(int row, int col) =>
      row >= 0 && row < rows && col >= 0 && col < cols;

  /// Check if the wall between two adjacent cells is breakable.
  bool isWallBreakable(int r1, int c1, int r2, int c2) {
    if (!inBounds(r1, c1) || !inBounds(r2, c2)) return false;
    return breakableWalls.contains(WallEdge(r1, c1, r2, c2));
  }

  /// Break a wall, opening the passage between two adjacent cells.
  /// Returns true if the wall was breakable and is now open.
  bool breakWall(int r1, int c1, int r2, int c2) {
    final edge = WallEdge(r1, c1, r2, c2);
    if (!breakableWalls.contains(edge)) return false;
    breakableWalls.remove(edge);
    openWallBetween(cellAt(r1, c1), cellAt(r2, c2));
    return true;
  }

  /// Returns neighboring cells that haven't been visited yet.
  List<MazeCell> unvisitedNeighbors(MazeCell cell) {
    final neighbors = <MazeCell>[];
    if (cell.row > 0 && !cells[cell.row - 1][cell.col].visited) {
      neighbors.add(cells[cell.row - 1][cell.col]);
    }
    if (cell.row < rows - 1 && !cells[cell.row + 1][cell.col].visited) {
      neighbors.add(cells[cell.row + 1][cell.col]);
    }
    if (cell.col > 0 && !cells[cell.row][cell.col - 1].visited) {
      neighbors.add(cells[cell.row][cell.col - 1]);
    }
    if (cell.col < cols - 1 && !cells[cell.row][cell.col + 1].visited) {
      neighbors.add(cells[cell.row][cell.col + 1]);
    }
    return neighbors;
  }

  /// Opens the wall between two adjacent cells.
  void openWallBetween(MazeCell a, MazeCell b) {
    if (a.row == b.row) {
      // Horizontal neighbors
      if (a.col < b.col) {
        a.openEast = true;
        b.openWest = true;
      } else {
        a.openWest = true;
        b.openEast = true;
      }
    } else {
      // Vertical neighbors
      if (a.row < b.row) {
        a.openSouth = true;
        b.openNorth = true;
      } else {
        a.openNorth = true;
        b.openSouth = true;
      }
    }
  }
}
