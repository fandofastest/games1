import 'dart:convert';
import 'package:flutter/services.dart';
import '../domain/models.dart';

class PuzzleRepository {
  List<Puzzle> _puzzles = [];

  Future<void> loadPuzzles() async {
    try {
      final String response = await rootBundle.loadString('assets/puzzles/puzzles.json');
      final data = await json.decode(response) as List<dynamic>;
      _puzzles = data.map((e) => Puzzle.fromJson(e)).toList();
    } catch (e) {
      // In case no file is present during test
      _puzzles = [];
    }
  }

  List<Puzzle> getPuzzlesByDifficulty(String difficulty) {
    return _puzzles.where((p) => p.difficulty == difficulty).toList();
  }

  Puzzle getDailyChallenge() {
    // Return a random puzzle based on today's date
    final today = DateTime.now();
    final seed = today.year * 10000 + today.month * 100 + today.day;
    if (_puzzles.isEmpty) {
      return const Puzzle(id: 'dummy', size: 4, grid: [], difficulty: 'Medium');
    }
    final index = seed % _puzzles.length;
    return _puzzles[index];
  }
}
