// =========================
// FILE: lib/screens/home_screen.dart
// =========================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:network_info_plus/network_info_plus.dart'; // For auto-detect local IP range
import '../providers/scan_provider.dart';
import '../services/hive_service.dart';
import '../widgets/scan_selection_dropdown.dart';
import '../widgets/progress_indicator_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _controller = TextEditingController();
  bool _detectingIp = false;

  @override
  void initState() {
    super.initState();
    final scanProv = Provider.of<ScanProvider>(context, listen: false);
    _controller.text = scanProv.target;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _detectLocalNetwork() async {
    setState(() => _detectingIp = true);
    final info = NetworkInfo();
    try {
      final ip = await info.getWifiIP();
      final subnet = await info.getWifiSubmask();
      if (ip != null && subnet != null) {
        // Basic assumption: /24 subnet
        final base = ip.substring(0, ip.lastIndexOf('.'));
        final targetRange = '$base.0/24';

        final scanProv = Provider.of<ScanProvider>(context, listen: false);
        scanProv.setTarget(targetRange);
        _controller.text = targetRange;
      } else {
        _showSnackBar('Unable to detect IP or subnet.');
      }
    } catch (e) {
      _showSnackBar('Failed to detect network: $e');
    } finally {
      setState(() => _detectingIp = false);
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final scanProv = Provider.of<ScanProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('PortPulse'),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: 'Scan History',
            onPressed: () => Navigator.pushNamed(context, '/history'),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Target (IP / range / hostname)',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      hintText:
                          'e.g., 192.168.1.1 or example.com or 192.168.1.0/24',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (v) => scanProv.setTarget(v.trim()),
                  ),
                ),
                const SizedBox(width: 8),
                Tooltip(
                  message: 'Detect Local Network',
                  child: ElevatedButton(
                    onPressed: _detectingIp ? null : _detectLocalNetwork,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.all(12),
                      minimumSize: const Size(40, 40),
                    ),
                    child: _detectingIp
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.wifi_tethering),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Text(
              'Scan Type',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            ScanSelectionDropdown(
              value: scanProv.scanType,
              onChanged: (v) => scanProv.setScanType(v),
            ),
            const SizedBox(height: 12),
            const Text(
              'Command',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(scanProv.command.isEmpty ? '—' : scanProv.command),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: scanProv.isScanning
                  ? null
                  : () async {
                      await scanProv.runScan();

                      // Fetch the latest scan from Hive storage
                      final scans = HiveService.getAllScans();
                      final latest = scans.isNotEmpty ? scans.first : null;

                      if (latest != null) {
                        Navigator.pushNamed(
                          context,
                          '/result',
                          arguments: {'scanResult': latest},
                        );
                      } else {
                        _showSnackBar('No scan results found.');
                      }
                    },
              icon: const Icon(Icons.play_arrow),
              label: const Text('Scan'),
            ),
            const SizedBox(height: 12),
            if (scanProv.isScanning) const ProgressIndicatorCard(),
            const SizedBox(height: 12),
            const Text(
              'Raw Output (Preview)',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: SingleChildScrollView(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.black12,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    scanProv.rawOutput.isEmpty
                        ? 'No output yet.'
                        : scanProv.rawOutput,
                    style: const TextStyle(fontFamily: 'monospace'),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
