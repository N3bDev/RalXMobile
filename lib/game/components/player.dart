import 'dart:ui';

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';

import '../../config/game_config.dart';
import '../../config/theme.dart';
import '../map/map_renderer.dart';
import '../ralx_game.dart';

/// The four cardinal directions the player car can face.
enum Direction { up, down, left, right }

/// The player's car — always moving forward in the current direction.
/// The player taps the joystick to queue a turn at the next opportunity.
class Player extends PositionComponent
    with CollisionCallbacks, HasGameReference<RalxGame> {
  Direction direction = Direction.right;
  Direction? _queuedDirection;

  double speed;
  bool alive = true;

  Player({required this.speed})
      : super(
          size: Vector2.all(GameConfig.playerSize),
          anchor: Anchor.center,
        );

  /// Queue a direction change (applied when movement is valid).
  void queueDirection(Direction dir) {
    _queuedDirection = dir;
  }

  @override
  Future<void> onLoad() async {
    add(RectangleHitbox());
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (!alive) return;

    // Try queued direction first
    if (_queuedDirection != null) {
      final testPos = _positionForDirection(_queuedDirection!, dt);
      if (!_wouldCollideWithWall(testPos)) {
        direction = _queuedDirection!;
        _queuedDirection = null;
      }
    }

    // Move in current direction
    final nextPos = _positionForDirection(direction, dt);
    if (!_wouldCollideWithWall(nextPos)) {
      position = nextPos;
    }
  }

  Vector2 _positionForDirection(Direction dir, double dt) {
    final delta = speed * dt;
    switch (dir) {
      case Direction.up:
        return position + Vector2(0, -delta);
      case Direction.down:
        return position + Vector2(0, delta);
      case Direction.left:
        return position + Vector2(-delta, 0);
      case Direction.right:
        return position + Vector2(delta, 0);
    }
  }

  bool _wouldCollideWithWall(Vector2 testPos) {
    final halfSize = size.x / 2;
    final margin = 2.0;
    final testRect = Rect.fromCenter(
      center: Offset(testPos.x, testPos.y),
      width: size.x - margin,
      height: size.y - margin,
    );

    // Check against maze bounds
    final ts = GameConfig.tileSize;
    final mapWidth = game.currentMap.cols * ts;
    final mapHeight = game.currentMap.rows * ts;

    if (testRect.left < 0 ||
        testRect.top < 0 ||
        testRect.right > mapWidth ||
        testRect.bottom > mapHeight) {
      return true;
    }

    // Check which grid cells this position overlaps and test walls
    final minCol = ((testPos.x - halfSize) / ts).floor();
    final maxCol = ((testPos.x + halfSize) / ts).floor();
    final minRow = ((testPos.y - halfSize) / ts).floor();
    final maxRow = ((testPos.y + halfSize) / ts).floor();

    for (int r = minRow; r <= maxRow; r++) {
      for (int c = minCol; c <= maxCol; c++) {
        if (!game.currentMap.inBounds(r, c)) continue;
        final cell = game.currentMap.cellAt(r, c);

        final cellLeft = c * ts;
        final cellTop = r * ts;
        final cellRight = cellLeft + ts;
        final cellBottom = cellTop + ts;

        // Check north wall of cell
        if (!cell.openNorth && r > 0) {
          if (testRect.top < cellTop + MapRenderer.wallThickness &&
              testRect.bottom > cellTop - MapRenderer.wallThickness &&
              testRect.right > cellLeft &&
              testRect.left < cellRight) {
            return true;
          }
        }

        // Check south wall of cell
        if (!cell.openSouth && r < game.currentMap.rows - 1) {
          if (testRect.bottom > cellBottom - MapRenderer.wallThickness &&
              testRect.top < cellBottom + MapRenderer.wallThickness &&
              testRect.right > cellLeft &&
              testRect.left < cellRight) {
            return true;
          }
        }

        // Check west wall of cell
        if (!cell.openWest && c > 0) {
          if (testRect.left < cellLeft + MapRenderer.wallThickness &&
              testRect.right > cellLeft - MapRenderer.wallThickness &&
              testRect.bottom > cellTop &&
              testRect.top < cellBottom) {
            return true;
          }
        }

        // Check east wall of cell
        if (!cell.openEast && c < game.currentMap.cols - 1) {
          if (testRect.right > cellRight - MapRenderer.wallThickness &&
              testRect.left < cellRight + MapRenderer.wallThickness &&
              testRect.bottom > cellTop &&
              testRect.top < cellBottom) {
            return true;
          }
        }
      }
    }

    return false;
  }

  @override
  void render(Canvas canvas) {
    // Draw car body
    final bodyPaint = Paint()..color = RalxTheme.player;
    final bodyRect = Rect.fromLTWH(0, 0, size.x, size.y);
    canvas.drawRRect(
      RRect.fromRectAndRadius(bodyRect, const Radius.circular(8)),
      bodyPaint,
    );

    // Draw headlights to indicate direction
    final headlightPaint = Paint()..color = RalxTheme.textPrimary;
    const hlSize = 6.0;

    switch (direction) {
      case Direction.up:
        canvas.drawCircle(Offset(size.x * 0.3, 4), hlSize / 2, headlightPaint);
        canvas.drawCircle(Offset(size.x * 0.7, 4), hlSize / 2, headlightPaint);
        break;
      case Direction.down:
        canvas.drawCircle(
            Offset(size.x * 0.3, size.y - 4), hlSize / 2, headlightPaint);
        canvas.drawCircle(
            Offset(size.x * 0.7, size.y - 4), hlSize / 2, headlightPaint);
        break;
      case Direction.left:
        canvas.drawCircle(Offset(4, size.y * 0.3), hlSize / 2, headlightPaint);
        canvas.drawCircle(Offset(4, size.y * 0.7), hlSize / 2, headlightPaint);
        break;
      case Direction.right:
        canvas.drawCircle(
            Offset(size.x - 4, size.y * 0.3), hlSize / 2, headlightPaint);
        canvas.drawCircle(
            Offset(size.x - 4, size.y * 0.7), hlSize / 2, headlightPaint);
        break;
    }
  }
}

