import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

abstract final class StorageKeys {
  static const String pets = 'pocketkin_pets';
  static const String activePetId = 'pocketkin_active_pet_id';
  static const String currentHour = 'pocketkin_current_hour';
  static const String transactions = 'pocketkin_transactions';
  static const String inventory = 'pocketkin_inventory';
  static const String activeExpeditions = 'pocketkin_active_expeditions';
  static const String pendingRewards = 'ppocketkin_pending_rewards';
  static const String claimedExpeditionCount = 'pocketkin_claimed_expeditions';
  static const String achievements = 'pocketkin_achievements';
}

class StorageService {
  StorageService(this._prefs);

  final SharedPreferences _prefs;

  static Future<StorageService> create() async {
    final prefs = await SharedPreferences.getInstance();
    return StorageService(prefs);
  }

  int? readInt(String key) => _prefs.getInt(key);

  Future<bool> writeInt(String key, int value) => _prefs.setInt(key, value);

  String? readString(String key) => _prefs.getString(key);

  Future<bool> writeString(String key, String value) =>
      _prefs.setString(key, value);

  Map<String, dynamic>? readJsonMap(String key) {
    final raw = _prefs.getString(key);
    if (raw == null) return null;
    return jsonDecode(raw) as Map<String, dynamic>;
  }

  Future<bool> writeJsonMap(String key, Map<String, dynamic> data) =>
      _prefs.setString(key, jsonEncode(data));

  List<Map<String, dynamic>>? readJsonList(String key) {
    final raw = _prefs.getString(key);
    if (raw == null) return null;
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded.cast<Map<String, dynamic>>();
  }

  Future<bool> writeJsonList(String key, List<Map<String, dynamic>> data) =>
      _prefs.setString(key, jsonEncode(data));

  Future<bool> remove(String key) => _prefs.remove(key);

  Future<bool> clearAll() => _prefs.clear();
}