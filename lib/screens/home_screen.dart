import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/vpn_provider.dart';
import '../providers/config_provider.dart';
import '../models/connection_status.dart';
import '../services/config_parser.dart';
import 'config_screen.dart';
import 'logs_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _checkAutoConnect();
  }

  /// Check if auto-connect is enabled
  Future<void> _checkAutoConnect() async {
    final autoConnect = await ref.read(configControllerProvider).getAutoConnect();
    
    if (autoConnect) {
      final activeConfig = await ref.read(activeConfigProvider.future);
      
      if (activeConfig != null) {
        // Auto-connect after a short delay
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) {
            _connect(activeConfig);
          }
        });
      }
    }
  }

  /// Connect to server
  Future<void> _connect(dynamic config) async {
    if (_isProcessing) return;
    
    setState(() => _isProcessing = true);
    
    try {
      final vpnController = ref.read(vpnControllerProvider);
      final success = await vpnController.connect(config);
      
      if (!success && mounted) {
        // Error is handled in status display
      }
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  /// Disconnect from server
  Future<void> _disconnect() async {
    if (_isProcessing) return;
    
    setState(() => _isProcessing = true);
    
    try {
      final vpnController = ref.read(vpnControllerProvider);
      await vpnController.disconnect();
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  /// Quick paste from clipboard
  Future<void> _quickPaste() async {
    if (_isProcessing) return;
    
    try {
      // Get clipboard data
      final clipboardData = await Clipboard.getData('text/plain');
      final link = clipboardData?.text?.trim();
      
      if (link == null || link.isEmpty) {
        _showSnackBar('Clipboard is empty', isError: true);
        return;
      }
      
      // Check if it's a share link
      if (!link.startsWith('vless://') && 
          !link.startsWith('vmess://') &&
          !link.startsWith('trojan://')) {
        _showSnackBar('Not a valid V2Ray share link', isError: true);
        return;
      }
      
      setState(() => _isProcessing = true);
      _showSnackBar('Parsing config...');
      
      // Parse the link
      final config = await ConfigParser.parseShareLink(link);
      
      if (config == null) {
        _showSnackBar('Failed to parse config', isError: true);
        setState(() => _isProcessing = false);
        return;
      }
      
      // Save config
      final configController = ref.read(configControllerProvider);
      await configController.saveConfig(config);
      
      // Invalidate providers to refresh UI
      ref.invalidate(configListProvider);
      ref.invalidate(activeConfigProvider);
      
      _showSnackBar('Config saved: ${config.remark}');
      
      // Ask if user wants to connect now
      if (mounted) {
        final connect = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Connect Now?'),
            content: Text('Connect to ${config.remark}?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Later'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Connect'),
              ),
            ],
          ),
        );
        
        if (connect == true) {
          await _connect(config);
        }
      }
      
    } catch (e) {
      _showSnackBar('Error: $e', isError: true);
    } finally {
      setState(() => _isProcessing = false);
    }
  }

  void _showSnackBar(String message, {bool isError = false}) {
    if (!mounted) return;
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : null,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final statusAsync = ref.watch(connectionStatusProvider);
    final activeConfigAsync = ref.watch(activeConfigProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('🇺🇬 UG Free Net'),
        centerTitle: true,
        actions: [
          // Logs button
          IconButton(
            icon: const Icon(Icons.article_outlined),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const LogsScreen(),
                ),
              );
            },
            tooltip: 'View Logs',
          ),
          
          // Settings/Info button
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () => _showInfoDialog(),
            tooltip: 'About',
          ),
        ],
      ),
      
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    // Status card
                    statusAsync.when(
                      data: (status) => _buildStatusCard(status),
                      loading: () => _buildLoadingCard(),
                      error: (_, __) => _buildErrorCard(),
                    ),
                    
                    const SizedBox(height: 24),
                    
                    // Active config info
                    activeConfigAsync.when(
                      data: (config) => config != null
                          ? _buildActiveConfigCard(config)
                          : _buildNoConfigCard(),
                      loading: () => const SizedBox.shrink(),
                      error: (_, __) => const SizedBox.shrink(),
                    ),
                    
                    const SizedBox(height: 24),
                    
                    // Quick paste button
                    _buildQuickPasteButton(),
                  ],
                ),
              ),
            ),
            
            // Bottom connection button
            activeConfigAsync.when(
              data: (config) => config != null
                  ? _buildConnectionButton(statusAsync, config)
                  : _buildNoConfigButton(),
              loading: () => const SizedBox.shrink(),
              error: (_, __) => const SizedBox.shrink(),
            ),
          ],
        ),
      ),
      
      // FAB for config management
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const ConfigScreen(),
            ),
          );
        },
        icon: const Icon(Icons.settings),
        label: const Text('Configs'),
      ),
    );
  }

  Widget _buildStatusCard(ConnectionStatus status) {
    Color statusColor;
    IconData statusIcon;
    
    if (status.isConnected) {
      statusColor = Colors.green;
      statusIcon = Icons.check_circle;
    } else if (status.isConnecting) {
      statusColor = Colors.orange;
      statusIcon = Icons.sync;
    } else {
      statusColor = Colors.grey;
      statusIcon = Icons.cancel;
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Status indicator
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  statusIcon,
                  color: statusColor,
                  size: 32,
                ),
                const SizedBox(width: 12),
                Text(
                  status.displayState,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: statusColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            
            if (status.isConnected) ...[
              const SizedBox(height: 24),
              
              // Speed indicators
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildMetric(
                    '↑ Upload',
                    status.uploadSpeedFormatted,
                    Icons.arrow_upward,
                    Colors.blue,
                  ),
                  _buildMetric(
                    '↓ Download',
                    status.downloadSpeedFormatted,
                    Icons.arrow_downward,
                    Colors.green,
                  ),
                ],
              ),
              
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 16),
              
              // Data usage
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildDataMetric(
                    'Uploaded',
                    status.totalUploadFormatted,
                    Icons.cloud_upload_outlined,
                  ),
                  _buildDataMetric(
                    'Downloaded',
                    status.totalDownloadFormatted,
                    Icons.cloud_download_outlined,
                  ),
                ],
              ),
              
              const SizedBox(height: 16),
              
              // Duration
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.access_time, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'Duration: ${status.durationFormatted}',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ],
              ),
            ],
            
            // Error message
            if (status.hasError) ...[
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red.withOpacity(0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.error_outline, color: Colors.red, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          'Error',
                          style: TextStyle(
                            color: Colors.red,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      status.errorMessage!,
                      style: const TextStyle(fontSize: 13),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildMetric(String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildDataMetric(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, size: 20),
        const SizedBox(height: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildLoadingCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(
              'Initializing...',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Icon(Icons.error_outline, color: Colors.red, size: 48),
            const SizedBox(height: 16),
            Text(
              'Status Error',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: Colors.red,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActiveConfigCard(config) {
    return Card(
      child: ListTile(
        leading: Icon(
          config.isReality ? Icons.shield : Icons.vpn_key,
          color: Colors.blue,
        ),
        title: Text(config.remark),
        subtitle: Text(
          '${config.protocol.toUpperCase()} • ${config.security} • '
          '${config.address}:${config.port}',
          style: const TextStyle(fontSize: 12),
        ),
        trailing: IconButton(
          icon: const Icon(Icons.edit),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ConfigScreen(editConfig: config),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildNoConfigCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Icon(Icons.info_outline, size: 48, color: Colors.orange),
            const SizedBox(height: 12),
            Text(
              'No Active Config',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'Tap "Configs" below to add a server',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickPasteButton() {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: _isProcessing ? null : _quickPaste,
        icon: const Icon(Icons.content_paste),
        label: const Text('Quick Paste Config'),
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
    );
  }

  Widget _buildConnectionButton(AsyncValue statusAsync, config) {
    return statusAsync.when(
      data: (status) {
        final isConnected = status.isConnected;
        final isConnecting = status.isConnecting;
        
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          child: FilledButton.icon(
            onPressed: _isProcessing || isConnecting
                ? null
                : () => isConnected ? _disconnect() : _connect(config),
            icon: Icon(
              isConnected ? Icons.stop : Icons.play_arrow,
              size: 32,
            ),
            label: Text(
              isConnecting
                  ? 'CONNECTING...'
                  : isConnected
                      ? 'DISCONNECT'
                      : 'CONNECT',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 24),
              backgroundColor: isConnected
                  ? Colors.red
                  : isConnecting
                      ? Colors.orange
                      : Colors.green,
            ),
          ),
        );
      },
      loading: () => Container(
        padding: const EdgeInsets.all(16),
        child: const CircularProgressIndicator(),
      ),
      error: (_, __) => const SizedBox.shrink(),
    );
  }

  Widget _buildNoConfigButton() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      child: FilledButton.icon(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const ConfigScreen(),
            ),
          );
        },
        icon: const Icon(Icons.add, size: 32),
        label: const Text(
          'ADD CONFIG',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 24),
        ),
      ),
    );
  }

  void _showInfoDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('🇺🇬 UG Free Net'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Modern V2Ray/VLESS/REALITY client for Uganda free internet tricks.',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              const Text('⚠️ Important Warnings:'),
              const SizedBox(height: 8),
              const Text(
                '• Configs die in days/weeks - get fresh ones daily\n'
                '• No guarantee of unlimited data\n'
                '• Violates ISP Terms of Service\n'
                '• For educational testing only\n'
                '• Test on zero-balance SIM first',
                style: TextStyle(fontSize: 13),
              ),
              const SizedBox(height: 16),
              const Text('📱 Get Fresh Configs:'),
              const SizedBox(height: 8),
              const Text(
                '• Search Telegram: "Uganda Free Internet 2026"\n'
                '• Search Telegram: "MTN UG VLESS REALITY"\n'
                '• Facebook groups: "UG Free Net Tricks"\n'
                '• Update configs daily for best results',
                style: TextStyle(fontSize: 13),
              ),
              const SizedBox(height: 16),
              FutureBuilder<String>(
                future: ref.read(vpnControllerProvider).getCoreVersion(),
                builder: (context, snapshot) {
                  return Text(
                    'V2Ray Core: ${snapshot.data ?? "Loading..."}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontStyle: FontStyle.italic,
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
