import 'package:flutter/foundation.dart';

import '../../config/game_config.dart';

/// Tracks score and flag collection during a run.
class ScoreSystem {
  int _flagsCollected = 0;
  int _totalFlags;
  double _survivalTime = 0;

  /// Notifies HUD when flag count changes.
  final ValueNotifier<int> flagNotifier = ValueNotifier(0);

  ScoreSystem({int totalFlags = GameConfig.flagCount})
      : _totalFlags = totalFlags;

  int get flagsCollected => _flagsCollected;
  int get totalFlags => _totalFlags;
  double get survivalTime => _survivalTime;
  bool get allFlagsCollected => _flagsCollected >= _totalFlags;

  int get currencyEarned => _flagsCollected * GameConfig.currencyPerFlag;

  void collectFlag() {
    _flagsCollected++;
    flagNotifier.value = _flagsCollected;
  }

  void update(double dt) {
    _survivalTime += dt;
  }

  void reset({int totalFlags = GameConfig.flagCount}) {
    _flagsCollected = 0;
    _totalFlags = totalFlags;
    _survivalTime = 0;
    flagNotifier.value = 0;
  }
}
