import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers.dart';

class SettingsScreen extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text('Sound'),
            value: settings.soundEnabled,
            onChanged: (val) => notifier.toggleSound(),
          ),
          SwitchListTile(
            title: const Text('Vibration'),
            value: settings.vibrationEnabled,
            onChanged: (val) => notifier.toggleVibration(),
          ),
          SwitchListTile(
            title: const Text('Dark Mode'),
            value: settings.isDarkMode,
            onChanged: (val) => notifier.toggleTheme(),
          ),
          ListTile(
            title: const Text('Remove Ads'),
            trailing: settings.isPremium ? const Icon(Icons.check, color: Colors.green) : const Icon(Icons.shopping_cart),
            onTap: () {
              if (!settings.isPremium) {
                 notifier.setPremium(true);
                 ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Ads removed!')));
              }
            },
          )
        ],
      ),
    );
  }
}
