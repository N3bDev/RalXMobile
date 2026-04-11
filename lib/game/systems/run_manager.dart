import '../../config/game_config.dart';
import '../../models/player_data.dart';
import '../../models/run_stats.dart';
import '../../services/save_service.dart';
import '../systems/fuel_system.dart';
import '../systems/score_system.dart';

enum RunState { playing, dead }

/// Manages the lifecycle of a single run and bridges to persistent data.
class RunManager {
  final PlayerData playerData;
  final FuelSystem fuelSystem;
  final ScoreSystem scoreSystem;

  RunState state = RunState.playing;
  RunStats? lastRunStats;

  RunManager({required this.playerData})
      : fuelSystem = FuelSystem(maxFuel: playerData.maxFuel),
        scoreSystem = ScoreSystem();

  bool get isPlaying => state == RunState.playing;

  /// Called each frame.
  void update(double dt) {
    if (state != RunState.playing) return;

    scoreSystem.update(dt);

    // Check fuel
    final fuelRanOut = fuelSystem.update(dt);
    if (fuelRanOut) {
      endRun();
    }
  }

  /// Collect a flag.
  void collectFlag() {
    scoreSystem.collectFlag();
    // Bonus: check if all flags collected (could trigger bonus or level clear)
  }

  /// Add fuel from a pickup.
  void collectFuel() {
    fuelSystem.addFuel(GameConfig.fuelPickupAmount);
  }

  /// End the run (enemy collision or fuel out).
  void endRun() {
    if (state == RunState.dead) return;
    state = RunState.dead;

    final earned = scoreSystem.currencyEarned;

    lastRunStats = RunStats(
      flagsCollected: scoreSystem.flagsCollected,
      totalFlags: scoreSystem.totalFlags,
      survivalTime: scoreSystem.survivalTime,
      currencyEarned: earned,
    );

    // Update persistent data
    playerData.currency += earned;
    playerData.totalRuns++;
    playerData.totalFlagsCollected += scoreSystem.flagsCollected;
    if (scoreSystem.flagsCollected > playerData.bestFlagsInRun) {
      playerData.bestFlagsInRun = scoreSystem.flagsCollected;
    }

    // Save
    SaveService.instance.savePlayerData(playerData);
  }

  /// Reset for a new run (creates new fuel/score systems).
  RunManager reset() {
    return RunManager(playerData: playerData);
  }
}
