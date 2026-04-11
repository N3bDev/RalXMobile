import 'package:hive/hive.dart';

import '../models/player_data.dart';

/// Hive-based persistence for player data and settings.
class SaveService {
  static final SaveService instance = SaveService._();
  SaveService._();

  static const String _playerBoxName = 'player';
  static const String _playerDataKey = 'data';

  late Box<dynamic> _playerBox;

  Future<void> init() async {
    _playerBox = await Hive.openBox(_playerBoxName);
  }

  PlayerData loadPlayerData() {
    final raw = _playerBox.get(_playerDataKey);
    if (raw == null) return PlayerData();
    return PlayerData.fromJson(Map<String, dynamic>.from(raw as Map));
  }

  Future<void> savePlayerData(PlayerData data) async {
    await _playerBox.put(_playerDataKey, data.toJson());
  }

  Future<void> clearAll() async {
    await _playerBox.clear();
  }
}
