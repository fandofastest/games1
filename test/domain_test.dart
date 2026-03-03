import 'package:flutter_test/flutter_test.dart';
import 'package:gridmind/domain/models.dart';
import 'package:gridmind/domain/game_logic.dart';

void main() {
  test('Game logic correctly identifies invalid adjacencies', () {
    List<Cell> grid = [];
    for (int i = 0; i < 4; i++) {
      for (int j = 0; j < 4; j++) {
        // First row has 2 adjacent color1s
        if (i == 0 && (j == 0 || j == 1)) {
          grid.add(Cell(row: i, col: j, color: CellColor.color1));
        } else {
          grid.add(Cell(row: i, col: j, color: CellColor.none));
        }
      }
    }

    Puzzle p = Puzzle(id: '1', size: 4, difficulty: 'Easy', grid: grid);
    Set<int> invalid = {};
    List<String> errors = GameLogic.validateGrid(p, invalid);

    expect(errors.contains("Adjacent colors match."), isTrue);
    expect(invalid.contains(0), isTrue);
    expect(invalid.contains(1), isTrue);
  });
}
