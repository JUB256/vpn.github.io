import 'package:json_annotation/json_annotation.dart';

part 'server_config.g.dart';

/// Server configuration model supporting VLESS, VMess, and REALITY
@JsonSerializable()
class ServerConfig {
  final String id; // Unique ID for this config
  final String remark; // Display name
  final String protocol; // vless, vmess, trojan
  final String address; // Server address/IP
  final int port;
  final String uuid; // User ID
  
  // Security settings
  final String security; // reality, tls, none
  final String? sni; // Server Name Indication (bug host for MTN/Airtel)
  final String? fp; // uTLS fingerprint: chrome, firefox, safari, random
  
  // REALITY specific (Xray 1.8+)
  final String? publicKey; // pbk - REALITY public key
  final String? shortId; // sid - REALITY short ID
  final String? spiderX; // spx - REALITY spider X path
  
  // TLS/WS settings
  final String? path; // WebSocket path
  final String? host; // WebSocket host header
  
  // Flow control
  final String? flow; // xtls-rprx-vision, xtls-rprx-vision-udp443
  
  // Advanced
  final bool allowInsecure; // Skip cert verification
  final String? alpn; // ALPN protocols: h2,http/1.1
  
  // Connection tracking
  final DateTime createdAt;
  final DateTime? lastUsed;
  final int? lastDelay; // Ping in ms

  ServerConfig({
    required this.id,
    required this.remark,
    required this.protocol,
    required this.address,
    required this.port,
    required this.uuid,
    this.security = 'none',
    this.sni,
    this.fp,
    this.publicKey,
    this.shortId,
    this.spiderX,
    this.path,
    this.host,
    this.flow,
    this.allowInsecure = false,
    this.alpn,
    required this.createdAt,
    this.lastUsed,
    this.lastDelay,
  });

  /// Check if this is a REALITY config
  bool get isReality => security == 'reality';
  
  /// Check if this is TLS
  bool get isTls => security == 'tls';
  
  /// Check if this is VMess
  bool get isVmess => protocol == 'vmess';
  
  /// Check if this is VLESS
  bool get isVless => protocol == 'vless';

  /// Generate full V2Ray JSON config
  Map<String, dynamic> toV2RayConfig() {
    // Build outbound based on protocol
    final outbound = {
      'protocol': protocol,
      'settings': {
        'vnext': [
          {
            'address': address,
            'port': port,
            'users': [
              {
                'id': uuid,
                'encryption': protocol == 'vless' ? 'none' : 'auto',
                if (flow != null && flow!.isNotEmpty) 'flow': flow,
              }
            ]
          }
        ]
      },
      'streamSettings': _buildStreamSettings(),
    };

    // Full V2Ray config
    return {
      'log': {
        'loglevel': 'warning', // debug, info, warning, error, none
      },
      'inbounds': [
        {
          'tag': 'socks-in',
          'protocol': 'socks',
          'listen': '127.0.0.1',
          'port': 10808,
          'settings': {
            'auth': 'noauth',
            'udp': true,
            'ip': '127.0.0.1'
          }
        },
        {
          'tag': 'http-in',
          'protocol': 'http',
          'listen': '127.0.0.1',
          'port': 10809,
        }
      ],
      'outbounds': [
        outbound,
        {
          'protocol': 'freedom',
          'tag': 'direct',
        }
      ],
      'dns': {
        'servers': [
          '1.1.1.1',
          '8.8.8.8',
        ]
      },
      'routing': {
        'domainStrategy': 'AsIs',
        'rules': [
          {
            'type': 'field',
            'ip': ['geoip:private'],
            'outboundTag': 'direct'
          }
        ]
      }
    };
  }

  /// Build streamSettings based on security type
  Map<String, dynamic> _buildStreamSettings() {
    final settings = <String, dynamic>{
      'network': 'tcp', // Default to TCP, can be ws, grpc, etc.
    };

    // WebSocket settings
    if (path != null || host != null) {
      settings['network'] = 'ws';
      settings['wsSettings'] = {
        if (path != null) 'path': path,
        if (host != null) 'headers': {'Host': host},
      };
    }

    // Security layer
    if (isReality) {
      settings['security'] = 'reality';
      settings['realitySettings'] = {
        'serverName': sni ?? address,
        'fingerprint': fp ?? 'chrome',
        if (publicKey != null) 'publicKey': publicKey,
        if (shortId != null) 'shortId': shortId,
        if (spiderX != null) 'spiderX': spiderX,
      };
    } else if (isTls) {
      settings['security'] = 'tls';
      settings['tlsSettings'] = {
        'serverName': sni ?? address,
        'fingerprint': fp ?? 'chrome',
        'allowInsecure': allowInsecure,
        if (alpn != null) 'alpn': alpn!.split(','),
      };
    } else {
      settings['security'] = 'none';
    }

    return settings;
  }

  /// Copy with updated fields
  ServerConfig copyWith({
    String? id,
    String? remark,
    String? protocol,
    String? address,
    int? port,
    String? uuid,
    String? security,
    String? sni,
    String? fp,
    String? publicKey,
    String? shortId,
    String? spiderX,
    String? path,
    String? host,
    String? flow,
    bool? allowInsecure,
    String? alpn,
    DateTime? createdAt,
    DateTime? lastUsed,
    int? lastDelay,
  }) {
    return ServerConfig(
      id: id ?? this.id,
      remark: remark ?? this.remark,
      protocol: protocol ?? this.protocol,
      address: address ?? this.address,
      port: port ?? this.port,
      uuid: uuid ?? this.uuid,
      security: security ?? this.security,
      sni: sni ?? this.sni,
      fp: fp ?? this.fp,
      publicKey: publicKey ?? this.publicKey,
      shortId: shortId ?? this.shortId,
      spiderX: spiderX ?? this.spiderX,
      path: path ?? this.path,
      host: host ?? this.host,
      flow: flow ?? this.flow,
      allowInsecure: allowInsecure ?? this.allowInsecure,
      alpn: alpn ?? this.alpn,
      createdAt: createdAt ?? this.createdAt,
      lastUsed: lastUsed ?? this.lastUsed,
      lastDelay: lastDelay ?? this.lastDelay,
    );
  }

  factory ServerConfig.fromJson(Map<String, dynamic> json) =>
      _$ServerConfigFromJson(json);
  Map<String, dynamic> toJson() => _$ServerConfigToJson(this);
}
