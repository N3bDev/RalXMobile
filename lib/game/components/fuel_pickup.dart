import 'dart:ui';

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';

import '../../config/theme.dart';

/// A fuel canister pickup that restores player fuel.
class FuelPickup extends PositionComponent with CollisionCallbacks {
  bool collected = false;

  FuelPickup({required super.position})
      : super(
          size: Vector2.all(28),
          anchor: Anchor.center,
        );

  @override
  Future<void> onLoad() async {
    add(RectangleHitbox(isSolid: true));
  }

  void collect() {
    collected = true;
    removeFromParent();
  }

  @override
  void render(Canvas canvas) {
    if (collected) return;

    // Canister body
    final bodyPaint = Paint()..color = RalxTheme.fuel;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(4, 6, size.x - 8, size.y - 8),
        const Radius.circular(4),
      ),
      bodyPaint,
    );

    // Handle on top
    final handlePaint = Paint()
      ..color = RalxTheme.fuelAccent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.x * 0.3, 2, size.x * 0.4, 6),
        const Radius.circular(2),
      ),
      handlePaint,
    );

    // "F" label
    final textPaint = Paint()
      ..color = RalxTheme.background
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    // Simple F shape
    canvas.drawLine(
      Offset(size.x * 0.35, size.y * 0.35),
      Offset(size.x * 0.35, size.y * 0.75),
      textPaint,
    );
    canvas.drawLine(
      Offset(size.x * 0.35, size.y * 0.35),
      Offset(size.x * 0.65, size.y * 0.35),
      textPaint,
    );
    canvas.drawLine(
      Offset(size.x * 0.35, size.y * 0.55),
      Offset(size.x * 0.55, size.y * 0.55),
      textPaint,
    );

    // Glow
    final glowPaint = Paint()
      ..color = RalxTheme.fuel.withValues(alpha: 0.15)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    canvas.drawCircle(
      Offset(size.x / 2, size.y / 2),
      size.x * 0.5,
      glowPaint,
    );
  }
}
