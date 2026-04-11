import 'package:flame/game.dart';
import 'package:flutter/material.dart';

import '../config/theme.dart';
import '../game/components/hud.dart';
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

          // HUD overlay (rebuilds each frame via AnimatedBuilder-like approach)
          if (!_isDead)
            _HudTicker(game: _game),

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
                  MaterialPageRoute(
                      builder: (_) => const MainMenuScreen()),
                );
              },
            ),
        ],
      ),
    );
  }
}

/// Rebuilds the HUD every frame using the game's update loop.
class _HudTicker extends StatefulWidget {
  final RalxGame game;

  const _HudTicker({required this.game});

  @override
  State<_HudTicker> createState() => _HudTickerState();
}

class _HudTickerState extends State<_HudTicker>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((_) {
      if (mounted) setState(() {});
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
    return IgnorePointer(
      child: GameHud(
        fuelSystem: widget.game.runManager.fuelSystem,
        scoreSystem: widget.game.runManager.scoreSystem,
      ),
    );
  }
}
