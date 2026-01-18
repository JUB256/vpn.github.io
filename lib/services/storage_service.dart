import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/server_config.dart';

/// Secure storage for server configs
class StorageService {
  static final StorageService _instance = StorageService._internal();
  factory StorageService() => _instance;
  StorageService._internal();

  // Use secure storage for sensitive data (UUIDs, keys)
  static const _secureStorage = FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
    ),
  );

  // Use shared preferences for non-sensitive data
  SharedPreferences? _prefs;

  static const _configsKey = 'saved_configs';
  static const _activeConfigKey = 'active_config_id';
  static const _autoConnectKey = 'auto_connect';

  /// Initialize storage
  Future<void> initialize() async {
    _prefs = await SharedPreferences.getInstance();
    debugPrint('[Storage] Initialized');
  }

  /// Save a server config
  Future<bool> saveConfig(ServerConfig config) async {
    try {
      final configs = await getAllConfigs();
      
      // Check if config with same ID exists, replace it
      final existingIndex = configs.indexWhere((c) => c.id == config.id);
      if (existingIndex >= 0) {
        configs[existingIndex] = config;
        debugPrint('[Storage] Updated existing config: ${config.remark}');
      } else {
        configs.add(config);
        debugPrint('[Storage] Added new config: ${config.remark}');
      }
      
      // Save to secure storage (for sensitive data like UUIDs)
      await _saveConfigsSecure(configs);
      
      // Save to shared prefs (for non-sensitive metadata)
      await _saveConfigsMetadata(configs);
      
      return true;
    } catch (e) {
      debugPrint('[Storage] Failed to save config: $e');
      return false;
    }
  }

  /// Get all saved configs
  Future<List<ServerConfig>> getAllConfigs() async {
    try {
      // Try to load from secure storage first
      final secureConfigs = await _loadConfigsSecure();
      if (secureConfigs.isNotEmpty) {
        return secureConfigs;
      }
      
      // Fallback to shared prefs metadata
      final metadata = await _loadConfigsMetadata();
      return metadata;
      
    } catch (e) {
      debugPrint('[Storage] Failed to load configs: $e');
      return [];
    }
  }

  /// Get config by ID
  Future<ServerConfig?> getConfigById(String id) async {
    final configs = await getAllConfigs();
    try {
      return configs.firstWhere((c) => c.id == id);
    } catch (e) {
      return null;
    }
  }

  /// Delete a config
  Future<bool> deleteConfig(String id) async {
    try {
      final configs = await getAllConfigs();
      configs.removeWhere((c) => c.id == id);
      
      await _saveConfigsSecure(configs);
      await _saveConfigsMetadata(configs);
      
      // If this was the active config, clear it
      final activeId = await getActiveConfigId();
      if (activeId == id) {
        await setActiveConfigId(null);
      }
      
      debugPrint('[Storage] Deleted config: $id');
      return true;
    } catch (e) {
      debugPrint('[Storage] Failed to delete config: $e');
      return false;
    }
  }

  /// Save configs to secure storage (full data with sensitive info)
  Future<void> _saveConfigsSecure(List<ServerConfig> configs) async {
    final jsonList = configs.map((c) => c.toJson()).toList();
    final jsonString = jsonEncode(jsonList);
    await _secureStorage.write(key: _configsKey, value: jsonString);
  }

  /// Load configs from secure storage
  Future<List<ServerConfig>> _loadConfigsSecure() async {
    final jsonString = await _secureStorage.read(key: _configsKey);
    if (jsonString == null || jsonString.isEmpty) {
      return [];
    }
    
    final jsonList = jsonDecode(jsonString) as List;
    return jsonList.map((json) => ServerConfig.fromJson(json)).toList();
  }

  /// Save config metadata to shared prefs (non-sensitive)
  Future<void> _saveConfigsMetadata(List<ServerConfig> configs) async {
    final metadata = configs.map((c) => {
      'id': c.id,
      'remark': c.remark,
      'protocol': c.protocol,
      'address': c.address,
      'port': c.port,
      'security': c.security,
      'createdAt': c.createdAt.toIso8601String(),
    }).toList();
    
    await _prefs?.setString(_configsKey, jsonEncode(metadata));
  }

  /// Load config metadata from shared prefs
  Future<List<ServerConfig>> _loadConfigsMetadata() async {
    final jsonString = _prefs?.getString(_configsKey);
    if (jsonString == null) {
      return [];
    }
    
    // This is just metadata, need to load full configs from secure storage
    return await _loadConfigsSecure();
  }

  /// Set active config ID
  Future<void> setActiveConfigId(String? id) async {
    if (id == null) {
      await _prefs?.remove(_activeConfigKey);
    } else {
      await _prefs?.setString(_activeConfigKey, id);
    }
    debugPrint('[Storage] Active config set to: $id');
  }

  /// Get active config ID
  Future<String?> getActiveConfigId() async {
    return _prefs?.getString(_activeConfigKey);
  }

  /// Get active config
  Future<ServerConfig?> getActiveConfig() async {
    final id = await getActiveConfigId();
    if (id == null) return null;
    return await getConfigById(id);
  }

  /// Set auto-connect on app start
  Future<void> setAutoConnect(bool enabled) async {
    await _prefs?.setBool(_autoConnectKey, enabled);
    debugPrint('[Storage] Auto-connect: $enabled');
  }

  /// Get auto-connect setting
  Future<bool> getAutoConnect() async {
    return _prefs?.getBool(_autoConnectKey) ?? false;
  }

  /// Update config delay (ping result)
  Future<void> updateConfigDelay(String id, int delay) async {
    final configs = await getAllConfigs();
    final index = configs.indexWhere((c) => c.id == id);
    
    if (index >= 0) {
      configs[index] = configs[index].copyWith(
        lastDelay: delay,
        lastUsed: DateTime.now(),
      );
      await _saveConfigsSecure(configs);
      await _saveConfigsMetadata(configs);
    }
  }

  /// Clear all data
  Future<void> clearAll() async {
    await _secureStorage.deleteAll();
    await _prefs?.clear();
    debugPrint('[Storage] All data cleared');
  }
}
