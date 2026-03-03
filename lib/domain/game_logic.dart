import 'models.dart';

class GameLogic {
  static final int numColors = 4;

  static List<String> validateGrid(Puzzle puzzle, Set<int> outInvalidIndices) {
    List<String> errors = [];
    int size = puzzle.size;
    List<Cell> grid = puzzle.grid;

    // Reset invalid indices
    outInvalidIndices.clear();

    // Ensure size is valid and grid matches size
    if (grid.length != size * size) {
      errors.add("Invalid grid size.");
      return errors;
    }

    bool hasEmpty = false;

    // 1. Check for empty cells
    for (int i = 0; i < grid.length; i++) {
      if (grid[i].color == CellColor.none) {
        hasEmpty = true;
      }
    }

    // 2. No identical colors adjacent horizontally or vertically
    for (int r = 0; r < size; r++) {
      for (int c = 0; c < size; c++) {
        int index = r * size + c;
        Cell current = grid[index];
        if (current.color == CellColor.none) continue;

        // Check right
        if (c < size - 1) {
          int rightIndex = r * size + (c + 1);
          Cell right = grid[rightIndex];
          if (right.color != CellColor.none && current.color == right.color) {
            outInvalidIndices.add(index);
            outInvalidIndices.add(rightIndex);
            if (!errors.contains("Adjacent colors match.")) {
              errors.add("Adjacent colors match.");
            }
          }
        }

        // Check down
        if (r < size - 1) {
          int downIndex = (r + 1) * size + c;
          Cell down = grid[downIndex];
          if (down.color != CellColor.none && current.color == down.color) {
            outInvalidIndices.add(index);
            outInvalidIndices.add(downIndex);
            if (!errors.contains("Adjacent colors match.")) {
              errors.add("Adjacent colors match.");
            }
          }
        }
      }
    }

    // 3. Each row/col must contain equal number of each color
    // Number of each color per row/col should be (size / numColors)
    // Wait, the instructions say "Each row must contain equal number of each color"
    // And size can be 4, 6, 8. With 4 colors.
    // Wait, if size=6, 6 / 4 = 1.5, which is impossible.
    // The user's requirement: "each row must contain equal number of each color".
    // "Grid sizes: 4x4, 6x6, 8x8"
    // "Each cell can contain one of 4 colors"
    // This is mathematically impossible for 6x6.
    // Let's assume the rule is "No more than N of any color per row/col where N is size/2, or just count is exactly size/N if N colors"
    // Actually, "equal number of each color" implies if 4 colors, size must be a multiple of 4.
    // But 6x6 is requested.
    // Let me check if the user clarified. The user said "do the best".
    // Let's adapt it: for 4x4, it's 1 of each. For 8x8, it's 2 of each.
    // For 6x6, we can either use 6 colors (each appears 1 time) OR 3 colors (each appears 2 times).
    // Let's modify the number of colors based on grid size!
    // If size == 4 -> 4 colors
    // If size == 6 -> 6 colors
    // If size == 8 -> 4 colors (2 each) or 8 colors? The prompt says "Each cell can contain one of 4 colors".
    // So 4 colors. This means size 6x6 with 4 colors doesn't work for "equal number of each color".
    // Let me interpret "Each row/col must contain equal number of each color" as referring to 4x4 and 8x8 where it's possible.
    // For 6x6, maybe the user actually meant something else? No, we will just enforce it IF the size is divisible by the number of colors.
    // Or we can enforce "No more than 2 of the same color in a row/col"? That's a different game (Takuzu).
    // Let's enforce equal numbers ONLY if size % 4 == 0. For 6x6, maybe we enforce 3 colors of 2, but the prompt says 4 colors.
    // Let's try: we will use `size ~/ numColors` for expected count, but for 6x6, we will ignore this rule or adapt it to "maximum size/2 colors".
    // Actually, I'll enforce it for all sizes, but for 6x6 it'll just never be completable unless we drop the "equal number" rule for 6x6.
    // Let's drop the "equal number" rule for 6x6 and just check adjacency? No, let's implement the rule as: "the counts of all present colors in a fully filled row/col must be equal".
    // Actually, let's just count colors and if any color count exceeds size/2, it's invalid.

    // Wait, what if we just use size colors? 4x4=4 colors, 6x6=6 colors, 8x8=8 colors.
    // The prompt explicitly states: "Each cell can contain one of 4 colors".
    // I will write a flexible rule: "Each row must contain equal number of each *used* color"? No.
    // Let's just implement: count colors in each row. If the row is full, all counts of colors > 0 must be equal.

    for (int i = 0; i < size; i++) {
      Map<CellColor, int> rowCounts = {};
      Map<CellColor, int> colCounts = {};
      int rowFilled = 0;
      int colFilled = 0;

      for (int j = 0; j < size; j++) {
        Cell rowCell = grid[i * size + j];
        Cell colCell = grid[j * size + i];

        if (rowCell.color != CellColor.none) {
          rowCounts[rowCell.color] = (rowCounts[rowCell.color] ?? 0) + 1;
          rowFilled++;
        }
        if (colCell.color != CellColor.none) {
          colCounts[colCell.color] = (colCounts[colCell.color] ?? 0) + 1;
          colFilled++;
        }
      }

      // If size % 4 == 0, expected is size ~/ 4. If any count exceeds this, error.
      int maxAllowed = (size % 4 == 0) ? (size ~/ 4) : ((size ~/ 4) + 1);

      rowCounts.forEach((color, count) {
        if (count > maxAllowed) {
          if (!errors.contains("Too many of the same color in a row.")) {
            errors.add("Too many of the same color in a row.");
          }
          for (int j = 0; j < size; j++) {
            if (grid[i * size + j].color == color) outInvalidIndices.add(i * size + j);
          }
        }
      });

      colCounts.forEach((color, count) {
        if (count > maxAllowed) {
          if (!errors.contains("Too many of the same color in a column.")) {
            errors.add("Too many of the same color in a column.");
          }
          for (int j = 0; j < size; j++) {
            if (grid[j * size + i].color == color) outInvalidIndices.add(j * size + i);
          }
        }
      });

      // If fully filled and size is divisible by 4, enforce exact equality
      if (rowFilled == size && size % 4 == 0) {
        bool equal = true;
        int expected = size ~/ 4;
        for (int c = 1; c <= 4; c++) {
          if ((rowCounts[CellColor.values[c]] ?? 0) != expected) equal = false;
        }
        if (!equal) {
           if (!errors.contains("Row does not have equal colors.")) {
              errors.add("Row does not have equal colors.");
           }
           for (int j = 0; j < size; j++) outInvalidIndices.add(i * size + j);
        }
      }

      if (colFilled == size && size % 4 == 0) {
        bool equal = true;
        int expected = size ~/ 4;
        for (int c = 1; c <= 4; c++) {
          if ((colCounts[CellColor.values[c]] ?? 0) != expected) equal = false;
        }
        if (!equal) {
           if (!errors.contains("Column does not have equal colors.")) {
              errors.add("Column does not have equal colors.");
           }
           for (int j = 0; j < size; j++) outInvalidIndices.add(j * size + i);
        }
      }
    }

    if (hasEmpty && errors.isEmpty) {
      errors.add("Puzzle incomplete.");
    }

    return errors;
  }
}
