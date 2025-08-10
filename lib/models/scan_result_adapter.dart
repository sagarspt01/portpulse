import 'package:hive/hive.dart';
import 'scan_result.dart';

class ScanResultAdapter extends TypeAdapter<ScanResult> {
  @override
  final int typeId = 0;

  @override
  ScanResult read(BinaryReader reader) {
    final id = reader.readString();
    final target = reader.readString();
    final command = reader.readString();
    final rawOutput = reader.readString();

    // Safely read parsedResults
    final dynamic rawMap = reader.read();
    Map<String, dynamic> parsedResults = {};
    if (rawMap is Map) {
      parsedResults = Map<String, dynamic>.from(
        rawMap.map((key, value) => MapEntry(key.toString(), value)),
      );
    } // else keep empty map to avoid crashes on corrupt data

    final timestamp = reader.read() as DateTime;

    return ScanResult(
      id: id,
      target: target,
      command: command,
      rawOutput: rawOutput,
      parsedResults: parsedResults,
      timestamp: timestamp,
    );
  }

  @override
  void write(BinaryWriter writer, ScanResult obj) {
    writer.writeString(obj.id);
    writer.writeString(obj.target);
    writer.writeString(obj.command);
    writer.writeString(obj.rawOutput);
    writer.write(obj.parsedResults); // Correct to use write()
    writer.write(obj.timestamp);
  }
}
