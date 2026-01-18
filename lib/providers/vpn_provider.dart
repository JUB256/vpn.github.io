import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/connection_status.dart';
import '../models/server_config.dart';
import '../services/v2ray_service.dart';
import '../services/storage_service.dart';

/// V2Ray service provider
final v2rayServiceProvider = Provider<V2RayService>((ref) {
  return V2RayService();
});

/// Storage service provider
final storageServiceProvider = Provider<StorageService>((ref) {
  return StorageService();
});

/// Connection status stream provider
final connectionStatusProvider = StreamProvider<ConnectionStatus>((ref) {
  final v2ray = ref.watch(v2rayServiceProvider);
  return v2ray.statusStream;
});

/// Current connection status provider (synchronous)
final currentStatusProvider = Provider<ConnectionStatus>((ref) {
  final v2ray = ref.watch(v2rayServiceProvider);
  return v2ray.currentStatus;
});

/// VPN controller provider - handles connect/disconnect actions
final vpnControllerProvider = Provider<VpnController>((ref) {
  return VpnController(ref);
});

/// VPN controller class
class VpnController {
  final Ref ref;
  
  VpnController(this.ref);
  
  V2RayService get _v2ray => ref.read(v2rayServiceProvider);
  StorageService get _storage => ref.read(storageServiceProvider);

  /// Connect to a server
  Future<bool> connect(ServerConfig config) async {
    // Save as active config
    await _storage.setActiveConfigId(config.id);
    
    // Attempt connection
    final success = await _v2ray.connect(config);
    
    if (success) {
      // Update last used time
      await _storage.saveConfig(config.copyWith(
        lastUsed: DateTime.now(),
      ));
    }
    
    return success;
  }

  /// Disconnect
  Future<void> disconnect() async {
    await _v2ray.disconnect();
  }

  /// Toggle connection (connect if disconnected, disconnect if connected)
  Future<bool> toggle(ServerConfig config) async {
    final status = _v2ray.currentStatus;
    
    if (status.isConnected || status.isConnecting) {
      await disconnect();
      return false;
    } else {
      return await connect(config);
    }
  }

  /// Test server delay
  Future<int?> testDelay(ServerConfig config) async {
    final delay = await _v2ray.testDelay(config);
    
    if (delay != null) {
      // Save delay to config
      await _storage.updateConfigDelay(config.id, delay);
    }
    
    return delay;
  }

  /// Get logs
  Future<String> getLogs() async {
    return await _v2ray.getLogs();
  }

  /// Clear logs
  Future<void> clearLogs() async {
    await _v2ray.clearLogs();
  }

  /// Initialize V2Ray
  Future<bool> initialize() async {
    return await _v2ray.initialize();
  }

  /// Get core version
  Future<String> getCoreVersion() async {
    return await _v2ray.getCoreVersion();
  }
}
