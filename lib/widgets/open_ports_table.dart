// lib/widgets/open_ports_table.dart
import 'package:flutter/material.dart';

class OpenPortsTable extends StatelessWidget {
  /// List of ports info maps, expected keys:
  /// - 'port': int or String (port number)
  /// - 'state': String (e.g. 'open')
  /// - 'service': String (e.g. 'http')
  final List<Map<String, dynamic>> ports;

  const OpenPortsTable({Key? key, required this.ports}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (ports.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Text(
            'No open ports found.',
            style: TextStyle(fontStyle: FontStyle.italic),
          ),
        ),
      );
    }

    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Padding(
            padding: EdgeInsets.all(12.0),
            child: Text(
              'Open Ports',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
          ),
          const Divider(height: 1),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columnSpacing: 24,
              columns: const [
                DataColumn(label: Text('Port')),
                DataColumn(label: Text('State')),
                DataColumn(label: Text('Service')),
              ],
              rows: ports.map((portInfo) {
                final port = portInfo['port']?.toString() ?? '—';
                final state = portInfo['state']?.toString() ?? '—';
                final service = portInfo['service']?.toString() ?? '—';

                return DataRow(
                  cells: [
                    DataCell(Text(port)),
                    DataCell(Text(state)),
                    DataCell(Text(service)),
                  ],
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
