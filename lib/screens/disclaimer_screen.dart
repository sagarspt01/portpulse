// =========================
// FILE: lib/screens/disclaimer_screen.dart
// =========================

import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

class DisclaimerScreen extends StatefulWidget {
  const DisclaimerScreen({Key? key}) : super(key: key);

  @override
  State<DisclaimerScreen> createState() => _DisclaimerScreenState();
}

class _DisclaimerScreenState extends State<DisclaimerScreen> {
  bool accepted = false;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAccepted();
  }

  Future<void> _loadAccepted() async {
    final box = await Hive.openBox('app_settings');
    final val = box.get('acceptedDisclaimer', defaultValue: false) as bool;
    if (val) {
      // Already accepted - navigate to home
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/');
      }
    } else {
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> _accept() async {
    final box = await Hive.openBox('app_settings');
    await box.put('acceptedDisclaimer', true);
    if (mounted) {
      Navigator.pushReplacementNamed(context, '/');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      // Show loading spinner while checking acceptance
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Disclaimer')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Important — Legal & Ethical Notice',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            const Expanded(
              child: SingleChildScrollView(
                child: Text(
                  'PortPulse is a network scanning tool that uses Nmap under the hood. Network scanning may be illegal or unethical if performed without explicit permission from the network owner. By using this app you confirm that you have the legal right to scan any target addresses you provide. The authors are not responsible for misuse of the app.\n\nAlways obtain explicit authorization before scanning third-party networks.',
                ),
              ),
            ),
            Row(
              children: [
                Checkbox(
                  value: accepted,
                  onChanged: (v) => setState(() => accepted = v ?? false),
                ),
                const Expanded(
                  child: Text(
                    'I understand the legal and ethical implications.',
                  ),
                ),
              ],
            ),
            ElevatedButton(
              onPressed: accepted ? _accept : null,
              child: const Text('I Accept'),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () {
                // Optional: You can disable skip or keep it as is
                Navigator.pushReplacementNamed(context, '/');
              },
              child: const Text('Skip (not recommended)'),
            ),
          ],
        ),
      ),
    );
  }
}
