import 'dart:ui';

import 'package:flame/components.dart';

import '../../config/game_config.dart';
import '../../config/theme.dart';
import 'tile_map.dart';

/// Renders the [TileMap] as Flame [RectangleComponent] walls.
///
/// Each maze cell is [tileSize] x [tileSize]. Walls are drawn as thin
/// rectangles on the edges of each cell where passages are closed.
class MapRenderer extends Component {
  final TileMap tileMap;
  static const double wallThickness = 4.0;

  /// Track breakable wall components so they can be removed when broken.
  final Map<WallEdge, List<Component>> _breakableWallComponents = {};

  MapRenderer({required this.tileMap});

  @override
  Future<void> onLoad() async {
    final ts = GameConfig.tileSize;

    // Draw floor background for each cell
    for (int r = 0; r < tileMap.rows; r++) {
      for (int c = 0; c < tileMap.cols; c++) {
        add(RectangleComponent(
          position: Vector2(c * ts, r * ts),
          size: Vector2(ts, ts),
          paint: _paintFor(RalxTheme.background),
        ));
      }
    }

    // Draw outer boundary walls
    _addOuterWalls(ts);

    // Draw internal walls
    for (int r = 0; r < tileMap.rows; r++) {
      for (int c = 0; c < tileMap.cols; c++) {
        final cell = tileMap.cellAt(r, c);
        final x = c * ts;
        final y = r * ts;

        // Only draw south and east walls to avoid duplicates.

        // South wall
        if (!cell.openSouth && r < tileMap.rows - 1) {
          final edge = WallEdge(r, c, r + 1, c);
          final isBreakable = tileMap.breakableWalls.contains(edge);
          final color = isBreakable ? RalxTheme.wallBreakable : RalxTheme.wall;

          final wallComp = RectangleComponent(
            position: Vector2(x, y + ts - wallThickness / 2),
            size: Vector2(ts, wallThickness),
            paint: _paintFor(color),
          );
          add(wallComp);

          if (isBreakable) {
            final comps = <Component>[wallComp];
            // Add crack marks
            for (int i = 1; i < 4; i++) {
              final crack = RectangleComponent(
                position: Vector2(
                    x + ts * i / 4 - 1, y + ts - wallThickness / 2 - 1),
                size: Vector2(2, wallThickness + 2),
                paint: _paintFor(RalxTheme.wallBreakableCrack),
              );
              add(crack);
              comps.add(crack);
            }
            _breakableWallComponents[edge] = comps;
          }
        }

        // East wall
        if (!cell.openEast && c < tileMap.cols - 1) {
          final edge = WallEdge(r, c, r, c + 1);
          final isBreakable = tileMap.breakableWalls.contains(edge);
          final color = isBreakable ? RalxTheme.wallBreakable : RalxTheme.wall;

          final wallComp = RectangleComponent(
            position: Vector2(x + ts - wallThickness / 2, y),
            size: Vector2(wallThickness, ts),
            paint: _paintFor(color),
          );
          add(wallComp);

          if (isBreakable) {
            final comps = <Component>[wallComp];
            // Add crack marks
            for (int i = 1; i < 4; i++) {
              final crack = RectangleComponent(
                position: Vector2(
                    x + ts - wallThickness / 2 - 1, y + ts * i / 4 - 1),
                size: Vector2(wallThickness + 2, 2),
                paint: _paintFor(RalxTheme.wallBreakableCrack),
              );
              add(crack);
              comps.add(crack);
            }
            _breakableWallComponents[edge] = comps;
          }
        }
      }
    }
  }

  /// Remove the visual components for a broken wall.
  void removeBreakableWall(WallEdge edge) {
    final comps = _breakableWallComponents.remove(edge);
    if (comps != null) {
      for (final comp in comps) {
        comp.removeFromParent();
      }
    }
  }

  void _addOuterWalls(double ts) {
    final totalWidth = tileMap.cols * ts;
    final totalHeight = tileMap.rows * ts;

    // Top wall
    add(RectangleComponent(
      position: Vector2(0, -wallThickness / 2),
      size: Vector2(totalWidth, wallThickness),
      paint: _paintFor(RalxTheme.wall),
    ));
    // Bottom wall
    add(RectangleComponent(
      position: Vector2(0, totalHeight - wallThickness / 2),
      size: Vector2(totalWidth, wallThickness),
      paint: _paintFor(RalxTheme.wall),
    ));
    // Left wall
    add(RectangleComponent(
      position: Vector2(-wallThickness / 2, 0),
      size: Vector2(wallThickness, totalHeight),
      paint: _paintFor(RalxTheme.wall),
    ));
    // Right wall
    add(RectangleComponent(
      position: Vector2(totalWidth - wallThickness / 2, 0),
      size: Vector2(wallThickness, totalHeight),
      paint: _paintFor(RalxTheme.wall),
    ));
  }

  static Paint _paintFor(Color color) {
    return Paint()..color = color;
  }
}
