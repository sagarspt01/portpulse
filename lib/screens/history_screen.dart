// =========================
// FILE: lib/screens/history_screen.dart
// =========================

import 'package:flutter/material.dart';
import 'package:portpulse/services/hive_service.dart';
import 'package:provider/provider.dart';
import '../providers/scan_history_provider.dart';
import '../models/scan_result.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({Key? key}) : super(key: key);

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  late Future<void> _initialLoad;

  @override
  void initState() {
    super.initState();
    _initialLoad = _loadHistory();
  }

  Future<void> _loadHistory() async {
    final historyProv = Provider.of<ScanHistoryProvider>(
      context,
      listen: false,
    );
    await historyProv.loadHistory();
  }

  Future<bool?> _confirmDelete(BuildContext context, String target) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirm Delete'),
        content: Text('Are you sure you want to delete scan for "$target"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final historyProv = Provider.of<ScanHistoryProvider>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Scan History')),
      body: FutureBuilder(
        future: _initialLoad,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }

          if (historyProv.history.isEmpty) {
            return RefreshIndicator(
              onRefresh: historyProv.refresh,
              child: ListView(
                children: const [
                  SizedBox(height: 100),
                  Center(child: Text('No scan history found.')),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: historyProv.refresh,
            child: ListView.builder(
              itemCount: historyProv.history.length,
              itemBuilder: (context, index) {
                final ScanResult item = historyProv.history[index];
                return ListTile(
                  title: Text(item.target),
                  subtitle: Text(
                    '${item.command}\n${_formatTimestamp(item.timestamp)}',
                    style: const TextStyle(fontSize: 12),
                  ),
                  isThreeLine: true,
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.replay),
                        tooltip: 'Re-run Scan',
                        onPressed: () {
                          // For demonstration: Navigate home with command prefilled
                          // You need to implement proper passing via provider or route arguments
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Re-run scan feature not implemented yet.',
                              ),
                            ),
                          );
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        tooltip: 'Delete Scan',
                        onPressed: () async {
                          final confirm = await _confirmDelete(
                            context,
                            item.target,
                          );
                          if (confirm == true) {
                            await Provider.of<ScanHistoryProvider>(
                              context,
                              listen: false,
                            ).refresh();
                            await historyProv.loadHistory();
                            await HiveService.deleteScan(item.id);
                            await historyProv.loadHistory();
                          }
                        },
                      ),
                    ],
                  ),
                  onTap: () => Navigator.pushNamed(
                    context,
                    '/result',
                    arguments: {'scanResult': item},
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }

  String _formatTimestamp(DateTime dt) {
    return '${dt.year.toString().padLeft(4, '0')}-'
        '${dt.month.toString().padLeft(2, '0')}-'
        '${dt.day.toString().padLeft(2, '0')} '
        '${dt.hour.toString().padLeft(2, '0')}:'
        '${dt.minute.toString().padLeft(2, '0')}';
  }
}
