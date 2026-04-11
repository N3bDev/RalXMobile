# RalX Mobile

A Rally-X inspired roguelike mobile game built with Flutter and the Flame engine.

## Concept

Navigate procedurally generated mazes in your car, collect flags, dodge enemy vehicles, and manage your fuel. Every death earns currency to purchase permanent upgrades. How far can you get?

**Core Loop:** Play -> Collect Flags -> Avoid Enemies -> Manage Fuel -> Die -> Upgrade -> Repeat

## Tech Stack

- **Flutter** — Cross-platform framework (iOS + Android)
- **Flame Engine** — 2D game engine for rendering, collision, and game loop
- **Hive** — Fast local storage for persistent save data
- **Dart** — Primary language

## Getting Started

### Prerequisites

- [Flutter SDK](https://flutter.dev/docs/get-started/install) (3.24+)
- iOS Simulator or Android Emulator

### Setup

```bash
# Clone and enter the project
git clone <repo-url>
cd RalXMobile

# Install dependencies
flutter pub get

# Run on your device/simulator
flutter run
```

## Project Structure

```
lib/
├── main.dart                   # Entry point
├── app.dart                    # MaterialApp setup
├── config/                     # Game constants and visual theme
├── game/                       # Flame game code
│   ├── ralx_game.dart          # Main game class
│   ├── components/             # Player, enemies, flags, HUD, etc.
│   ├── systems/                # Fuel, score, run lifecycle
│   ├── map/                    # Maze generation and rendering
│   ├── ai/                     # Enemy pathfinding
│   └── input/                  # Virtual joystick
├── screens/                    # Flutter UI (menu, shop, death screen)
├── models/                     # Data models (player data, upgrades)
└── services/                   # Persistence, ads, audio
```

## Game Features (MVP)

- Procedurally generated 25x25 mazes (recursive backtracker algorithm)
- Touch controls via virtual joystick
- Fuel management system (run out = death)
- 10 collectible flags per maze
- 3 enemy cars with BFS pathfinding chase AI
- Smoke trail visual effect (Rally-X homage)
- Death screen with run stats
- Upgrade shop: Fuel Tank, Turbo Engine (5 levels each)
- Persistent save data between sessions
- Clean vector/minimal art style

## Running Tests

```bash
flutter test
```

## License

Proprietary — All rights reserved.
