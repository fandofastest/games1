import 'package:flutter/foundation.dart';

enum CellColor { none, color1, color2, color3, color4 }

@immutable
class Cell {
  final int row;
  final int col;
  final CellColor color;
  final bool isInitial;

  const Cell({
    required this.row,
    required this.col,
    required this.color,
    this.isInitial = false,
  });

  Cell copyWith({
    int? row,
    int? col,
    CellColor? color,
    bool? isInitial,
  }) {
    return Cell(
      row: row ?? this.row,
      col: col ?? this.col,
      color: color ?? this.color,
      isInitial: isInitial ?? this.isInitial,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Cell &&
        other.row == row &&
        other.col == col &&
        other.color == color &&
        other.isInitial == isInitial;
  }

  @override
  int get hashCode {
    return row.hashCode ^ col.hashCode ^ color.hashCode ^ isInitial.hashCode;
  }
}

@immutable
class Puzzle {
  final String id;
  final int size; // 4, 6, 8
  final List<Cell> grid; // Flat list of cells
  final String difficulty; // Easy, Medium, Hard

  const Puzzle({
    required this.id,
    required this.size,
    required this.grid,
    required this.difficulty,
  });

  Puzzle copyWith({
    String? id,
    int? size,
    List<Cell>? grid,
    String? difficulty,
  }) {
    return Puzzle(
      id: id ?? this.id,
      size: size ?? this.size,
      grid: grid ?? this.grid,
      difficulty: difficulty ?? this.difficulty,
    );
  }

  factory Puzzle.fromJson(Map<String, dynamic> json) {
    int size = json['size'];
    List<dynamic> initialCells = json['initialCells'];
    List<Cell> grid = [];

    for (int i = 0; i < size; i++) {
      for (int j = 0; j < size; j++) {
        var initial = initialCells.firstWhere(
            (c) => c['row'] == i && c['col'] == j,
            orElse: () => null);

        if (initial != null) {
          grid.add(Cell(
            row: i,
            col: j,
            color: CellColor.values[initial['colorIndex']],
            isInitial: true
          ));
        } else {
          grid.add(Cell(row: i, col: j, color: CellColor.none));
        }
      }
    }

    return Puzzle(
      id: json['id'],
      size: size,
      grid: grid,
      difficulty: json['difficulty'],
    );
  }
}

@immutable
class GameSettings {
  final bool soundEnabled;
  final bool vibrationEnabled;
  final bool isDarkMode;
  final bool isPremium;

  const GameSettings({
    this.soundEnabled = true,
    this.vibrationEnabled = true,
    this.isDarkMode = false,
    this.isPremium = false,
  });

  GameSettings copyWith({
    bool? soundEnabled,
    bool? vibrationEnabled,
    bool? isDarkMode,
    bool? isPremium,
  }) {
    return GameSettings(
      soundEnabled: soundEnabled ?? this.soundEnabled,
      vibrationEnabled: vibrationEnabled ?? this.vibrationEnabled,
      isDarkMode: isDarkMode ?? this.isDarkMode,
      isPremium: isPremium ?? this.isPremium,
    );
  }
}

@immutable
class GameState {
  final Puzzle? currentPuzzle;
  final List<Cell> history; // For undo
  final int hintsRemaining;
  final int secondsElapsed;
  final bool isComplete;
  final List<String> errorMessages;
  final Set<int> invalidCellIndices; // Indices in the flat grid list

  const GameState({
    this.currentPuzzle,
    this.history = const [],
    this.hintsRemaining = 3,
    this.secondsElapsed = 0,
    this.isComplete = false,
    this.errorMessages = const [],
    this.invalidCellIndices = const {},
  });

  GameState copyWith({
    Puzzle? currentPuzzle,
    List<Cell>? history,
    int? hintsRemaining,
    int? secondsElapsed,
    bool? isComplete,
    List<String>? errorMessages,
    Set<int>? invalidCellIndices,
  }) {
    return GameState(
      currentPuzzle: currentPuzzle ?? this.currentPuzzle,
      history: history ?? this.history,
      hintsRemaining: hintsRemaining ?? this.hintsRemaining,
      secondsElapsed: secondsElapsed ?? this.secondsElapsed,
      isComplete: isComplete ?? this.isComplete,
      errorMessages: errorMessages ?? this.errorMessages,
      invalidCellIndices: invalidCellIndices ?? this.invalidCellIndices,
    );
  }
}
