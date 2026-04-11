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

  TileMap({required this.rows, required this.cols})
      : cells = List.generate(
          rows,
          (r) => List.generate(cols, (c) => MazeCell(row: r, col: c)),
        );

  MazeCell cellAt(int row, int col) => cells[row][col];

  bool inBounds(int row, int col) =>
      row >= 0 && row < rows && col >= 0 && col < cols;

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
