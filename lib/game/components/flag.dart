import 'dart:ui';

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';

import '../../config/theme.dart';

/// A collectible flag/checkpoint that awards score and currency.
class Flag extends PositionComponent with CollisionCallbacks {
  bool collected = false;

  Flag({required super.position})
      : super(
          size: Vector2.all(32),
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

    // Flag pole
    final polePaint = Paint()..color = RalxTheme.textPrimary;
    canvas.drawRect(
      Rect.fromLTWH(size.x * 0.3, 2, 2, size.y - 4),
      polePaint,
    );

    // Flag banner (triangle)
    final flagPaint = Paint()..color = RalxTheme.flag;
    final path = Path()
      ..moveTo(size.x * 0.3 + 2, 4)
      ..lineTo(size.x - 4, size.y * 0.3)
      ..lineTo(size.x * 0.3 + 2, size.y * 0.5)
      ..close();
    canvas.drawPath(path, flagPaint);

    // Glow effect
    final glowPaint = Paint()
      ..color = RalxTheme.flag.withValues(alpha: 0.2)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    canvas.drawCircle(
      Offset(size.x / 2, size.y / 2),
      size.x * 0.6,
      glowPaint,
    );
  }
}
