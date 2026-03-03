import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers.dart';
import 'level_selection_screen.dart';

class ModeSelectionScreen extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Select Mode')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: () => _goToLevels(context, 'Easy'),
              child: const Text('Easy (4x4)'),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: () => _goToLevels(context, 'Medium'),
              child: const Text('Medium (6x6)'),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: () => _goToLevels(context, 'Hard'),
              child: const Text('Hard (8x8)'),
            ),
          ],
        ),
      ),
    );
  }

  void _goToLevels(BuildContext context, String difficulty) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => LevelSelectionScreen(difficulty: difficulty)));
  }
}
