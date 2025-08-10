import 'package:flutter/foundation.dart';
import '../services/nmap_service.dart';
import '../services/hive_service.dart';
import '../models/scan_result.dart';

class ScanProvider with ChangeNotifier {
  String _target = '';
  String _scanType = 'Quick Scan';
  String _command = '';
  bool _isScanning = false;
  String _rawOutput = '';
  Map<String, dynamic> _parsedResults = {};

  ScanProvider() {
    _updateCommand();
  }

  // Getters for encapsulation
  String get target => _target;
  String get scanType => _scanType;
  String get command => _command;
  bool get isScanning => _isScanning;
  String get rawOutput => _rawOutput;
  Map<String, dynamic> get parsedResults => _parsedResults;

  // Update command based on target and scanType
  void _updateCommand() {
    _command = NmapService.buildCommand(_scanType, _target);
  }

  // Setters with notification
  void setTarget(String target) {
    _target = target.trim();
    _updateCommand();
    notifyListeners();
  }

  void setScanType(String scanType) {
    _scanType = scanType;
    _updateCommand();
    notifyListeners();
  }

  // Run the nmap scan asynchronously
  Future<void> runScan() async {
    if (_target.isEmpty) {
      _rawOutput = 'Error: No target specified.';
      notifyListeners();
      return;
    }

    _isScanning = true;
    _rawOutput = '';
    notifyListeners();

    try {
      _updateCommand();

      final result = await NmapService.runNmap(_command);
      _rawOutput = result;

      _parsedResults = NmapService.parseNmapOutput(result);

      // Add metadata info if not present
      _parsedResults['meta'] ??= {};
      _parsedResults['meta']['command'] = _command;

      final scanResult = ScanResult(
        id: DateTime.now().toIso8601String(),
        target: _target,
        command: _command,
        rawOutput: _rawOutput,
        parsedResults: _parsedResults,
        timestamp: DateTime.now(),
      );

      await HiveService.addScan(scanResult);
    } catch (e) {
      _rawOutput = 'Error: $e';
    } finally {
      _isScanning = false;
      notifyListeners();
    }
  }
}
