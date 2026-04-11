import 'dart:ui';

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';

import '../../config/game_config.dart';
import '../../config/theme.dart';
import '../ai/chase_behavior.dart';
import '../ralx_game.dart';

/// An enemy car that chases the player through the maze.
class Enemy extends PositionComponent
    with CollisionCallbacks, HasGameReference<RalxGame> {
  final ChaseBehavior chaseBehavior;
  final double speed;

  /// How often to recalculate path (seconds).
  static const double _pathUpdateInterval = 0.3;
  double _pathTimer = 0;
  Vector2? _nextTarget;

  Enemy({
    required super.position,
    required this.chaseBehavior,
    this.speed = GameConfig.enemySpeed,
  }) : super(
          size: Vector2.all(GameConfig.enemySize),
          anchor: Anchor.center,
        );

  @override
  Future<void> onLoad() async {
    add(RectangleHitbox(isSolid: true));
  }

  @override
  void update(double dt) {
    super.update(dt);

    if (!game.player.alive) return;

    // Periodically recalculate path
    _pathTimer += dt;
    if (_pathTimer >= _pathUpdateInterval || _nextTarget == null) {
      _pathTimer = 0;
      _nextTarget = chaseBehavior.getNextPosition(
        position,
        game.player.position,
      );
    }

    // Move toward next target cell
    if (_nextTarget != null) {
      final direction = _nextTarget! - position;
      final distance = direction.length;

      if (distance > 2) {
        direction.normalize();
        final step = direction * speed * dt;
        if (step.length > distance) {
          position = _nextTarget!;
        } else {
          position += step;
        }
      } else {
        // Reached target cell, request new path
        _nextTarget = null;
      }
    }
  }

  @override
  void render(Canvas canvas) {
    // Enemy car body
    final bodyPaint = Paint()..color = RalxTheme.enemy;
    final bodyRect = Rect.fromLTWH(0, 0, size.x, size.y);
    canvas.drawRRect(
      RRect.fromRectAndRadius(bodyRect, const Radius.circular(8)),
      bodyPaint,
    );

    // Angry eyes
    final eyePaint = Paint()..color = RalxTheme.textPrimary;
    canvas.drawRect(
      Rect.fromLTWH(size.x * 0.2, size.y * 0.3, 8, 4),
      eyePaint,
    );
    canvas.drawRect(
      Rect.fromLTWH(size.x * 0.6, size.y * 0.3, 8, 4),
      eyePaint,
    );

    // Menacing grill
    final grillPaint = Paint()..color = RalxTheme.enemyAccent;
    canvas.drawRect(
      Rect.fromLTWH(size.x * 0.2, size.y * 0.65, size.x * 0.6, 4),
      grillPaint,
    );

    // Glow effect
    final glowPaint = Paint()
      ..color = RalxTheme.enemy.withValues(alpha: 0.15)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
    canvas.drawCircle(
      Offset(size.x / 2, size.y / 2),
      size.x * 0.6,
      glowPaint,
    );
  }
}
