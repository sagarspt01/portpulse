// =========================
// FILE: lib/models/scan_result.dart
// =========================

class ScanResult {
  final String id;
  final String target;
  final String command;
  final String rawOutput;
  final Map<String, dynamic> parsedResults;
  final DateTime timestamp;

  ScanResult({
    required this.id,
    required this.target,
    required this.command,
    required this.rawOutput,
    required this.parsedResults,
    required this.timestamp,
  });

  ScanResult copyWith({
    String? id,
    String? target,
    String? command,
    String? rawOutput,
    Map<String, dynamic>? parsedResults,
    DateTime? timestamp,
  }) {
    return ScanResult(
      id: id ?? this.id,
      target: target ?? this.target,
      command: command ?? this.command,
      rawOutput: rawOutput ?? this.rawOutput,
      parsedResults: parsedResults ?? this.parsedResults,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  /// Converts the ScanResult instance to JSON map
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'target': target,
      'command': command,
      'rawOutput': rawOutput,
      'parsedResults': parsedResults,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  /// Creates a ScanResult instance from JSON map
  /// Safely converts parsedResults keys to String
  factory ScanResult.fromJson(Map<dynamic, dynamic> json) {
    Map<String, dynamic> parsedResultsSafe = {};

    if (json['parsedResults'] is Map) {
      final rawMap = json['parsedResults'] as Map;
      parsedResultsSafe = rawMap.map(
        (key, value) => MapEntry(key.toString(), value),
      );
    }

    return ScanResult(
      id: json['id']?.toString() ?? '',
      target: json['target']?.toString() ?? '',
      command: json['command']?.toString() ?? '',
      rawOutput: json['rawOutput']?.toString() ?? '',
      parsedResults: parsedResultsSafe,
      timestamp:
          DateTime.tryParse(json['timestamp']?.toString() ?? '') ??
          DateTime.now(),
    );
  }

  @override
  String toString() {
    return 'ScanResult(id: $id, target: $target, command: $command, timestamp: $timestamp)';
  }
}
