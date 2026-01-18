import 'package:flutter_v2ray_client/flutter_v2ray.dart';

/// Connection status with real-time metrics
class ConnectionStatus {
  final V2RayConnectionState state;
  final String displayState;
  final int uploadSpeed; // bytes/s
  final int downloadSpeed; // bytes/s
  final int totalUpload; // bytes
  final int totalDownload; // bytes
  final Duration duration;
  final String? errorMessage;

  ConnectionStatus({
    this.state = V2RayConnectionState.disconnected,
    this.displayState = 'Disconnected',
    this.uploadSpeed = 0,
    this.downloadSpeed = 0,
    this.totalUpload = 0,
    this.totalDownload = 0,
    this.duration = Duration.zero,
    this.errorMessage,
  });

  bool get isConnected => state == V2RayConnectionState.connected;
  bool get isConnecting => state == V2RayConnectionState.connecting;
  bool get isDisconnected => state == V2RayConnectionState.disconnected;
  bool get hasError => errorMessage != null;

  /// Format speed for display
  String get uploadSpeedFormatted => _formatSpeed(uploadSpeed);
  String get downloadSpeedFormatted => _formatSpeed(downloadSpeed);
  
  /// Format total data for display
  String get totalUploadFormatted => _formatBytes(totalUpload);
  String get totalDownloadFormatted => _formatBytes(totalDownload);
  
  /// Format duration
  String get durationFormatted {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);
    
    if (hours > 0) {
      return '${hours}h ${minutes}m ${seconds}s';
    } else if (minutes > 0) {
      return '${minutes}m ${seconds}s';
    } else {
      return '${seconds}s';
    }
  }

  String _formatSpeed(int bytesPerSecond) {
    if (bytesPerSecond < 1024) {
      return '$bytesPerSecond B/s';
    } else if (bytesPerSecond < 1024 * 1024) {
      return '${(bytesPerSecond / 1024).toStringAsFixed(1)} KB/s';
    } else {
      return '${(bytesPerSecond / (1024 * 1024)).toStringAsFixed(2)} MB/s';
    }
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024) {
      return '$bytes B';
    } else if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    } else if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
    } else {
      return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
    }
  }

  ConnectionStatus copyWith({
    V2RayConnectionState? state,
    String? displayState,
    int? uploadSpeed,
    int? downloadSpeed,
    int? totalUpload,
    int? totalDownload,
    Duration? duration,
    String? errorMessage,
  }) {
    return ConnectionStatus(
      state: state ?? this.state,
      displayState: displayState ?? this.displayState,
      uploadSpeed: uploadSpeed ?? this.uploadSpeed,
      downloadSpeed: downloadSpeed ?? this.downloadSpeed,
      totalUpload: totalUpload ?? this.totalUpload,
      totalDownload: totalDownload ?? this.totalDownload,
      duration: duration ?? this.duration,
      errorMessage: errorMessage,
    );
  }

  /// Create from V2RayStatus
  factory ConnectionStatus.fromV2RayStatus(V2RayStatus status) {
    return ConnectionStatus(
      state: status.state,
      displayState: _mapStateToDisplay(status.state),
      uploadSpeed: status.uploadSpeed,
      downloadSpeed: status.downloadSpeed,
      totalUpload: status.upload,
      totalDownload: status.download,
      duration: status.duration,
    );
  }

  static String _mapStateToDisplay(V2RayConnectionState state) {
    switch (state) {
      case V2RayConnectionState.connected:
        return 'Connected';
      case V2RayConnectionState.connecting:
        return 'Connecting...';
      case V2RayConnectionState.disconnected:
        return 'Disconnected';
      default:
        return 'Unknown';
    }
  }
}
