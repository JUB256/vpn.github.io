import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_v2ray_client/flutter_v2ray.dart';
import '../models/server_config.dart';
import '../models/connection_status.dart';

/// V2Ray service wrapper - handles all V2Ray core interactions
class V2RayService {
  static final V2RayService _instance = V2RayService._internal();
  factory V2RayService() => _instance;
  V2RayService._internal();

  V2ray? _v2ray;
  bool _isInitialized = false;
  
  // Status stream controller
  final _statusController = StreamController<ConnectionStatus>.broadcast();
  Stream<ConnectionStatus> get statusStream => _statusController.stream;
  
  // Current status
  ConnectionStatus _currentStatus = ConnectionStatus();
  ConnectionStatus get currentStatus => _currentStatus;
  
  // Connection tracking
  DateTime? _connectionStartTime;
  Timer? _durationTimer;

  /// Initialize V2Ray core with notification setup
  Future<bool> initialize() async {
    if (_isInitialized) {
      debugPrint('[V2Ray] Already initialized');
      return true;
    }

    try {
      debugPrint('[V2Ray] Initializing...');
      
      // Create V2ray instance with status callback
      _v2ray = V2ray(
        onStatusChanged: _handleStatusChanged,
      );

      // Initialize with notification icon
      await _v2ray!.initialize(
        notificationIconResourceType: 'mipmap',
        notificationIconResourceName: 'ic_launcher',
      );

      _isInitialized = true;
      debugPrint('[V2Ray] Initialized successfully');
      debugPrint('[V2Ray] Core version: ${await _v2ray!.getCoreVersion()}');
      
      return true;
    } catch (e, stack) {
      debugPrint('[V2Ray] Initialization failed: $e');
      debugPrint('[V2Ray] Stack: $stack');
      _updateStatus(ConnectionStatus(
        errorMessage: 'Initialization failed: $e',
      ));
      return false;
    }
  }

  /// Handle V2Ray status changes
  void _handleStatusChanged(V2RayStatus status) {
    debugPrint('[V2Ray] Status changed: ${status.state} | '
        '↑${status.uploadSpeed} ↓${status.downloadSpeed} | '
        'Duration: ${status.duration.inSeconds}s');

    // Update connection status
    final newStatus = ConnectionStatus.fromV2RayStatus(status);
    _updateStatus(newStatus);

    // Update connection duration
    if (status.state == V2RayConnectionState.connected && 
        _connectionStartTime != null) {
      _startDurationTimer();
    } else if (status.state == V2RayConnectionState.disconnected) {
      _stopDurationTimer();
      _connectionStartTime = null;
    }
  }

  /// Start connection with server config
  Future<bool> connect(ServerConfig config) async {
    if (!_isInitialized) {
      debugPrint('[V2Ray] Not initialized, initializing now...');
      final initialized = await initialize();
      if (!initialized) {
        _updateStatus(ConnectionStatus(
          errorMessage: 'Failed to initialize V2Ray',
        ));
        return false;
      }
    }

    try {
      debugPrint('[V2Ray] Requesting VPN permission...');
      final hasPermission = await _v2ray!.requestPermission();
      
      if (!hasPermission) {
        debugPrint('[V2Ray] VPN permission denied');
        _updateStatus(ConnectionStatus(
          errorMessage: 'VPN permission denied. Please allow VPN access.',
        ));
        return false;
      }

      debugPrint('[V2Ray] Permission granted, starting connection...');
      debugPrint('[V2Ray] Config: ${config.remark}');
      debugPrint('[V2Ray] Server: ${config.address}:${config.port}');
      debugPrint('[V2Ray] Protocol: ${config.protocol} | Security: ${config.security}');

      // Update status to connecting
      _updateStatus(ConnectionStatus(
        state: V2RayConnectionState.connecting,
        displayState: 'Connecting...',
      ));

      // Generate V2Ray JSON config
      final v2rayConfig = config.toV2RayConfig();
      final configJson = jsonEncode(v2rayConfig);
      
      // Log config for debugging (without sensitive data)
      debugPrint('[V2Ray] Config generated (${configJson.length} chars)');

      // Start V2Ray in VPN mode
      _connectionStartTime = DateTime.now();
      
      await _v2ray!.startV2Ray(
        remark: config.remark,
        config: configJson,
        proxyOnly: false, // VPN mode (full tunnel)
        blockedApps: null, // Don't block any apps
        bypassSubnets: null, // Don't bypass any subnets
        notificationDisconnectButtonName: 'DISCONNECT',
      );

      debugPrint('[V2Ray] Connection started successfully');
      return true;
      
    } catch (e, stack) {
      debugPrint('[V2Ray] Connection failed: $e');
      debugPrint('[V2Ray] Stack: $stack');
      
      // Parse error message for user-friendly display
      final errorMsg = _parseError(e.toString());
      
      _updateStatus(ConnectionStatus(
        state: V2RayConnectionState.disconnected,
        displayState: 'Disconnected',
        errorMessage: errorMsg,
      ));
      
      return false;
    }
  }

