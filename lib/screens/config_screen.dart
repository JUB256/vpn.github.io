import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../models/server_config.dart';
import '../providers/config_provider.dart';
import '../providers/vpn_provider.dart';
import '../services/config_parser.dart';

class ConfigScreen extends ConsumerStatefulWidget {
  final ServerConfig? editConfig;
  
  const ConfigScreen({super.key, this.editConfig});

  @override
  ConsumerState<ConfigScreen> createState() => _ConfigScreenState();
}

class _ConfigScreenState extends ConsumerState<ConfigScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  
  // Form controllers
  final _remarkController = TextEditingController();
  final _addressController = TextEditingController();
  final _portController = TextEditingController();
  final _uuidController = TextEditingController();
  final _sniController = TextEditingController();
  final _publicKeyController = TextEditingController();
  final _shortIdController = TextEditingController();
  final _spiderXController = TextEditingController();
  final _pathController = TextEditingController();
  final _hostController = TextEditingController();
  final _flowController = TextEditingController();
  final _fpController = TextEditingController();
  
  String _protocol = 'vless';
  String _security = 'reality';
  bool _allowInsecure = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    
    // Pre-fill if editing
    if (widget.editConfig != null) {
      _loadConfig(widget.editConfig!);
    } else {
      // Default values
      _portController.text = '443';
      _fpController.text = 'chrome';
      _spiderXController.text = '/';
    }
  }

  void _loadConfig(ServerConfig config) {
    _remarkController.text = config.remark;
    _addressController.text = config.address;
    _portController.text = config.port.toString();
    _uuidController.text = config.uuid;
    _sniController.text = config.sni ?? '';
    _publicKeyController.text = config.publicKey ?? '';
    _shortIdController.text = config.shortId ?? '';
    _spiderXController.text = config.spiderX ?? '/';
    _pathController.text = config.path ?? '';
    _hostController.text = config.host ?? '';
    _flowController.text = config.flow ?? '';
    _fpController.text = config.fp ?? 'chrome';
    _protocol = config.protocol;
    _security = config.security;
    _allowInsecure = config.allowInsecure;
  }

  @override
  void dispose() {
    _tabController.dispose();
    _remarkController.dispose();
    _addressController.dispose();
    _portController.dispose();
    _uuidController.dispose();
    _sniController.dispose();
    _publicKeyController.dispose();
    _shortIdController.dispose();
    _spiderXController.dispose();
    _pathController.dispose();
    _hostController.dispose();
    _flowController.dispose();
    _fpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.editConfig != null ? 'Edit Config' : 'Add Config'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.list), text: 'Saved'),
            Tab(icon: Icon(Icons.edit), text: 'Manual'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildSavedConfigsTab(),
          _buildManualConfigTab(),
        ],
      ),
    );
  }

  Widget _buildSavedConfigsTab() {
    final configsAsync = ref.watch(configListProvider);
    
    return configsAsync.when(
      data: (configs) {
        if (configs.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.inbox_outlined, size: 64, color: Colors.grey),
                const SizedBox(height: 16),
                Text(
                  'No saved configs',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                const Text('Add configs via Manual tab or Quick Paste'),
              ],
            ),
          );
        }
        
        return ListView.builder(
          padding: const EdgeInsets.all(8),
          itemCount: configs.length,
          itemBuilder: (context, index) {
            final config = configs[index];
            return _buildConfigCard(config);
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) => Center(child: Text('Error: $err')),
    );
  }

  Widget _buildConfigCard(ServerConfig config) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      child: Column(
        children: [
          ListTile(
            leading: CircleAvatar(
              backgroundColor: config.isReality
                  ? Colors.purple
                  : config.isTls
                      ? Colors.blue
                      : Colors.grey,
              child: Icon(
                config.isReality
                    ? Icons.shield
                    : config.isTls
                        ? Icons.lock
                        : Icons.vpn_key,
                color: Colors.white,
              ),
            ),
            title: Text(
              config.remark,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text(
                  '${config.protocol.toUpperCase()} • ${config.security}',
                  style: const TextStyle(fontSize: 12),
                ),
                Text(
                  '${config.address}:${config.port}',
                  style: const TextStyle(fontSize: 12),
                ),
                if (config.sni != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    'SNI: ${config.sni}',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.orange.shade300,
                    ),
                  ),
                ],
                if (config.lastDelay != null) ...[
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Icon(
                        Icons.speed,
                        size: 12,
                        color: config.lastDelay! < 300
                            ? Colors.green
                            : config.lastDelay! < 800
                                ? Colors.orange
                                : Colors.red,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${config.lastDelay}ms',
                        style: TextStyle(
                          fontSize: 11,
                          color: config.lastDelay! < 300
                              ? Colors.green
                              : config.lastDelay! < 800
                                  ? Colors.orange
                                  : Colors.red,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
            trailing: PopupMenuButton(
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'test',
                  child: Row(
                    children: [
                      Icon(Icons.speed),
                      SizedBox(width: 8),
                      Text('Test Delay'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'edit',
                  child: Row(
                    children: [
                      Icon(Icons.edit),
                      SizedBox(width: 8),
                      Text('Edit'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete, color: Colors.red),
                      SizedBox(width: 8),
                      Text('Delete', style: TextStyle(color: Colors.red)),
                    ],
                  ),
                ),
              ],
              onSelected: (value) {
                if (value == 'test') {
                  _testDelay(config);
                } else if (value == 'edit') {
                  _editConfig(config);
                } else if (value == 'delete') {
                  _deleteConfig(config);
                }
              },
            ),
          ),
          
          // Connect button
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => _connectToConfig(config),
                    icon: const Icon(Icons.play_arrow),
                    label: const Text('Connect'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildManualConfigTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Protocol selector
          DropdownButtonFormField<String>(
            value: _protocol,
            decoration: const InputDecoration(labelText: 'Protocol'),
            items: const [
              DropdownMenuItem(value: 'vless', child: Text('VLESS')),
              DropdownMenuItem(value: 'vmess', child: Text('VMess')),
              DropdownMenuItem(value: 'trojan', child: Text('Trojan')),
            ],
            onChanged: (value) {
              setState(() => _protocol = value!);
            },
          ),
          
          const SizedBox(height: 16),
          
          // Remark
          TextField(
            controller: _remarkController,
            decoration: const InputDecoration(
              labelText: 'Server Name *',
              hintText: 'e.g., UG MTN REALITY Server 1',
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Address
          TextField(
            controller: _addressController,
            decoration: const InputDecoration(
              labelText: 'Server Address *',
              hintText: 'your-server.com or IP',
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Port
          TextField(
            controller: _portController,
            decoration: const InputDecoration(
              labelText: 'Port *',
              hintText: '443',
            ),
            keyboardType: TextInputType.number,
          ),
          
          const SizedBox(height: 16),
          
          // UUID
          TextField(
            controller: _uuidController,
            decoration: InputDecoration(
              labelText: 'UUID *',
              hintText: 'xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx',
              suffixIcon: IconButton(
                icon: const Icon(Icons.autorenew),
                onPressed: () {
                  _uuidController.text = const Uuid().v4();
                },
                tooltip: 'Generate UUID',
              ),
            ),
          ),
          
          const SizedBox(height: 24),
          const Divider(),
          const SizedBox(height: 16),
          
          // Security type
          DropdownButtonFormField<String>(
            value: _security,
            decoration: const InputDecoration(labelText: 'Security'),
            items: const [
              DropdownMenuItem(value: 'reality', child: Text('REALITY (XTLS)')),
              DropdownMenuItem(value: 'tls', child: Text('TLS')),
              DropdownMenuItem(value: 'none', child: Text('None')),
            ],
            onChanged: (value) {
              setState(() => _security = value!);
            },
          ),
          
          const SizedBox(height: 16),
          
          // SNI (bug host) - with preset options
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _sniController,
                  decoration: const InputDecoration(
                    labelText: 'SNI / Bug Host',
                    hintText: 'mtn.co.ug',
                  ),
                ),
              ),
              const SizedBox(width: 8),
              PopupMenuButton<String>(
                icon: const Icon(Icons.apps),
                tooltip: 'Common UG hosts',
                onSelected: (value) {
                  _sniController.text = value;
                },
                itemBuilder: (context) => ConfigParser.ugandaBugHosts
                    .map((host) => PopupMenuItem(
                          value: host,
                          child: Text(host),
                        ))
                    .toList(),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Fingerprint
          DropdownButtonFormField<String>(
            value: _fpController.text.isEmpty ? 'chrome' : _fpController.text,
            decoration: const InputDecoration(labelText: 'Fingerprint (fp)'),
            items: const [
              DropdownMenuItem(value: 'chrome', child: Text('Chrome')),
              DropdownMenuItem(value: 'firefox', child: Text('Firefox')),
              DropdownMenuItem(value: 'safari', child: Text('Safari')),
              DropdownMenuItem(value: 'random', child: Text('Random')),
            ],
            onChanged: (value) {
              _fpController.text = value!;
            },
          ),
          
          if (_security == 'reality') ...[
            const SizedBox(height: 16),
            const Text(
              '🔐 REALITY Settings',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 16),
            
            // Public Key
            TextField(
              controller: _publicKeyController,
              decoration: const InputDecoration(
                labelText: 'Public Key (pbk) *',
                hintText: 'Base64 encoded public key',
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Short ID
            TextField(
              controller: _shortIdController,
              decoration: const InputDecoration(
                labelText: 'Short ID (sid)',
                hintText: '0123456789abcdef',
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Spider X
            TextField(
              controller: _spiderXController,
              decoration: const InputDecoration(
                labelText: 'Spider X (spx)',
                hintText: '/',
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Flow
            DropdownButtonFormField<String>(
              value: _flowController.text.isEmpty ? null : _flowController.text,
              decoration: const InputDecoration(labelText: 'Flow'),
              items: const [
                DropdownMenuItem(value: null, child: Text('None')),
                DropdownMenuItem(
                  value: 'xtls-rprx-vision',
                  child: Text('xtls-rprx-vision'),
                ),
                DropdownMenuItem(
                  value: 'xtls-rprx-vision-udp443',
                  child: Text('xtls-rprx-vision-udp443'),
                ),
              ],
              onChanged: (value) {
                _flowController.text = value ?? '';
              },
            ),
          ],
          
          if (_security == 'tls' || _security == 'none') ...[
            const SizedBox(height: 16),
            const Text(
              '🌐 WebSocket Settings (Optional)',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 16),
            
            // Path
            TextField(
              controller: _pathController,
              decoration: const InputDecoration(
                labelText: 'WebSocket Path',
                hintText: '/websocket or /ray',
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Host header
            TextField(
              controller: _hostController,
              decoration: const InputDecoration(
                labelText: 'WebSocket Host',
                hintText: 'your-server.com',
              ),
            ),
          ],
          
          const SizedBox(height: 16),
          
          // Allow insecure
          SwitchListTile(
            title: const Text('Allow Insecure'),
            subtitle: const Text('Skip SSL certificate verification'),
            value: _allowInsecure,
            onChanged: (value) {
              setState(() => _allowInsecure = value);
            },
          ),
          
          const SizedBox(height: 24),
          
          // Save button
          FilledButton.icon(
            onPressed: _isLoading ? null : _saveConfig,
            icon: _isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.save),
            label: Text(_isLoading ? 'Saving...' : 'Save Config'),
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
          
          const SizedBox(height: 12),
          
          // Example buttons
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _loadExampleReality,
                  child: const Text('REALITY Example'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton(
                  onPressed: _loadExampleVmess,
                  child: const Text('VMess Example'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _saveConfig() async {
    // Validate
    if (_remarkController.text.isEmpty ||
        _addressController.text.isEmpty ||
        _portController.text.isEmpty ||
        _uuidController.text.isEmpty) {
      _showSnackBar('Please fill all required fields', isError: true);
      return;
    }

    setState(() => _isLoading = true);

    try {
      final config = ServerConfig(
        id: widget.editConfig?.id ?? const Uuid().v4(),
        remark: _remarkController.text.trim(),
        protocol: _protocol,
        address: _addressController.text.trim(),
        port: int.parse(_portController.text.trim()),
        uuid: _uuidController.text.trim(),
        security: _security,
        sni: _sniController.text.trim().isEmpty
            ? null
            : _sniController.text.trim(),
        fp: _fpController.text.trim(),
        publicKey: _publicKeyController.text.trim().isEmpty
            ? null
            : _publicKeyController.text.trim(),
        shortId: _shortIdController.text.trim().isEmpty
            ? null
            : _shortIdController.text.trim(),
        spiderX: _spiderXController.text.trim().isEmpty
            ? null
            : _spiderXController.text.trim(),
        path: _pathController.text.trim().isEmpty
            ? null
            : _pathController.text.trim(),
        host: _hostController.text.trim().isEmpty
            ? null
            : _hostController.text.trim(),
        flow: _flowController.text.trim().isEmpty
            ? null
            : _flowController.text.trim(),
        allowInsecure: _allowInsecure,
        createdAt: widget.editConfig?.createdAt ?? DateTime.now(),
      );

      // Validate config
      final error = ConfigParser.validateConfig(config);
      if (error != null) {
        _showSnackBar(error, isError: true);
        setState(() => _isLoading = false);
        return;
      }

      // Save
      final controller = ref.read(configControllerProvider);
      final success = await controller.saveConfig(config);

      if (success) {
        _showSnackBar('Config saved successfully');
        
        // Refresh list
        ref.invalidate(configListProvider);
        
        // Switch to saved tab
        _tabController.animateTo(0);
        
        // Clear form if not editing
        if (widget.editConfig == null) {
          _clearForm();
        }
      } else {
        _showSnackBar('Failed to save config', isError: true);
      }
    } catch (e) {
      _showSnackBar('Error: $e', isError: true);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _clearForm() {
    _remarkController.clear();
    _addressController.clear();
    _portController.text = '443';
    _uuidController.clear();
    _sniController.clear();
    _publicKeyController.clear();
    _shortIdController.clear();
    _spiderXController.text = '/';
    _pathController.clear();
    _hostController.clear();
    _flowController.clear();
    _fpController.text = 'chrome';
    setState(() {
      _protocol = 'vless';
      _security = 'reality';
      _allowInsecure = false;
    });
  }

  void _loadExampleReality() {
    final example = ConfigParser.generateExampleReality();
    _loadConfig(example);
    _showSnackBar('REALITY example loaded - update server details!');
  }

  void _loadExampleVmess() {
    final example = ConfigParser.generateExampleVmess();
    _loadConfig(example);
    _showSnackBar('VMess example loaded - update server details!');
  }

  Future<void> _testDelay(ServerConfig config) async {
    _showSnackBar('Testing delay for ${config.remark}...');
    
    final vpnController = ref.read(vpnControllerProvider);
    final delay = await vpnController.testDelay(config);
    
    if (delay != null) {
      _showSnackBar('Delay: ${delay}ms');
      // Refresh list to show updated delay
      ref.invalidate(configListProvider);
    } else {
      _showSnackBar('Delay test failed - server might be dead', isError: true);
    }
  }

  void _editConfig(ServerConfig config) {
    _loadConfig(config);
    _tabController.animateTo(1);
  }

  Future<void> _deleteConfig(ServerConfig config) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Config?'),
        content: Text('Delete "${config.remark}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final controller = ref.read(configControllerProvider);
      await controller.deleteConfig(config.id);
      ref.invalidate(configListProvider);
      _showSnackBar('Config deleted');
    }
  }

  Future<void> _connectToConfig(ServerConfig config) async {
    final controller = ref.read(configControllerProvider);
    await controller.setActiveConfig(config.id);
    
    if (mounted) {
      Navigator.pop(context);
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
}
