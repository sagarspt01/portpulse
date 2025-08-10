// =========================
// FILE: lib/main.dart
// =========================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/scan_provider.dart';
import 'providers/scan_history_provider.dart';
import 'services/hive_service.dart';
import 'screens/home_screen.dart';
import 'screens/history_screen.dart';
import 'screens/scan_result_screen.dart';
import 'screens/disclaimer_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Pass reset: true here to clear Hive data on app start (for debugging)
  await HiveService.init(reset: true);

  runApp(const PortPulseApp());
}

class PortPulseApp extends StatelessWidget {
  const PortPulseApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ScanProvider()),
        ChangeNotifierProvider(
          create: (_) => ScanHistoryProvider()..loadHistory(),
        ),
      ],
      child: MaterialApp(
        title: 'PortPulse',
        theme: ThemeData(primarySwatch: Colors.indigo),
        initialRoute: '/disclaimer',
        routes: {
          '/': (context) => const HomeScreen(),
          '/history': (context) => const HistoryScreen(),
          '/disclaimer': (context) => const DisclaimerScreen(),
        },
        onGenerateRoute: (settings) {
          if (settings.name == '/result') {
            final args = settings.arguments as Map<String, dynamic>?;
            return MaterialPageRoute(
              builder: (_) => ScanResultScreen(scanResult: args?['scanResult']),
            );
          }
          return null;
        },
      ),
    );
  }
}
