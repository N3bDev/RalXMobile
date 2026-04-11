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
import 'systems/run_manager.dart';

/// The main Flame game class. Orchestrates all game systems and components.
class RalxGame extends FlameGame with HasCollisionDetection {
  final PlayerData playerData;
  final void Function() onDeath;

  late TileMap currentMap;
  late Player player;
  late RunManager runManager;
  late JoystickController joystick;
  bool isLoaded = false;

  final List<Enemy> enemies = [];
  final List<Flag> flags = [];
  final List<FuelPickup> fuelPickups = [];

  final SmokeTrailSystem _smokeTrail = SmokeTrailSystem();

  RalxGame({
    required this.playerData,
    required this.onDeath,
  }) {
    // Initialize run manager eagerly so HUD can access it immediately
    runManager = RunManager(playerData: playerData);
  }

  @override
  Future<void> onLoad() async {
    // Generate maze
    final generator = MazeGenerator();
    currentMap = generator.generate();

    // Render the maze
    final mapRenderer = MapRenderer(tileMap: currentMap);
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

    // Spawn enemies
    final chaseBehavior = ChaseBehavior(map: currentMap);
    for (final pos in currentMap.enemySpawnPositions) {
      final enemy = Enemy(
        position: Vector2(pos.y * ts + ts / 2, pos.x * ts + ts / 2),
        chaseBehavior: chaseBehavior,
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

    // Check player-enemy collisions
    for (final enemy in enemies) {
      if (_overlaps(player, enemy)) {
        runManager.endRun();
        _handleDeath();
        return;
      }
    }

    // Spawn smoke
    if (_smokeTrail.update(dt)) {
      world.add(SmokePuff(position: player.position.clone()));
    }
  }

  bool _overlaps(PositionComponent a, PositionComponent b) {
    final dist = a.position.distanceTo(b.position);
    return dist < (a.size.x / 2 + b.size.x / 2) * 0.7;
  }

  void _handleDeath() {
    player.alive = false;
    onDeath();
  }

  RunManager get currentRunManager => runManager;
}
