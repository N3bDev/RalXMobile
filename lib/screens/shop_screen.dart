import 'package:flutter/material.dart';

import '../config/theme.dart';
import '../models/player_data.dart';
import '../models/upgrade.dart';
import '../services/save_service.dart';

/// Upgrade shop screen — purchase permanent upgrades between runs.
class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key});

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  late PlayerData _playerData;

  @override
  void initState() {
    super.initState();
    _playerData = SaveService.instance.loadPlayerData();
  }

  void _buyUpgrade(UpgradeDefinition def) {
    if (_playerData.purchaseUpgrade(def)) {
      SaveService.instance.savePlayerData(_playerData);
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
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
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.arrow_back,
                          color: RalxTheme.textPrimary),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'UPGRADES',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: RalxTheme.textPrimary,
                        letterSpacing: 4,
                      ),
                    ),
                    const Spacer(),
                    // Currency
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: RalxTheme.hudBackground,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.monetization_on,
                              color: RalxTheme.currency, size: 20),
                          const SizedBox(width: 6),
                          Text(
                            '${_playerData.currency}',
                            style: const TextStyle(
                              color: RalxTheme.currency,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Upgrade list
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: UpgradeDefinition.all.length,
                  itemBuilder: (context, index) {
                    return _buildUpgradeCard(UpgradeDefinition.all[index]);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUpgradeCard(UpgradeDefinition def) {
    final currentLevel = _playerData.getUpgradeLevel(def.type);
    final isMaxed = currentLevel >= def.maxLevel;
    final cost = isMaxed ? 0 : def.costForLevel(currentLevel);
    final canAfford = !isMaxed && _playerData.canAfford(cost);

    // Choose icon based on type
    final icon = switch (def.type) {
      UpgradeType.fuelTank => Icons.local_gas_station,
      UpgradeType.speed => Icons.speed,
      UpgradeType.armor => Icons.shield,
      UpgradeType.fuelEfficiency => Icons.eco,
      UpgradeType.radarRange => Icons.radar,
      UpgradeType.wallBreaker => Icons.construction,
    };

    // Choose color based on type
    final color = switch (def.type) {
      UpgradeType.fuelTank => RalxTheme.fuel,
      UpgradeType.speed => RalxTheme.player,
      UpgradeType.armor => RalxTheme.textPrimary,
      UpgradeType.fuelEfficiency => RalxTheme.fuelAccent,
      UpgradeType.radarRange => RalxTheme.flagAccent,
      UpgradeType.wallBreaker => RalxTheme.wallBreakable,
    };

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: RalxTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: canAfford
              ? color.withValues(alpha: 0.4)
              : RalxTheme.wall.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          // Icon
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(width: 16),

          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  def.name,
                  style: const TextStyle(
                    color: RalxTheme.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  def.description,
                  style: TextStyle(
                    color: RalxTheme.textSecondary.withValues(alpha: 0.7),
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 8),
                // Level indicator
                Row(
                  children: List.generate(def.maxLevel, (i) {
                    return Container(
                      width: 24,
                      height: 6,
                      margin: const EdgeInsets.only(right: 4),
                      decoration: BoxDecoration(
                        color: i < currentLevel
                            ? color
                            : RalxTheme.wall.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    );
                  }),
                ),
              ],
            ),
          ),

          // Buy button
          if (isMaxed)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: RalxTheme.wall.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text(
                'MAX',
                style: TextStyle(
                  color: RalxTheme.textSecondary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            )
          else
            GestureDetector(
              onTap: canAfford ? () => _buyUpgrade(def) : null,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: canAfford
                      ? color
                      : RalxTheme.buttonDisabled.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.monetization_on,
                      size: 16,
                      color: canAfford
                          ? RalxTheme.background
                          : RalxTheme.textSecondary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '$cost',
                      style: TextStyle(
                        color: canAfford
                            ? RalxTheme.background
                            : RalxTheme.textSecondary,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
