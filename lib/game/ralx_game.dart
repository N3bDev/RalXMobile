import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';

import '../config/game_config.dart';
import '../models/player_data.dart';
import 'ai/chase_behavior.dart';
import 'components/enemy.dart';
import 'components/flag.dart';
import 'components/fuel_pickup.dart';
import 'components/player.dart';
import 'components/smoke_trail.dart';
import 'input/joystick_controller.dart';
import 'map/maze_generator.dart';
import 'map/map_renderer.dart';
import 'map/tile_map.dart';
import 'systems/difficulty.dart';
import 'systems/run_manager.dart';

/// The main Flame game class. Orchestrates all game systems and components.
class RalxGame extends FlameGame with HasCollisionDetection {
  final PlayerData playerData;
  final void Function() onDeath;

  late TileMap currentMap;
  late Player player;
  late RunManager runManager;
  late JoystickController joystick;
  late MapRenderer mapRenderer;
  late Difficulty difficulty;
  bool isLoaded = false;

  final List<Enemy> enemies = [];
  final List<Flag> flags = [];
  final List<FuelPickup> fuelPickups = [];

  final SmokeTrailSystem _smokeTrail = SmokeTrailSystem();
  double _invincibleTimer = 0;

  RalxGame({
    required this.playerData,
    required this.onDeath,
  }) {
    // Initialize run manager eagerly so HUD can access it immediately
    runManager = RunManager(playerData: playerData);
  }

  // -- Minimap data accessors --
  List<Vector2> get enemyPositions =>
      enemies.map((e) => e.position).toList();
  List<Vector2> get uncollectedFlagPositions =>
      flags.where((f) => !f.collected).map((f) => f.position).toList();

  @override
  Future<void> onLoad() async {
    // Compute difficulty from total runs
    difficulty = Difficulty.fromRuns(playerData.totalRuns);

    // Generate maze with difficulty-scaled parameters
    final generator = MazeGenerator();
    currentMap = generator.generate(
      rows: difficulty.mazeRows,
      cols: difficulty.mazeCols,
      enemyCount: difficulty.enemyCount,
      fuelCount: difficulty.fuelPickupCount,
    );

    // Render the maze
    mapRenderer = MapRenderer(tileMap: currentMap);
    world.add(mapRenderer);

    // Spawn player
    final ts = GameConfig.tileSize;
    player = Player(speed: playerData.playerSpeed);
    player.position = Vector2(
      currentMap.playerStart.y * ts + ts / 2,
      currentMap.playerStart.x * ts + ts / 2,
    );
    world.add(player);

    // Spawn flags
    for (final pos in currentMap.flagPositions) {
      final flag = Flag(
        position: Vector2(pos.y * ts + ts / 2, pos.x * ts + ts / 2),
      );
      flags.add(flag);
      world.add(flag);
    }

    // Spawn fuel pickups
    for (final pos in currentMap.fuelPositions) {
      final pickup = FuelPickup(
        position: Vector2(pos.y * ts + ts / 2, pos.x * ts + ts / 2),
      );
      fuelPickups.add(pickup);
      world.add(pickup);
    }

    // Spawn enemies with difficulty-scaled speed
    final chaseBehavior = ChaseBehavior(map: currentMap);
    for (final pos in currentMap.enemySpawnPositions) {
      final enemy = Enemy(
        position: Vector2(pos.y * ts + ts / 2, pos.x * ts + ts / 2),
        chaseBehavior: chaseBehavior,
        speed: difficulty.enemySpeed,
      );
      enemies.add(enemy);
      world.add(enemy);
    }

    // Set up joystick
    joystick = JoystickController();
    joystick.attachPlayer(player);
    camera.viewport.add(joystick);

    // Camera follows player
    camera.follow(player, maxSpeed: 400, snap: true);

    // Set camera zoom for good visibility
    camera.viewfinder.zoom = 0.8;

    isLoaded = true;
  }

  @override
  void update(double dt) {
    super.update(dt);

    if (!isLoaded || !runManager.isPlaying) return;

    // Update run systems
    runManager.update(dt);

    // Check fuel death
    if (runManager.state != RunState.playing) {
      _handleDeath();
      return;
    }

    // Update invincibility timer
    if (_invincibleTimer > 0) {
      _invincibleTimer -= dt;
    }

    // Check player-flag collisions
    for (final flag in flags.toList()) {
      if (!flag.collected && _overlaps(player, flag)) {
        flag.collect();
        runManager.collectFlag();
      }
    }

    // Check player-fuel collisions
    for (final pickup in fuelPickups.toList()) {
      if (!pickup.collected && _overlaps(player, pickup)) {
        pickup.collect();
        runManager.collectFuel();
      }
    }

    // Check player-enemy collisions (skip during invincibility)
    if (_invincibleTimer <= 0) {
      for (final enemy in enemies) {
        if (_overlaps(player, enemy)) {
          if (runManager.absorbHit()) {
            _triggerInvincibility();
            break;
          } else {
            runManager.endRun();
            _handleDeath();
            return;
          }
        }
      }
    }

    // Spawn smoke
    if (_smokeTrail.update(dt)) {
      world.add(SmokePuff(position: player.position.clone()));
    }
  }

  bool _overlaps(PositionComponent a, PositionComponent b) {
    final dist = a.position.distanceTo(b.position);
    return dist < (a.size.x / 2 + b.size.x / 2) * GameConfig.overlapFactor;
  }

  void _triggerInvincibility() {
    _invincibleTimer = GameConfig.invincibilityDuration;
    // Visual flash effect: briefly change player opacity
    player.opacity = 0.4;
    Future.delayed(
      Duration(
          milliseconds: (GameConfig.invincibilityDuration * 1000).toInt()),
      () {
        if (player.isMounted) player.opacity = 1.0;
      },
    );
  }

  /// Break a wall in the maze. Called by player when hitting a breakable wall.
  void breakWall(int r1, int c1, int r2, int c2) {
    final fuelCost = playerData.wallBreakFuelCost;
    if (runManager.fuelSystem.fuel < fuelCost) return;

    if (currentMap.breakWall(r1, c1, r2, c2)) {
      runManager.fuelSystem.addFuel(-fuelCost);
      mapRenderer.removeBreakableWall(WallEdge(r1, c1, r2, c2));
    }
  }

  void _handleDeath() {
    player.alive = false;
    onDeath();
  }

  RunManager get currentRunManager => runManager;
}
