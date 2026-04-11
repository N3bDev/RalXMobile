import 'package:flame/game.dart';
import 'package:flutter/material.dart';

import '../config/game_config.dart';
import '../config/theme.dart';
import '../game/components/hud.dart';
import '../game/components/minimap.dart';
import '../game/ralx_game.dart';
import '../services/save_service.dart';
import 'death_screen.dart';
import 'main_menu_screen.dart';

/// Wraps the Flame game in a Flutter widget with HUD overlay.
class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late RalxGame _game;
  bool _isDead = false;

  @override
  void initState() {
    super.initState();
    _startNewGame();
  }

  void _startNewGame() {
    final playerData = SaveService.instance.loadPlayerData();
    _isDead = false;
    _game = RalxGame(
      playerData: playerData,
      onDeath: _onDeath,
    );
  }

  void _onDeath() {
    if (!mounted) return;
    setState(() {
      _isDead = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: RalxTheme.background,
      body: Stack(
        children: [
          // Game canvas
          GameWidget(game: _game),

          // HUD overlay — rebuilds only when notifier values change
          if (!_isDead)
            IgnorePointer(
              child: GameHud(
                fuelPercentNotifier:
                    _game.runManager.fuelSystem.fuelPercentNotifier,
                flagNotifier: _game.runManager.scoreSystem.flagNotifier,
                armorNotifier: _game.runManager.armorNotifier,
                totalFlags: _game.runManager.scoreSystem.totalFlags,
                minimapWidget: _MinimapTicker(game: _game),
              ),
            ),

          // Death overlay
          if (_isDead)
            DeathScreen(
              runStats: _game.currentRunManager.lastRunStats!,
              onRetry: () {
                setState(() {
                  _startNewGame();
                });
              },
              onQuit: () {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (_) => const MainMenuScreen()),
                );
              },
            ),
        ],
      ),
    );
  }
}

/// Minimap needs frequent updates (position changes), so it uses a
/// low-frequency ticker (~20fps) instead of rebuilding every frame.
class _MinimapTicker extends StatefulWidget {
  final RalxGame game;

  const _MinimapTicker({required this.game});

  @override
  State<_MinimapTicker> createState() => _MinimapTickerState();
}

class _MinimapTickerState extends State<_MinimapTicker>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  int _frameSkip = 0;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((_) {
      // Update at ~20fps (every 3rd frame at 60fps)
      _frameSkip++;
      if (_frameSkip >= 3 && mounted) {
        _frameSkip = 0;
        setState(() {});
      }
    });
    _ticker.start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.game.isLoaded) return const SizedBox();

    return MinimapWidget(
      tileMap: widget.game.currentMap,
      playerPosition: widget.game.player.position,
      enemyPositions: widget.game.enemyPositions,
      flagPositions: widget.game.uncollectedFlagPositions,
      radarRange: widget.game.playerData.radarRange,
      size: GameConfig.minimapSize,
    );
  }
}
