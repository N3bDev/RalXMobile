import 'dart:math';
import 'dart:ui' as ui;

import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import '../../config/game_config.dart';
import '../../config/theme.dart';
import '../map/tile_map.dart';

/// Minimap radar widget showing maze, player, enemies, and flags
/// within the player's radar range.
class MinimapWidget extends StatelessWidget {
  final TileMap tileMap;
  final Vector2 playerPosition;
  final List<Vector2> enemyPositions;
  final List<Vector2> flagPositions;
  final double radarRange;
  final double size;

  const MinimapWidget({
    super.key,
    required this.tileMap,
    required this.playerPosition,
    required this.enemyPositions,
    required this.flagPositions,
    required this.radarRange,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: RalxTheme.hudBackground,
        shape: BoxShape.circle,
        border: Border.all(
          color: RalxTheme.player.withValues(alpha: 0.3),
          width: 1.5,
        ),
      ),
      child: ClipOval(
        child: CustomPaint(
          size: Size(size, size),
          painter: _MinimapPainter(
            tileMap: tileMap,
            playerPosition: playerPosition,
            enemyPositions: enemyPositions,
            flagPositions: flagPositions,
            radarRange: radarRange,
          ),
        ),
      ),
    );
  }
}

class _MinimapPainter extends CustomPainter {
  final TileMap tileMap;
  final Vector2 playerPosition;
  final List<Vector2> enemyPositions;
  final List<Vector2> flagPositions;
  final double radarRange;

  _MinimapPainter({
    required this.tileMap,
    required this.playerPosition,
    required this.enemyPositions,
    required this.flagPositions,
    required this.radarRange,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final ts = GameConfig.tileSize;

    // Player's cell coordinates
    final playerCol = playerPosition.x / ts;
    final playerRow = playerPosition.y / ts;

    // Scale: how many pixels per tile on the minimap
    final viewDiameter = radarRange * 2;
    final scale = size.width / (viewDiameter * ts);

    // Clip to circle
    canvas.save();
    canvas.clipPath(Path()..addOval(Rect.fromLTWH(0, 0, size.width, size.height)));

    // Background
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Paint()..color = RalxTheme.background.withValues(alpha: 0.8),
    );

    // Calculate visible cell range
    final minRow = (playerRow - radarRange).floor().clamp(0, tileMap.rows - 1);
    final maxRow = (playerRow + radarRange).ceil().clamp(0, tileMap.rows - 1);
    final minCol = (playerCol - radarRange).floor().clamp(0, tileMap.cols - 1);
    final maxCol = (playerCol + radarRange).ceil().clamp(0, tileMap.cols - 1);

    final wallPaint = Paint()
      ..color = RalxTheme.wall.withValues(alpha: 0.6)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    final breakablePaint = Paint()
      ..color = RalxTheme.wallBreakable.withValues(alpha: 0.6)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    // Draw walls for visible cells
    for (int r = minRow; r <= maxRow; r++) {
      for (int c = minCol; c <= maxCol; c++) {
        final cell = tileMap.cellAt(r, c);

        // Cell position relative to player, in minimap pixels
        final cellX = center.dx + (c - playerCol) * ts * scale;
        final cellY = center.dy + (r - playerRow) * ts * scale;
        final cellSize = ts * scale;

        // Draw walls
        if (!cell.openNorth) {
          final isBreakable = tileMap.isWallBreakable(r - 1, c, r, c);
          canvas.drawLine(
            Offset(cellX, cellY),
            Offset(cellX + cellSize, cellY),
            isBreakable ? breakablePaint : wallPaint,
          );
        }
        if (!cell.openWest) {
          final isBreakable = tileMap.isWallBreakable(r, c - 1, r, c);
          canvas.drawLine(
            Offset(cellX, cellY),
            Offset(cellX, cellY + cellSize),
            isBreakable ? breakablePaint : wallPaint,
          );
        }
        // South and east for edge cells
        if (r == maxRow && !cell.openSouth) {
          canvas.drawLine(
            Offset(cellX, cellY + cellSize),
            Offset(cellX + cellSize, cellY + cellSize),
            wallPaint,
          );
        }
        if (c == maxCol && !cell.openEast) {
          canvas.drawLine(
            Offset(cellX + cellSize, cellY),
            Offset(cellX + cellSize, cellY + cellSize),
            wallPaint,
          );
        }
      }
    }

    // Draw flags as gold dots
    final flagPaint = Paint()..color = RalxTheme.flag;
    for (final pos in flagPositions) {
      final dx = center.dx + (pos.x / ts - playerCol) * ts * scale;
      final dy = center.dy + (pos.y / ts - playerRow) * ts * scale;
      final dist = sqrt(pow(pos.x / ts - playerCol, 2) + pow(pos.y / ts - playerRow, 2));
      if (dist <= radarRange) {
        canvas.drawCircle(Offset(dx, dy), 3, flagPaint);
      }
    }

    // Draw enemies as red dots
    final enemyPaint = Paint()..color = RalxTheme.enemy;
    for (final pos in enemyPositions) {
      final dx = center.dx + (pos.x / ts - playerCol) * ts * scale;
      final dy = center.dy + (pos.y / ts - playerRow) * ts * scale;
      final dist = sqrt(pow(pos.x / ts - playerCol, 2) + pow(pos.y / ts - playerRow, 2));
      if (dist <= radarRange) {
        canvas.drawCircle(Offset(dx, dy), 3, enemyPaint);
      }
    }

    // Draw player as cyan dot at center
    final playerPaint = Paint()..color = RalxTheme.player;
    canvas.drawCircle(center, 4, playerPaint);

    // Radar edge fade
    final fadePaint = Paint()
      ..shader = ui.Gradient.radial(
        center,
        size.width / 2,
        [Colors.transparent, RalxTheme.background.withValues(alpha: 0.8)],
        [0.7, 1.0],
      );
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), fadePaint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(_MinimapPainter oldDelegate) => true;
}
