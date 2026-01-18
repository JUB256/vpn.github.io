import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_v2ray_client/flutter_v2ray.dart';
import 'package:uuid/uuid.dart';
import '../models/server_config.dart';

/// Parse vless:// and vmess:// share links into ServerConfig
class ConfigParser {
  static const _uuid = Uuid();

  /// Parse share link using flutter_v2ray_client parser
  static Future<ServerConfig?> parseShareLink(String link) async {
    try {
      debugPrint('[Parser] Parsing link: ${link.substring(0, 20)}...');
      
      // Use flutter_v2ray_client's built-in parser
      final v2rayURL = V2ray.parseFromURL(link.trim());
      
      // Extract config details
      final fullConfig = jsonDecode(v2rayURL.getFullConfiguration());
      final outbounds = fullConfig['outbounds'] as List;
      
      if (outbounds.isEmpty) {
        debugPrint('[Parser] No outbounds found in config');
        return null;
      }

      final outbound = outbounds[0] as Map<String, dynamic>;
      final protocol = outbound['protocol'] as String;
      final settings = outbound['settings'] as Map<String, dynamic>;
      final vnext = (settings['vnext'] as List)[0] as Map<String, dynamic>;
      final user = (vnext['users'] as List)[0] as Map<String, dynamic>;
      final streamSettings = outbound['streamSettings'] as Map<String, dynamic>;

      // Extract basic info
      final address = vnext['address'] as String;
      final port = vnext['port'] as int;
      final uuid = user['id'] as String;
      final flow = user['flow'] as String?;

      // Extract security settings
      final security = streamSettings['security'] as String? ?? 'none';
      String? sni;
      String? fp;
      String? publicKey;
      String? shortId;
      String? spiderX;
      
      if (security == 'reality') {
        final realitySettings = streamSettings['realitySettings'] as Map<String, dynamic>?;
        if (realitySettings != null) {
          sni = realitySettings['serverName'] as String?;
          fp = realitySettings['fingerprint'] as String?;
          publicKey = realitySettings['publicKey'] as String?;
          shortId = realitySettings['shortId'] as String?;
          spiderX = realitySettings['spiderX'] as String?;
        }
      } else if (security == 'tls') {
        final tlsSettings = streamSettings['tlsSettings'] as Map<String, dynamic>?;
        if (tlsSettings != null) {
          sni = tlsSettings['serverName'] as String?;
          fp = tlsSettings['fingerprint'] as String?;
        }
      }

      // Extract WebSocket settings
      String? path;
      String? host;
      final network = streamSettings['network'] as String?;
      if (network == 'ws') {
        final wsSettings = streamSettings['wsSettings'] as Map<String, dynamic>?;
        if (wsSettings != null) {
          path = wsSettings['path'] as String?;
          final headers = wsSettings['headers'] as Map<String, dynamic>?;
          host = headers?['Host'] as String?;
        }
      }

      return ServerConfig(
        id: _uuid.v4(),
        remark: v2rayURL.remark,
        protocol: protocol,
        address: address,
        port: port,
        uuid: uuid,
        security: security,
        sni: sni,
        fp: fp,
        publicKey: publicKey,
        shortId: shortId,
        spiderX: spiderX,
        path: path,
        host: host,
        flow: flow,
        createdAt: DateTime.now(),
      );
      
    } catch (e, stack) {
      debugPrint('[Parser] Parse failed: $e');
      debugPrint('[Parser] Stack: $stack');
      return null;
    }
  }

  /// Validate server config
  static String? validateConfig(ServerConfig config) {
    if (config.address.isEmpty) {
      return 'Server address is required';
    }
    
    if (config.port < 1 || config.port > 65535) {
      return 'Invalid port (must be 1-65535)';
    }
    
    if (config.uuid.isEmpty) {
      return 'UUID is required';
    }
    
    // Validate UUID format (basic check)
    if (!RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$')
        .hasMatch(config.uuid)) {
      return 'Invalid UUID format';
    }
    
    // REALITY specific validation
    if (config.security == 'reality') {
      if (config.publicKey == null || config.publicKey!.isEmpty) {
        return 'REALITY requires public key (pbk)';
      }
      
      if (config.sni == null || config.sni!.isEmpty) {
        return 'REALITY requires SNI/serverName';
      }
    }
    
    return null; // Valid
  }

  /// Generate example VLESS + REALITY config for Uganda
  static ServerConfig generateExampleReality() {
    return ServerConfig(
      id: _uuid.v4(),
      remark: 'UG MTN REALITY Example',
      protocol: 'vless',
      address: 'your-server.com', // User must replace
      port: 443,
      uuid: _uuid.v4(),
      security: 'reality',
      sni: 'mtn.co.ug', // MTN bug host
      fp: 'chrome',
      publicKey: 'YOUR_PUBLIC_KEY_HERE', // User must get from server
      shortId: '0123456789abcdef', // User must get from server
      spiderX: '/',
      flow: 'xtls-rprx-vision',
      createdAt: DateTime.now(),
    );
  }

  /// Generate example VMess + WS + TLS config
  static ServerConfig generateExampleVmess() {
    return ServerConfig(
      id: _uuid.v4(),
      remark: 'UG Airtel VMess Example',
      protocol: 'vmess',
      address: 'your-server.com',
      port: 443,
      uuid: _uuid.v4(),
      security: 'tls',
      sni: 'airtel.ug', // Airtel bug host
      fp: 'firefox',
      path: '/websocket',
      host: 'airtel.ug',
      allowInsecure: false,
      createdAt: DateTime.now(),
    );
  }

  /// Common Uganda SNI/bug hosts (for quick selection)
  static const ugandaBugHosts = [
    // MTN Uganda
    'mtn.co.ug',
    'www.mtn.co.ug',
    'cdn.mtn.co.ug',
    'api.mtn.co.ug',
    
    // Airtel Uganda
    'airtel.ug',
    'www.airtel.ug',
    'api.airtel.ug',
    
    // Common CDNs that might work
    'cloudflare.com',
    'www.cloudflare.com',
    'one.one.one.one',
    
    // Other possibilities
    'facebook.com',
    'www.facebook.com',
    'google.com',
  ];
}
