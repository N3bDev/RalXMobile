import 'package:flutter/material.dart';

import '../config/theme.dart';
import '../services/save_service.dart';
import 'game_screen.dart';
import 'shop_screen.dart';

class MainMenuScreen extends StatelessWidget {
  const MainMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final playerData = SaveService.instance.loadPlayerData();

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [RalxTheme.background, RalxTheme.surface],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Title
                const Text(
                  'RALX',
                  style: TextStyle(
                    fontSize: 64,
                    fontWeight: FontWeight.w900,
                    color: RalxTheme.player,
                    letterSpacing: 12,
                    shadows: [
                      Shadow(
                        color: RalxTheme.player,
                        blurRadius: 20,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'RALLY ROGUELIKE',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w300,
                    color: RalxTheme.textSecondary.withValues(alpha: 0.7),
                    letterSpacing: 8,
                  ),
                ),
                const SizedBox(height: 60),

                // Play button
                SizedBox(
                  width: 220,
                  child: ElevatedButton(
                    onPressed: () => _startGame(context),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.play_arrow, size: 28),
                        SizedBox(width: 8),
                        Text('PLAY'),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Shop button
                SizedBox(
                  width: 220,
                  child: OutlinedButton(
                    onPressed: () => _openShop(context),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: RalxTheme.currency,
                      side: const BorderSide(color: RalxTheme.currency),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 32, vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.store, size: 24),
                        SizedBox(width: 8),
                        Text(
                          'UPGRADES',
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 40),

                // Currency display
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  decoration: BoxDecoration(
                    color: RalxTheme.hudBackground,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.monetization_on,
                          color: RalxTheme.currency, size: 24),
                      const SizedBox(width: 8),
                      Text(
                        '${playerData.currency}',
                        style: const TextStyle(
                          color: RalxTheme.currency,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Stats
                if (playerData.totalRuns > 0)
                  Text(
                    'Runs: ${playerData.totalRuns}  |  Best: ${playerData.bestFlagsInRun} flags',
                    style: TextStyle(
                      color: RalxTheme.textSecondary.withValues(alpha: 0.5),
                      fontSize: 12,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _startGame(BuildContext context) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const GameScreen()),
    );
  }

  void _openShop(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const ShopScreen()),
    );
  }
}
