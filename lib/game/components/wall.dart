import 'dart:ui';

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';

import '../../config/theme.dart';

/// A solid wall segment that blocks player and enemy movement.
class Wall extends RectangleComponent with CollisionCallbacks {
  Wall({
    required super.position,
    required super.size,
  }) : super(
          paint: Paint()..color = RalxTheme.wall,
        );

  @override
  Future<void> onLoad() async {
    add(RectangleHitbox());
  }
}
