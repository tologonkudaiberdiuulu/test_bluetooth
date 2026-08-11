import 'package:ab_bluetooth/ab_bluetooth.dart';
import 'package:flutter/material.dart';

import 'mock_data.dart';
import 'search_page.dart';

/// Landing screen: a single button that starts peer discovery.
class HomePage extends StatelessWidget {
  const HomePage({super.key, this.bleApi});

  /// Injectable BLE back end (defaults to the plugin's platform back end).
  final BleApi? bleApi;

  void _findUsers(BuildContext context) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => SearchPage(bleApi: bleApi ?? AbBluetooth.instance),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),
              const Icon(Icons.send_rounded, size: 72, color: Color(0xFF12B76A)),
              const SizedBox(height: 16),
              Text('Переводы рядом',
                  style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 8),
              Text(
                'Вы — ${myProfile.username}',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: const Color(0xFF12B76A),
                  ),
                  onPressed: () => _findUsers(context),
                  icon: const Icon(Icons.bluetooth_searching),
                  label: const Text('Найти пользователей',
                      style: TextStyle(fontSize: 16)),
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}
