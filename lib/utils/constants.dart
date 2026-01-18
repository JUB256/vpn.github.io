/// App-wide constants and configuration
class AppConstants {
  // App Info
  static const String appName = 'UG Free Net';
  static const String appVersion = '1.0.0';
  static const String appDescription = 
      'Modern V2Ray/VLESS/REALITY client for Uganda';

  // VPN Settings
  static const int defaultPort = 443;
  static const String defaultSecurity = 'reality';
  static const String defaultProtocol = 'vless';
  static const String defaultFingerprint = 'chrome';
  static const String defaultFlow = 'xtls-rprx-vision';
  static const String defaultSpiderX = '/';

  // Connection Timeouts
  static const Duration connectionTimeout = Duration(seconds: 30);
  static const Duration delayTestTimeout = Duration(seconds: 10);
  static const Duration logsRefreshInterval = Duration(seconds: 2);

  // Network Quality Thresholds (ms)
  static const int excellentDelay = 300;
  static const int goodDelay = 800;
  static const int poorDelay = 1500;

  // Uganda-specific SNI/Bug Hosts
  static const List<String> mtnUgandaSNIs = [
    'mtn.co.ug',
    'www.mtn.co.ug',
    'cdn.mtn.co.ug',
    'api.mtn.co.ug',
    'm.mtn.co.ug',
  ];

  static const List<String> airtelUgandaSNIs = [
    'airtel.ug',
    'www.airtel.ug',
    'api.airtel.ug',
    'my.airtel.ug',
  ];

  static const List<String> commonCDNSNIs = [
    'cloudflare.com',
    'www.cloudflare.com',
    'one.one.one.one',
    '1.1.1.1',
  ];

  static const List<String> fallbackSNIs = [
    'facebook.com',
    'www.facebook.com',
    'google.com',
    'www.google.com',
  ];

  // All bug hosts combined
  static const List<String> allBugHosts = [
    ...mtnUgandaSNIs,
    ...airtelUgandaSNIs,
    ...commonCDNSNIs,
    ...fallbackSNIs,
  ];

  // Fingerprint Options
  static const List<String> fingerprintOptions = [
    'chrome',
    'firefox',
    'safari',
    'ios',
    'android',
    'edge',
    'random',
  ];

  // Flow Options (XTLS)
  static const List<String> flowOptions = [
    '',
    'xtls-rprx-vision',
    'xtls-rprx-vision-udp443',
  ];

  // Protocol Options
  static const List<String> protocolOptions = [
    'vless',
    'vmess',
    'trojan',
  ];

  // Security Options
  static const List<String> securityOptions = [
    'reality',
    'tls',
    'none',
  ];

  // Help URLs
  static const String telegramSearchUrl = 
      'https://t.me/s/telegram?q=Uganda+Free+Internet+2026';
  static const String githubRepoUrl = 
      'https://github.com/your-username/ug-free-net';
  static const String documentationUrl = 
      'https://github.com/your-username/ug-free-net#readme';

  // Error Messages
  static const String noConfigError = 
      'No active config. Please add a server first.';
  static const String permissionDeniedError = 
      'VPN permission denied. Please allow VPN access in settings.';
  static const String connectionFailedError = 
      'Connection failed. Check logs for details.';
  static const String invalidConfigError = 
      'Invalid configuration. Please check your settings.';
  static const String serverDeadError = 
      'Server is not responding. Try a different config.';

  // Success Messages
  static const String connectionSuccessMessage = 
      'Connected successfully!';
  static const String configSavedMessage = 
      'Configuration saved';
  static const String configDeletedMessage = 
      'Configuration deleted';

  // Warning Messages
  static const String configDeadWarning = 
      '⚠️ Configs die quickly! Get fresh ones daily from Telegram.';
  static const String tosViolationWarning = 
      '⚠️ This violates ISP Terms of Service. Use at your own risk.';
  static const String noGuaranteeWarning = 
      '⚠️ No guarantee of unlimited data. Test on zero-balance SIM first.';

  // Notification Settings
  static const String notificationChannelId = 'ug_free_net_vpn';
  static const String notificationChannelName = 'VPN Connection';
  static const String notificationChannelDescription = 
      'Shows VPN connection status';
  static const String notificationTitle = 'UG Free Net';
  static const String notificationConnectedText = 'VPN Connected';
  static const String notificationConnectingText = 'Connecting...';
  static const String notificationDisconnectedText = 'VPN Disconnected';

  // Storage Keys
  static const String savedConfigsKey = 'saved_configs';
  static const String activeConfigKey = 'active_config_id';
  static const String autoConnectKey = 'auto_connect_enabled';
  static const String themeKey = 'app_theme';
  static const String lastUpdateCheckKey = 'last_update_check';

  // Validation Regex
  static final RegExp uuidRegex = RegExp(
    r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
    caseSensitive: false,
  );
  static final RegExp ipv4Regex = RegExp(
    r'^((25[0-5]|(2[0-4]|1\d|[1-9]|)\d)\.?\b){4}$',
  );
  static final RegExp domainRegex = RegExp(
    r'^([a-z0-9]+(-[a-z0-9]+)*\.)+[a-z]{2,}$',
    caseSensitive: false,
  );

  // Uganda Network Info
  static const Map<String, Map<String, dynamic>> ugandaNetworks = {
    'MTN': {
      'name': 'MTN Uganda',
      'recommended_protocol': 'vless',
      'recommended_security': 'reality',
      'common_ports': [443, 8443],
      'status': 'Actively patching - configs die fast',
      'tips': 'Use REALITY with Chrome fingerprint',
    },
    'Airtel': {
      'name': 'Airtel Uganda',
      'recommended_protocol': 'vmess',
      'recommended_security': 'tls',
      'common_ports': [443, 80, 8080],
      'status': 'Less aggressive - configs last longer',
      'tips': 'WebSocket paths work well',
    },
  };
}