  /// Disconnect from V2Ray
  Future<void> disconnect() async {
    if (!_isInitialized || _v2ray == null) {
      debugPrint('[V2Ray] Not initialized or already disconnected');
      return;
    }

    try {
      debugPrint('[V2Ray] Disconnecting...');
      await _v2ray!.stopV2Ray();
      
      _stopDurationTimer();
      _connectionStartTime = null;
      
      _updateStatus(ConnectionStatus(
        state: V2RayConnectionState.disconnected,
        displayState: 'Disconnected',
      ));
      
      debugPrint('[V2Ray] Disconnected successfully');
    } catch (e) {
      debugPrint('[V2Ray] Disconnect error: $e');
      // Still update status to disconnected
      _updateStatus(ConnectionStatus(
        state: V2RayConnectionState.disconnected,
        displayState: 'Disconnected',
      ));
    }
  }

  /// Test server delay (ping)
  Future<int?> testDelay(ServerConfig config) async {
    if (!_isInitialized) {
      await initialize();
    }

    try {
      debugPrint('[V2Ray] Testing delay for ${config.remark}...');
      
      final v2rayConfig = config.toV2RayConfig();
      final configJson = jsonEncode(v2rayConfig);
      
      final delay = await _v2ray!.getServerDelay(
        config: configJson,
        timeout: const Duration(seconds: 10),
      );
      
      debugPrint('[V2Ray] Delay: ${delay}ms');
      return delay;
      
    } catch (e) {
      debugPrint('[V2Ray] Delay test failed: $e');
      return null;
    }
  }

  /// Get V2Ray logs
  Future<String> getLogs() async {
    if (!_isInitialized) {
      return 'V2Ray not initialized';
    }

    try {
      final logs = await _v2ray!.getLogs();
      return logs;
    } catch (e) {
      debugPrint('[V2Ray] Failed to get logs: $e');
      return 'Failed to get logs: $e';
    }
  }

  /// Clear V2Ray logs
  Future<void> clearLogs() async {
    if (!_isInitialized) return;

    try {
      await _v2ray!.clearLogs();
      debugPrint('[V2Ray] Logs cleared');
    } catch (e) {
      debugPrint('[V2Ray] Failed to clear logs: $e');
    }
  }

  /// Get V2Ray core version
  Future<String> getCoreVersion() async {
    if (!_isInitialized) {
      await initialize();
    }
    
    try {
      return await _v2ray!.getCoreVersion();
    } catch (e) {
      return 'Unknown';
    }
  }

  /// Parse error messages for user-friendly display
  String _parseError(String error) {
    // Common V2Ray errors and user-friendly messages
    if (error.contains('handshake') || error.contains('TLS')) {
      return '❌ Handshake failed\n\n'
             '💡 Try:\n'
             '• Update SNI/bug host\n'
             '• Change fingerprint (fp)\n'
             '• Check REALITY public key';
    } else if (error.contains('timeout') || error.contains('deadline')) {
      return '❌ Connection timeout\n\n'
             '💡 Server might be dead or blocked\n'
             '• Try another config\n'
             '• Check if you have internet';
    } else if (error.contains('refused') || error.contains('unreachable')) {
      return '❌ Connection refused\n\n'
             '💡 Server is not reachable\n'
             '• Config is probably dead\n'
             '• Get fresh configs from Telegram';
    } else if (error.contains('permission')) {
      return '❌ VPN permission denied\n\n'
             '💡 Allow VPN access in settings';
    } else if (error.contains('config') || error.contains('json')) {
      return '❌ Invalid configuration\n\n'
             '💡 Check your config parameters';
    } else {
      return '❌ Connection failed\n\n$error';
    }
  }

  /// Start duration timer
  void _startDurationTimer() {
    _durationTimer?.cancel();
    _durationTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_connectionStartTime != null) {
        final duration = DateTime.now().difference(_connectionStartTime!);
        _updateStatus(_currentStatus.copyWith(duration: duration));
      }
    });
  }

  /// Stop duration timer
  void _stopDurationTimer() {
    _durationTimer?.cancel();
    _durationTimer = null;
  }

  /// Update status and notify listeners
  void _updateStatus(ConnectionStatus status) {
    _currentStatus = status;
    _statusController.add(status);
  }

  /// Cleanup
  void dispose() {
    _durationTimer?.cancel();
    _statusController.close();
  }
}
