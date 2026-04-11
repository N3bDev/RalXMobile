import 'dart:math';

import 'package:flame/components.dart';
import 'package:flame/events.dart';

import '../../config/theme.dart';
import '../components/player.dart';

/// Virtual joystick overlay that converts touch input into
/// 4-directional commands for the player car.
class JoystickController extends JoystickComponent {
  JoystickController()
      : super(
          knob: CircleComponent(
            radius: 24,
            paint: Paint()
              ..color = RalxTheme.player.withValues(alpha: 0.7),
          ),
          background: CircleComponent(
            radius: 56,
            paint: Paint()
              ..color = RalxTheme.hudBackground.withValues(alpha: 0.5),
          ),
          margin: const EdgeInsets.only(left: 40, bottom: 40),
        );

  Player? _player;

  void attachPlayer(Player player) {
    _player = player;
  }

  @override
  void update(double dt) {
    super.update(dt);

    if (_player == null || !_player!.alive) return;
    if (direction == JoystickDirection.idle) return;

    // Convert joystick angle to 4-directional input
    final dir = _joystickToDirection();
    if (dir != null) {
      _player!.queueDirection(dir);
    }
  }

  Direction? _joystickToDirection() {
    if (delta.isZero()) return null;

    final angle = atan2(delta.y, delta.x);

    // Divide the circle into 4 quadrants
    if (angle >= -pi / 4 && angle < pi / 4) {
      return Direction.right;
    } else if (angle >= pi / 4 && angle < 3 * pi / 4) {
      return Direction.down;
    } else if (angle >= -3 * pi / 4 && angle < -pi / 4) {
      return Direction.up;
    } else {
      return Direction.left;
    }
  }
}
