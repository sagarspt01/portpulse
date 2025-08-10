import 'package:flutter/foundation.dart';
import '../models/scan_result.dart';
import '../services/hive_service.dart';

class ScanHistoryProvider with ChangeNotifier {
  List<ScanResult> _history = [];

  /// Returns an unmodifiable view of the scan history.
  List<ScanResult> get history => List.unmodifiable(_history);

  /// Loads scan history asynchronously from Hive storage.
  Future<void> loadHistory() async {
    try {
      final scans = await HiveService.getAllScansAsync();
      _history = scans;
      notifyListeners();
    } catch (e, stackTrace) {
      debugPrint('Error loading scan history: $e\n$stackTrace');
      _history = [];
      notifyListeners();
    }
  }

  /// Refreshes scan history by reloading from storage.
  Future<void> refresh() async => await loadHistory();
}
