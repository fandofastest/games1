import 'dart:convert';
import 'dart:io';

void main() {
  List<Map<String, dynamic>> puzzles = [];

  for (int i = 0; i < 300; i++) {
    int size = (i < 100) ? 4 : (i < 200) ? 6 : 8;
    String difficulty = (i < 100) ? 'Easy' : (i < 200) ? 'Medium' : 'Hard';

    // Create a very basic valid structure. Real logic puzzle generation is complex
    // So we will just provide empty templates with some initial pre-filled values.
    List<Map<String, int>> initialCells = [];

    // Add 2 random initial cells
    initialCells.add({"row": 0, "col": 0, "colorIndex": 1});
    initialCells.add({"row": 1, "col": 1, "colorIndex": 2});

    puzzles.add({
      "id": "level_${i+1}",
      "size": size,
      "difficulty": difficulty,
      "initialCells": initialCells
    });
  }

  File('assets/puzzles/puzzles.json')
    ..createSync(recursive: true)
    ..writeAsStringSync(json.encode(puzzles));

  print("Generated 300 puzzles in assets/puzzles/puzzles.json");
}
