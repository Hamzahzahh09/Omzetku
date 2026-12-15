import 'package:flutter/material.dart';

/// Settings tab. Content arrives in stages 4, 7, 9, and 10.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: AppBar(title: const Text('Pengaturan')));
  }
}
