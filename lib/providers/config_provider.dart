import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/server_config.dart';
import '../services/storage_service.dart';
import '../services/config_parser.dart';

/// Config list provider
final configListProvider = FutureProvider<List<ServerConfig>>((ref) async {
  final storage = ref.watch(storageServiceProvider);
  return await storage.getAllConfigs();
});

/// Active config provider
final activeConfigProvider = FutureProvider<ServerConfig?>((ref) async {
  final storage = ref.watch(storageServiceProvider);
  return await storage.getActiveConfig();
});

/// Auto-connect setting provider
final autoConnectProvider = FutureProvider<bool>((ref) async {
  final storage = ref.watch(storageServiceProvider);
  return await storage.getAutoConnect();
});

/// Config controller provider
final configControllerProvider = Provider<ConfigController>((ref) {
  return ConfigController(ref);
});

/// Storage service provider (singleton)
final storageServiceProvider = Provider<StorageService>((ref) {
  return StorageService();
});

/// Config controller class
class ConfigController {
  final Ref ref;
  
  ConfigController(this.ref);
  
  StorageService get _storage => ref.read(storageServiceProvider);

  /// Save a config
  Future<bool> saveConfig(ServerConfig config) async {
    final success = await _storage.saveConfig(config);
    
    if (success) {
      // Refresh config list
      ref.invalidate(configListProvider);
    }
    
    return success;
  }

  /// Delete a config
  Future<bool> deleteConfig(String id) async {
    final success = await _storage.deleteConfig(id);
    
    if (success) {
      // Refresh config list
      ref.invalidate(configListProvider);
      ref.invalidate(activeConfigProvider);
    }
    
    return success;
  }

  /// Set active config
  Future<void> setActiveConfig(String? id) async {
    await _storage.setActiveConfigId(id);
    ref.invalidate(activeConfigProvider);
  }

  /// Parse share link
  Future<ServerConfig?> parseShareLink(String link) async {
    return await ConfigParser.parseShareLink(link);
  }

  /// Validate config
  String? validateConfig(ServerConfig config) {
    return ConfigParser.validateConfig(config);
  }

  /// Get all configs
  Future<List<ServerConfig>> getAllConfigs() async {
    return await _storage.getAllConfigs();
  }

  /// Get config by ID
  Future<ServerConfig?> getConfigById(String id) async {
    return await _storage.getConfigById(id);
  }

  /// Set auto-connect
  Future<void> setAutoConnect(bool enabled) async {
    await _storage.setAutoConnect(enabled);
    ref.invalidate(autoConnectProvider);
  }

  /// Get auto-connect
  Future<bool> getAutoConnect() async {
    return await _storage.getAutoConnect();
  }

  /// Generate example configs
  ServerConfig generateExampleReality() {
    return ConfigParser.generateExampleReality();
  }

  ServerConfig generateExampleVmess() {
    return ConfigParser.generateExampleVmess();
  }

  /// Clear all configs
  Future<void> clearAll() async {
    await _storage.clearAll();
    ref.invalidate(configListProvider);
    ref.invalidate(activeConfigProvider);
  }
}
