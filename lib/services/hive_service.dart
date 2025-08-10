import 'package:hive_flutter/hive_flutter.dart';
import '../models/scan_result.dart';
import '../models/scan_result_adapter.dart';

class HiveService {
  static const String _boxName = 'scan_results';

  /// Initialize Hive, register adapters, and reset the box (delete data) if exists.
  static Future<void> init({bool reset = false}) async {
    await Hive.initFlutter();

    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(ScanResultAdapter());
    }

    // If reset is true and box exists, delete it from disk before opening
    if (reset && await Hive.boxExists(_boxName)) {
      await Hive.deleteBoxFromDisk(_boxName);
    }

    if (!Hive.isBoxOpen(_boxName)) {
      await Hive.openBox<ScanResult>(_boxName);
    }
  }

  /// Returns the Hive box for ScanResults. Assumes the box is open.
  static Box<ScanResult> get _box => Hive.box<ScanResult>(_boxName);

  /// Adds or updates a scan result by its id.
  static Future<void> addScan(ScanResult result) async {
    await _box.put(result.id, result);
  }

  /// Synchronously fetches all scans sorted by timestamp descending.
  static List<ScanResult> getAllScans() {
    final scans = _box.values.toList();
    scans.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return scans;
  }

  /// Asynchronously fetches all scans sorted by timestamp descending.
  /// Ensures the box is open before reading.
  static Future<List<ScanResult>> getAllScansAsync() async {
    if (!Hive.isBoxOpen(_boxName)) {
      await Hive.openBox<ScanResult>(_boxName);
    }
    final box = Hive.box<ScanResult>(_boxName);
    final scans = box.values.toList();
    scans.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return scans;
  }

  /// Retrieves a scan result by its id.
  static ScanResult? getScanById(String id) {
    return _box.get(id);
  }

  /// Deletes a scan result by its id.
  static Future<void> deleteScan(String id) async {
    await _box.delete(id);
  }
}
