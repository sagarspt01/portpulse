// =========================
// FILE: lib/services/nmap_service.dart
// UPDATED: Auto-detect subnet if target is empty
// =========================

import 'dart:io';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:network_info_plus/network_info_plus.dart';

class NmapService {
  static String? _nmapPath;

  static const Map<String, String> scanTypeFlags = {
    'Quick Scan': '-T4 -F',
    'Intense Scan': '-T4 -A -v',
    'OS Detection': '-O',
    'Service Version Detection': '-sV',
  };

  /// Builds the nmap command line string.
  static String buildCommand(String scanType, String target) {
    final flags = scanTypeFlags[scanType] ?? '-T4 -F';
    final bin = _nmapPath ?? 'nmap';
    return '$bin $flags $target';
  }

  /// Ensures the Nmap binary path is set.
  /// Attempts to find system nmap or uses a mock script in debug mode.
  static Future<void> ensureBinaryInstalled() async {
    if (_nmapPath != null) return;

    try {
      final which = await Process.run('which', ['nmap']);
      if (which.exitCode == 0) {
        _nmapPath = (which.stdout as String).trim();
        return;
      }
    } catch (_) {
      // Ignore and fallback
    }

    if (kDebugMode) {
      // Use mock nmap script for development
      final appDir = await getApplicationDocumentsDirectory();
      final binDir = Directory('${appDir.path}/portpulse_bin');
      if (!await binDir.exists()) await binDir.create(recursive: true);

      final file = File('${binDir.path}/nmap_mock.sh');
      if (!await file.exists()) {
        await file.writeAsString(_mockNmapScript);
        await Process.run('chmod', ['755', file.path]);
      }
      _nmapPath = file.path;
    } else {
      throw Exception(
        'Nmap binary not found. Please install it on this device.',
      );
    }
  }

  /// Runs an nmap scan with the given scanType and target.
  /// If target is empty, attempts to auto-detect local subnet.
  static Future<String> runNmapWithTarget(
    String scanType,
    String target,
  ) async {
    if (target.trim().isEmpty) {
      target =
          await _detectLocalSubnet() ??
          (throw Exception('Unable to detect local subnet'));
    }
    final command = buildCommand(scanType, target);
    return await runNmap(command);
  }

  /// Attempts to detect the local subnet (e.g., 192.168.1.0/24).
  static Future<String?> _detectLocalSubnet() async {
    try {
      final info = NetworkInfo();
      final ip = await info.getWifiIP();
      if (ip != null && ip.contains('.')) {
        final parts = ip.split('.');
        if (parts.length == 4) {
          return '${parts[0]}.${parts[1]}.${parts[2]}.0/24';
        }
      }
    } catch (_) {
      // Fail silently
    }
    return null;
  }

  /// Runs the given nmap command and returns combined stdout and stderr.
  static Future<String> runNmap(String command) async {
    await ensureBinaryInstalled();
    if (_nmapPath == null) throw Exception('Nmap not available');

    final parts = _splitCommand(command);
    if (parts.isNotEmpty && (parts[0] == 'nmap' || parts[0].endsWith('nmap'))) {
      parts[0] = _nmapPath!;
    }

    final process = await Process.start(parts.first, parts.sublist(1));
    final out = StringBuffer();
    final err = StringBuffer();

    process.stdout.transform(utf8.decoder).listen(out.write);
    process.stderr.transform(utf8.decoder).listen(err.write);

    final exitCode = await process.exitCode;

    final combinedOutput =
        out.toString() +
        (err.isNotEmpty ? '\n--- STDERR ---\n${err.toString()}' : '');

    if (exitCode != 0 && combinedOutput.trim().isEmpty) {
      throw Exception('nmap failed with exit code $exitCode');
    }

    return combinedOutput;
  }

  /// Splits a command string by whitespace into parts.
  static List<String> _splitCommand(String cmd) {
    return cmd.split(RegExp(r'\s+')).where((s) => s.isNotEmpty).toList();
  }

  /// Parses the raw nmap output into a structured map.
  static Map<String, dynamic> parseNmapOutput(String raw) {
    return {
      'openPorts': _parseOpenPorts(raw),
      'os': _parseOS(raw),
      'hostInfo': _parseHostInfo(raw),
    };
  }

  /// Parses open ports from raw output.
  static List<Map<String, String>> _parseOpenPorts(String raw) {
    final lines = raw.split('\n');
    final portLines = lines
        .where((line) => RegExp(r'^\d+\/\w+\s+open').hasMatch(line.trim()))
        .toList();

    final List<Map<String, String>> ports = [];
    for (final line in portLines) {
      final parts = line.trim().split(RegExp(r'\s+'));
      if (parts.length >= 3) {
        final portProto = parts[0];
        final splitProto = portProto.split('/');
        ports.add({
          'port': splitProto.first,
          'proto': splitProto.last,
          'state': parts[1],
          'service': parts.sublist(2).join(' '),
        });
      }
    }
    return ports;
  }

  /// Parses OS details from raw output.
  static String _parseOS(String raw) {
    final osDetailsMatch = RegExp(r'OS details:\s*(.+)').firstMatch(raw);
    if (osDetailsMatch != null) return osDetailsMatch.group(1) ?? '';

    final runningMatch = RegExp(r'Running:\s*(.+)').firstMatch(raw);
    return runningMatch?.group(1) ?? '';
  }

  /// Parses host information like hostname and MAC address.
  static Map<String, String> _parseHostInfo(String raw) {
    final info = <String, String>{};

    final hostMatch = RegExp(r'Nmap scan report for\s*(.+)').firstMatch(raw);
    if (hostMatch != null) info['hostname'] = hostMatch.group(1) ?? '';

    final macMatch = RegExp(
      r'MAC Address:\s*([0-9A-F:]+)\s*\((.+)\)',
    ).firstMatch(raw);
    if (macMatch != null) {
      info['mac'] = macMatch.group(1) ?? '';
      info['macVendor'] = macMatch.group(2) ?? '';
    }

    return info;
  }

  /// Mock nmap script for development use only.
  static const String _mockNmapScript = '''
#!/bin/sh
echo "Starting PortPulse mock nmap..."
echo "Nmap scan report for 192.168.1.10"
echo "Host is up (0.0010s latency)."
echo "Not shown: 997 closed ports"
echo "PORT    STATE SERVICE"
echo "22/tcp  open  ssh"
echo "80/tcp  open  http"
echo "443/tcp open  https"
echo "MAC Address: AA:BB:CC:DD:EE:FF (MockVendor)"
echo "OS details: Linux 3.10 - 4.15"
''';
}
