// =========================
// FILE: lib/screens/scan_result_screen.dart
// =========================

import 'package:flutter/material.dart';
import '../models/scan_result.dart';
import '../widgets/open_ports_table.dart';

class ScanResultScreen extends StatelessWidget {
  final ScanResult? scanResult;
  const ScanResultScreen({Key? key, this.scanResult}) : super(key: key);

  Widget _buildInfoCard(String title, String subtitle, {IconData? icon}) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: ListTile(
        leading: icon != null ? Icon(icon, color: Colors.blueAccent) : null,
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle.isEmpty ? '—' : subtitle),
      ),
    );
  }

  String _formatDateTime(dynamic dt) {
    if (dt == null) return '—';
    if (dt is DateTime) return dt.toLocal().toString();
    if (dt is String && dt.isNotEmpty) return dt;
    return '—';
  }

  @override
  Widget build(BuildContext context) {
    final result = scanResult;

    if (result == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Scan Result')),
        body: const Center(child: Text('No scan result supplied.')),
      );
    }

    // Safely convert openPorts list
    final openPortsRaw =
        (result.parsedResults['openPorts'] as List<dynamic>? ?? []);
    final openPorts = openPortsRaw
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();

    // Safely convert hostInfo map
    final hostInfoRaw =
        result.parsedResults['hostInfo'] as Map<dynamic, dynamic>?;
    final hostInfo = hostInfoRaw != null
        ? Map<String, dynamic>.from(hostInfoRaw)
        : {};

    final os = result.parsedResults['os']?.toString() ?? '—';

    // Safely convert meta map
    final metaRaw = result.parsedResults['meta'] as Map<dynamic, dynamic>?;
    final meta = metaRaw != null ? Map<String, dynamic>.from(metaRaw) : {};

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Scan Result'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Dashboard', icon: Icon(Icons.dashboard)),
              Tab(text: 'Raw Output', icon: Icon(Icons.code)),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // Dashboard Tab
            SingleChildScrollView(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Target: ${result.target}',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),

                  _buildInfoCard(
                    'Scan Command',
                    meta['command']?.toString() ?? result.command,
                    icon: Icons.terminal,
                  ),
                  _buildInfoCard(
                    'Scan Time',
                    'Started: ${_formatDateTime(meta['startTime'])}\nEnded: ${_formatDateTime(meta['endTime'])}',
                    icon: Icons.access_time,
                  ),
                  _buildInfoCard(
                    'Hosts',
                    'Total: ${meta['totalHosts'] ?? '—'}\nUp: ${meta['upHosts'] ?? '—'}\nDown: ${meta['downHosts'] ?? '—'}',
                    icon: Icons.devices,
                  ),
                  _buildInfoCard(
                    'Latency',
                    meta['latency']?.toString() ?? '—',
                    icon: Icons.speed,
                  ),
                  _buildInfoCard(
                    'Host Info',
                    'Hostname: ${hostInfo['hostname'] ?? '—'}\nMAC: ${hostInfo['mac'] ?? '—'}\nVendor: ${hostInfo['vendor'] ?? '—'}',
                    icon: Icons.computer,
                  ),
                  _buildInfoCard('OS Detection', os, icon: Icons.android),

                  const SizedBox(height: 16),

                  if (openPorts.isNotEmpty)
                    OpenPortsTable(ports: openPorts)
                  else
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12.0),
                      child: Text(
                        'No open ports detected.',
                        style: TextStyle(fontStyle: FontStyle.italic),
                      ),
                    ),
                ],
              ),
            ),

            // Raw Output Tab
            SingleChildScrollView(
              padding: const EdgeInsets.all(12.0),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.black12,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: SelectableText(
                  result.rawOutput.isEmpty
                      ? 'No raw output available.'
                      : result.rawOutput,
                  style: const TextStyle(fontFamily: 'monospace'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
