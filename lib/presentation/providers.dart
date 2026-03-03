import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/preferences_repository.dart';
import '../data/puzzle_repository.dart';
import '../domain/models.dart';
import '../domain/game_logic.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('SharedPreferences must be overridden in main');
});

final preferencesRepositoryProvider = Provider<PreferencesRepository>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return PreferencesRepository(prefs);
});

final puzzleRepositoryProvider = Provider<PuzzleRepository>((ref) {
  return PuzzleRepository();
});

class SettingsNotifier extends Notifier<GameSettings> {
  @override
  GameSettings build() {
    return ref.watch(preferencesRepositoryProvider).getSettings();
  }

  void toggleSound() {
    state = state.copyWith(soundEnabled: !state.soundEnabled);
    ref.read(preferencesRepositoryProvider).saveSettings(state);
  }

  void toggleVibration() {
    state = state.copyWith(vibrationEnabled: !state.vibrationEnabled);
    ref.read(preferencesRepositoryProvider).saveSettings(state);
  }

  void toggleTheme() {
    state = state.copyWith(isDarkMode: !state.isDarkMode);
    ref.read(preferencesRepositoryProvider).saveSettings(state);
  }

  void setPremium(bool isPremium) {
    state = state.copyWith(isPremium: isPremium);
    ref.read(preferencesRepositoryProvider).saveSettings(state);
  }
}

final settingsProvider = NotifierProvider<SettingsNotifier, GameSettings>(SettingsNotifier.new);

class GameStateNotifier extends Notifier<GameState> {
  Timer? _timer;

  @override
  GameState build() {
    return const GameState();
  }

  void startGame(Puzzle puzzle) {
    _timer?.cancel();
    state = GameState(currentPuzzle: puzzle, hintsRemaining: 3, secondsElapsed: 0);
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!state.isComplete) {
        state = state.copyWith(secondsElapsed: state.secondsElapsed + 1);
      } else {
        timer.cancel();
      }
    });
  }

  void toggleCellColor(int index) {
    if (state.isComplete || state.currentPuzzle == null) return;

    final puzzle = state.currentPuzzle!;
    final cell = puzzle.grid[index];
    if (cell.isInitial) return;

    final history = List<Cell>.from(state.history)..add(cell);

    final nextColor = CellColor.values[(cell.color.index + 1) % CellColor.values.length];
    final updatedCell = cell.copyWith(color: nextColor);

    final updatedGrid = List<Cell>.from(puzzle.grid);
    updatedGrid[index] = updatedCell;

    final updatedPuzzle = puzzle.copyWith(grid: updatedGrid);

    Set<int> invalidIndices = {};
    final errors = GameLogic.validateGrid(updatedPuzzle, invalidIndices);

    final isComplete = errors.isEmpty && !updatedGrid.any((c) => c.color == CellColor.none);

    state = state.copyWith(
      currentPuzzle: updatedPuzzle,
      history: history,
      errorMessages: errors,
      invalidCellIndices: invalidIndices,
      isComplete: isComplete,
    );

    if (isComplete) {
      _timer?.cancel();
    }
  }

  void useHint() {
    if (state.hintsRemaining <= 0 || state.isComplete || state.currentPuzzle == null) return;
    // For simplicity, a hint just decreases the hint count in this basic implementation.
    // A proper hint would resolve one cell. Assuming we have the solution in a full JSON,
    // we could fetch it. Since we just have templates with initials, we can just highlight invalid cells.
    state = state.copyWith(hintsRemaining: state.hintsRemaining - 1);
  }

  void addHints(int count) {
    state = state.copyWith(hintsRemaining: state.hintsRemaining + count);
  }

  void undo() {
    if (state.history.isEmpty || state.isComplete || state.currentPuzzle == null) return;

    final previousCell = state.history.last;
    final newHistory = List<Cell>.from(state.history)..removeLast();

    final updatedGrid = List<Cell>.from(state.currentPuzzle!.grid);
    final index = updatedGrid.indexWhere((c) => c.row == previousCell.row && c.col == previousCell.col);
    if (index != -1) {
      updatedGrid[index] = previousCell;
      final updatedPuzzle = state.currentPuzzle!.copyWith(grid: updatedGrid);

      Set<int> invalidIndices = {};
      final errors = GameLogic.validateGrid(updatedPuzzle, invalidIndices);

      state = state.copyWith(
        currentPuzzle: updatedPuzzle,
        history: newHistory,
        errorMessages: errors,
        invalidCellIndices: invalidIndices,
        isComplete: false,
      );
    }
  }

  void resetGame() {
    if (state.currentPuzzle == null) return;
    _timer?.cancel();
    final initialGrid = state.currentPuzzle!.grid.map((c) => c.isInitial ? c : c.copyWith(color: CellColor.none)).toList();
    state = GameState(
      currentPuzzle: state.currentPuzzle!.copyWith(grid: initialGrid),
      hintsRemaining: state.hintsRemaining,
      secondsElapsed: 0,
    );
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
  }
}

final gameStateProvider = NotifierProvider<GameStateNotifier, GameState>(GameStateNotifier.new);
