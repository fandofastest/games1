import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers.dart';
import '../../domain/models.dart';
import 'game_screen.dart';

class LevelSelectionScreen extends ConsumerWidget {
  final String difficulty;
  const LevelSelectionScreen({Key? key, required this.difficulty}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final puzzleRepo = ref.read(puzzleRepositoryProvider);
    final levels = puzzleRepo.getPuzzlesByDifficulty(difficulty);

    return Scaffold(
      appBar: AppBar(title: Text('$difficulty Levels')),
      body: levels.isEmpty
          ? const Center(child: Text("No levels available"))
          : GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
              ),
              itemCount: levels.length,
              itemBuilder: (context, index) {
                final level = levels[index];
                return ElevatedButton(
                  onPressed: () {
                    ref.read(gameStateProvider.notifier).startGame(level);
                    Navigator.push(context, MaterialPageRoute(builder: (_) => GameScreen()));
                  },
                  child: Text('${index + 1}'),
                );
              },
            ),
    );
  }
}
