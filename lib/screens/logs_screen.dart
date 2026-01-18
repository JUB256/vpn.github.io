import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/vpn_provider.dart';

class LogsScreen extends ConsumerStatefulWidget {
  const LogsScreen({super.key});

  @override
  ConsumerState<LogsScreen> createState() => _LogsScreenState();
}

class _LogsScreenState extends ConsumerState<LogsScreen> {
  String _logs = '';
  bool _isLoading = false;
  bool _autoScroll = true;
  final _scrollController = ScrollController();
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadLogs();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadLogs() async {
    setState(() => _isLoading = true);
    
    try {
      final vpnController = ref.read(vpnControllerProvider);
      final logs = await vpnController.getLogs();
      
      setState(() {
        _logs = logs;
        _isLoading = false;
      });
      
      // Auto-scroll to bottom if enabled
      if (_autoScroll) {
        Future.delayed(const Duration(milliseconds: 100), () {
          if (_scrollController.hasClients) {
            _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
          }
        });
      }
    } catch (e) {
      setState(() {
        _logs = 'Error loading logs: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _clearLogs() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear Logs?'),
        content: const Text('This will delete all V2Ray logs.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Clear'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final vpnController = ref.read(vpnControllerProvider);
      await vpnController.clearLogs();
      
      setState(() => _logs = '');
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Logs cleared'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  void _copyLogs() {
    Clipboard.setData(ClipboardData(text: _logs));
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Logs copied to clipboard'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  List<String> get _filteredLines {
    if (_logs.isEmpty) return [];
    
    final lines = _logs.split('\n');
    
    if (_searchQuery.isEmpty) {
      return lines;
    }
    
    return lines.where((line) {
      return line.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();
  }

  Color _getLineColor(String line) {
    final lower = line.toLowerCase();
    
    // Error patterns
    if (lower.contains('error') || 
        lower.contains('failed') ||
        lower.contains('rejected')) {
      return Colors.red;
    }
    
    // Warning patterns
    if (lower.contains('warning') || 
        lower.contains('timeout') ||
        lower.contains('retry')) {
      return Colors.orange;
    }
    
    // Success patterns
    if (lower.contains('connected') || 
        lower.contains('success') ||
        lower.contains('accepted')) {
      return Colors.green;
    }
    
    // Handshake patterns
    if (lower.contains('handshake') || 
        lower.contains('tls') ||
        lower.contains('reality')) {
      return Colors.blue;
    }
    
    return Colors.white70;
  }

  IconData _getLineIcon(String line) {
    final lower = line.toLowerCase();
    
    if (lower.contains('error') || lower.contains('failed')) {
      return Icons.error;
    }
    
    if (lower.contains('warning')) {
      return Icons.warning;
    }
    
    if (lower.contains('connected') || lower.contains('success')) {
      return Icons.check_circle;
    }
    
    if (lower.contains('handshake')) {
      return Icons.handshake;
    }
    
    return Icons.fiber_manual_record;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('V2Ray Logs'),
        actions: [
          // Auto-scroll toggle
          IconButton(
            icon: Icon(
              _autoScroll ? Icons.vertical_align_bottom : Icons.lock_open,
            ),
            onPressed: () {
              setState(() => _autoScroll = !_autoScroll);
              
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    _autoScroll 
                        ? 'Auto-scroll enabled' 
                        : 'Auto-scroll disabled',
                  ),
                  duration: const Duration(seconds: 1),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            tooltip: 'Toggle auto-scroll',
          ),
          
          // Refresh
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadLogs,
            tooltip: 'Refresh',
          ),
          
          // Copy
          IconButton(
            icon: const Icon(Icons.copy),
            onPressed: _logs.isEmpty ? null : _copyLogs,
            tooltip: 'Copy to clipboard',
          ),
          
          // Clear
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: _logs.isEmpty ? null : _clearLogs,
            tooltip: 'Clear logs',
          ),
        ],
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search logs...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
              ),
              onChanged: (value) {
                setState(() => _searchQuery = value);
              },
            ),
          ),
          
          // Info banner
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: Colors.blue.withOpacity(0.1),
            child: Row(
              children: [
                const Icon(Icons.info_outline, size: 16, color: Colors.blue),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Look for "handshake", "TLS", "REALITY" errors to debug dead configs',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.blue,
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          // Logs content
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _logs.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.description_outlined,
                              size: 64,
                              color: Colors.grey,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No logs yet',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Logs will appear when you connect',
                            ),
                          ],
                        ),
                      )
                    : _buildLogsList(),
          ),
          
          // Bottom stats
          if (_logs.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                border: Border(
                  top: BorderSide(
                    color: Colors.white.withOpacity(0.1),
                  ),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildStat(
                    'Total Lines',
                    _logs.split('\n').length.toString(),
                    Icons.format_list_numbered,
                  ),
                  if (_searchQuery.isNotEmpty)
                    _buildStat(
                      'Filtered',
                      _filteredLines.length.toString(),
                      Icons.filter_alt,
                    ),
                  _buildStat(
                    'Size',
                    '${(_logs.length / 1024).toStringAsFixed(1)} KB',
                    Icons.storage,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildLogsList() {
    final lines = _filteredLines;
    
    if (lines.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off, size: 48, color: Colors.grey),
            const SizedBox(height: 16),
            Text(
              'No results for "$_searchQuery"',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ],
        ),
      );
    }
    
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.all(8),
      itemCount: lines.length,
      itemBuilder: (context, index) {
        final line = lines[index];
        
        if (line.trim().isEmpty) {
          return const SizedBox(height: 4);
        }
        
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Line number
              SizedBox(
                width: 50,
                child: Text(
                  '${index + 1}',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey.shade600,
                    fontFamily: 'monospace',
                  ),
                  textAlign: TextAlign.right,
                ),
              ),
              
              const SizedBox(width: 8),
              
              // Icon
              Icon(
                _getLineIcon(line),
                size: 12,
                color: _getLineColor(line),
              ),
              
              const SizedBox(width: 8),
              
              // Log line
              Expanded(
                child: Text(
                  line,
                  style: TextStyle(
                    fontSize: 12,
                    fontFamily: 'monospace',
                    color: _getLineColor(line),
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStat(String label, String value, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey),
        const SizedBox(width: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey,
                    fontSize: 10,
                  ),
            ),
            Text(
              value,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ],
        ),
      ],
    );
  }
}
