import 'dart:ui';

import 'package:flame/components.dart';

import '../../config/game_config.dart';
import '../../config/theme.dart';

/// A single smoke puff that fades out over time.
class SmokePuff extends CircleComponent {
  double _timeAlive = 0;
  final double lifetime;

  SmokePuff({required super.position, this.lifetime = GameConfig.smokeLifetime})
      : super(
          radius: GameConfig.smokeRadius,
          anchor: Anchor.center,
          paint: Paint()..color = RalxTheme.smoke,
        );

  @override
  void update(double dt) {
    super.update(dt);
    _timeAlive += dt;

    if (_timeAlive >= lifetime) {
      removeFromParent();
      return;
    }

    // Fade out and grow slightly
    final progress = _timeAlive / lifetime;
    final alpha = ((1.0 - progress) * 0.4 * 255).toInt().clamp(0, 255);
    paint.color = RalxTheme.smoke.withAlpha(alpha);
    radius = GameConfig.smokeRadius * (1.0 + progress * 0.5);
  }
}

/// Manages spawning smoke puffs behind the player.
class SmokeTrailSystem {
  double _timer = 0;

  /// Returns true when it's time to spawn a new puff.
  bool update(double dt) {
    _timer += dt;
    if (_timer >= GameConfig.smokeInterval) {
      _timer = 0;
      return true;
    }
    return false;
  }

  void reset() {
    _timer = 0;
  }
}
