import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers.dart';
import '../../domain/models.dart';
import 'dart:math';

class GameScreen extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gameState = ref.watch(gameStateProvider);
    final notifier = ref.read(gameStateProvider.notifier);

    if (gameState.currentPuzzle == null) {
      return Scaffold(appBar: AppBar(), body: const Center(child: Text('No Puzzle Loaded')));
    }

    final puzzle = gameState.currentPuzzle!;

    if (gameState.isComplete) {
       WidgetsBinding.instance.addPostFrameCallback((_) {
          _showResultDialog(context, gameState);
       });
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Puzzle: ${puzzle.id} - ${gameState.secondsElapsed}s'),
        actions: [
          IconButton(
            icon: const Icon(Icons.undo),
            onPressed: notifier.undo,
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: notifier.resetGame,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            if (gameState.errorMessages.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(8.0),
                color: Colors.red.shade100,
                child: Text(
                  gameState.errorMessages.join('\n'),
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            const SizedBox(height: 16),
            Expanded(
              child: Center(
                child: AspectRatio(
                  aspectRatio: 1.0,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final width = constraints.maxWidth;
                      final cellSize = width / puzzle.size;
                      return GestureDetector(
                        onTapUp: (details) {
                          final localPos = details.localPosition;
                          final col = (localPos.dx / cellSize).floor();
                          final row = (localPos.dy / cellSize).floor();

                          if (row >= 0 && row < puzzle.size && col >= 0 && col < puzzle.size) {
                             int index = row * puzzle.size + col;
                             notifier.toggleCellColor(index);
                          }
                        },
                        child: CustomPaint(
                          size: Size(width, width),
                          painter: GridPainter(
                            puzzle: puzzle,
                            invalidIndices: gameState.invalidCellIndices,
                          ),
                        ),
                      );
                    }
                  ),
                ),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton.icon(
                  icon: const Icon(Icons.lightbulb),
                  label: Text('Hints (${gameState.hintsRemaining})'),
                  onPressed: notifier.useHint,
                ),
                const SizedBox(width: 10),
                ElevatedButton.icon(
                  icon: const Icon(Icons.video_library),
                  label: const Text('Get Hint'),
                  onPressed: () {
                    // In a real app we would load and show rewarded ad here.
                    // AdManager.showRewardedAd(onEarned: () => notifier.addHints(1));
                    notifier.addHints(1);
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Ad watched, +1 Hint!')));
                  },
                )
              ],
            )
          ],
        ),
      ),
    );
  }

  void _showResultDialog(BuildContext context, GameState state) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: const Text('Puzzle Solved!'),
        content: Text('Time: ${state.secondsElapsed} seconds\n\nStars: 3 ⭐⭐⭐'),
        actions: [
          TextButton(
            child: const Text('Back to Home'),
            onPressed: () {
               Navigator.pop(context); // close dialog
               Navigator.pop(context); // close game screen
            },
          )
        ],
      )
    );
  }
}

class GridPainter extends CustomPainter {
  final Puzzle puzzle;
  final Set<int> invalidIndices;

  GridPainter({required this.puzzle, required this.invalidIndices});

  @override
  void paint(Canvas canvas, Size size) {
    final cellSize = size.width / puzzle.size;
    final paint = Paint();

    // Draw cells
    for (int i = 0; i < puzzle.grid.length; i++) {
      final cell = puzzle.grid[i];
      final rect = Rect.fromLTWH(cell.col * cellSize, cell.row * cellSize, cellSize, cellSize);

      if (cell.color != CellColor.none) {
        paint.color = _getColor(cell.color);
        paint.style = PaintingStyle.fill;
        canvas.drawRRect(RRect.fromRectAndRadius(rect.deflate(2), const Radius.circular(8)), paint);
      }

      if (cell.isInitial) {
        paint.color = Colors.black;
        paint.style = PaintingStyle.stroke;
        paint.strokeWidth = 2;
        canvas.drawRRect(RRect.fromRectAndRadius(rect.deflate(4), const Radius.circular(6)), paint);
      }

      if (invalidIndices.contains(i)) {
        paint.color = Colors.red.withOpacity(0.5);
        paint.style = PaintingStyle.fill;
        canvas.drawRRect(RRect.fromRectAndRadius(rect.deflate(2), const Radius.circular(8)), paint);
      }

      paint.color = Colors.grey.shade300;
      paint.style = PaintingStyle.stroke;
      paint.strokeWidth = 1;
      canvas.drawRRect(RRect.fromRectAndRadius(rect.deflate(2), const Radius.circular(8)), paint);
    }
  }

  Color _getColor(CellColor color) {
    switch (color) {
      case CellColor.color1: return Colors.blueAccent;
      case CellColor.color2: return Colors.orangeAccent;
      case CellColor.color3: return Colors.greenAccent;
      case CellColor.color4: return Colors.purpleAccent;
      default: return Colors.transparent;
    }
  }

  @override
  bool shouldRepaint(covariant GridPainter oldDelegate) {
    return oldDelegate.puzzle != puzzle || oldDelegate.invalidIndices != invalidIndices;
  }
}
