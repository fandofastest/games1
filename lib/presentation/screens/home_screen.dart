import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers.dart';
import 'mode_selection_screen.dart';
import 'settings_screen.dart';
import 'game_screen.dart';

class HomeScreen extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('GridMind'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => SettingsScreen())),
          )
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              child: const Text('Play Puzzles', style: TextStyle(fontSize: 20)),
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ModeSelectionScreen())),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              child: const Text('Daily Challenge', style: TextStyle(fontSize: 20)),
              onPressed: () {
                final repo = ref.read(puzzleRepositoryProvider);
                final daily = repo.getDailyChallenge();
                ref.read(gameStateProvider.notifier).startGame(daily);
                Navigator.push(context, MaterialPageRoute(builder: (_) => GameScreen()));
              },
            ),
          ],
        ),
      ),
      bottomNavigationBar: AdBannerWidget(),
    );
  }
}

class AdBannerWidget extends StatefulWidget {
  @override
  _AdBannerWidgetState createState() => _AdBannerWidgetState();
}

class _AdBannerWidgetState extends State<AdBannerWidget> {
  // Mock ad banner logic since google_mobile_ads requires deep setup.
  // In a real scenario we'd use BannerAd from google_mobile_ads
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 50,
      color: Colors.grey.shade300,
      child: const Center(child: Text('Ad Banner Here')),
    );
  }
}
