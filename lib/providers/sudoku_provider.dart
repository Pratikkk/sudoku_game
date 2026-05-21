import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/sudoku_board.dart';
import '../services/puzzle_generator.dart';
import '../services/storage_service.dart';

// ─────────────────────────────────────────────
//  Service providers — single shared instances
// ─────────────────────────────────────────────
final storageServiceProvider = Provider<StorageService>((ref) {
  return StorageService();
});

// Placeholder sound service - can be implemented later
class SoundService {
  void dispose() {}
  void hapticSelect() {}
  void playTap() {}
  void playError() {}
  void playWin() {}
  void playGameOver() {}
  void playHint() {}
}

final soundServiceProvider = Provider<SoundService>((ref) {
  final service = SoundService();
  ref.onDispose(() => service.dispose());
  return service;
});

// ─────────────────────────────────────────────
//  Theme provider
// ─────────────────────────────────────────────
final themeProvider = StateNotifierProvider<ThemeNotifier, bool>((ref) {
  return ThemeNotifier(ref.read(storageServiceProvider));
});

class ThemeNotifier extends StateNotifier<bool> {
  final StorageService _storage;

  ThemeNotifier(this._storage) : super(false) {
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    state = await _storage.loadTheme();
  }

  Future<void> toggle() async {
    state = !state;
    await _storage.saveTheme(state);
  }
}

// ─────────────────────────────────────────────
//  Sound toggle provider
// ─────────────────────────────────────────────
final soundEnabledProvider = StateProvider<bool>((ref) => true);

// ─────────────────────────────────────────────
//  High scores provider
// ─────────────────────────────────────────────
final highScoresProvider = FutureProvider<List<HighScore>>((ref) async {
  final storage = ref.read(storageServiceProvider);
  return storage.loadHighScores();
});

// ─────────────────────────────────────────────
//  Daily challenge completed provider
// ─────────────────────────────────────────────
final dailyCompletedProvider = FutureProvider<bool>((ref) async {
  final storage = ref.read(storageServiceProvider);
  return storage.hasDailyBeenCompletedToday();
});

// ─────────────────────────────────────────────
//  Game provider — all game logic lives here
// ─────────────────────────────────────────────
final gameProvider = StateNotifierProvider<GameNotifier, GameState?>((ref) {
  return GameNotifier(
    ref.read(storageServiceProvider),
    ref.read(soundServiceProvider),
    ref,
  );
});

// Maximum undo history size to prevent memory issues
const _maxUndoHistorySize = 20;

class GameNotifier extends StateNotifier<GameState?> {
  final StorageService _storage;
  final SoundService _sound;
  final Ref _ref;
  Timer? _timer;

  GameNotifier(this._storage, this._sound, this._ref) : super(null);

  // ── Start a regular new game ──────────────────
  void startNewGame(Difficulty difficulty) {
    _stopTimer();
    final board = PuzzleGenerator().generate(difficulty);
    state = GameState(board: board, isDailyChallenge: false);
    _startTimer();
    _saveGame();
  }

  // ── Start daily challenge ─────────────────────
  // PuzzleGenerator.daily() uses today's date as seed
  // so every player gets the same puzzle today
  void startDailyChallenge() {
    _stopTimer();
    final board = PuzzleGenerator.daily().generate(Difficulty.medium);
    state = GameState(board: board, isDailyChallenge: true);
    _startTimer();
    _saveGame();
  }

  // ── Load saved game ───────────────────────────
  Future<void> loadSavedGame() async {
    final saved = await _storage.loadGame();
    if (saved != null) {
      state = saved;
      if (!saved.isCompleted && !saved.isGameOver) _startTimer();
    }
  }

  // ── Select a cell ─────────────────────────────
  void selectCell(int row, int col) {
    if (state == null) return;
    _sound.hapticSelect();
    state = state!.copyWith(selectedRow: row, selectedCol: col);
  }

  // ── Enter a number ────────────────────────────
  void enterNumber(int number) {
    if (state == null || !state!.hasSelection) return;
    if (state!.isGameOver || state!.isCompleted) return;

    final cell = state!.selectedCell!;
    if (cell.isFixed) return;

    // Push to undo stack before modifying, limit history size
    final history = state!.undoHistory.length >= _maxUndoHistorySize
        ? [...state!.undoHistory.sublist(1), state!.board.copyWith()]
        : [...state!.undoHistory, state!.board.copyWith()];

    // Note mode — toggle pencil marks
    if (state!.isNoteMode && number != 0) {
      final newNotes = Set<int>.from(cell.notes);
      newNotes.contains(number) ? newNotes.remove(number) : newNotes.add(number);

      final updatedCells = state!.board.cells.map((c) {
        if (c.row == cell.row && c.col == cell.col) {
          return c.copyWith(notes: newNotes, value: 0);
        }
        return c;
      }).toList();

      state = state!.copyWith(
        board: SudokuBoard(cells: updatedCells, difficulty: state!.board.difficulty),
        undoHistory: history,
      );
      _sound.playTap();
      _saveGame();
      return;
    }

    // Normal mode — place number
    final updatedCells = state!.board.cells.map((c) {
      if (c.row == cell.row && c.col == cell.col) {
        return c.copyWith(value: number, notes: {});
      }
      return c;
    }).toList();

    final validatedCells = _validateBoard(updatedCells);
    final newBoard = SudokuBoard(
      cells: validatedCells,
      difficulty: state!.board.difficulty,
    );

    // Check if the placed number caused an error
    final placedCell = newBoard.cellAt(cell.row, cell.col);
    final isWrongMove = number != 0 && placedCell.isError;

    int newMistakes = state!.mistakes;
    bool newGameOver = false;

    if (isWrongMove) {
      newMistakes = state!.mistakes + 1;
      newGameOver = newMistakes >= state!.maxMistakes;
      _sound.playError();
    } else if (number != 0) {
      _sound.playTap();
    }

    final isNowCompleted = !newGameOver && newBoard.isSolved;

    state = state!.copyWith(
      board: newBoard,
      undoHistory: history,
      mistakes: newMistakes,
      isGameOver: newGameOver,
      isCompleted: isNowCompleted,
    );

    if (isNowCompleted) {
      _stopTimer();
      _sound.playWin();
      _handleCompletion();
    } else if (newGameOver) {
      _stopTimer();
      _sound.playGameOver();
    } else {
      _saveGame();
    }
  }

  // ── Handle win: save high score + daily mark ──
  Future<void> _handleCompletion() async {
    if (state == null) return;

    final score = HighScore(
      difficulty: state!.board.difficulty,
      seconds: state!.elapsedSeconds,
      date: DateTime.now(),
    );
    await _storage.saveHighScore(score);

    if (state!.isDailyChallenge) {
      await _storage.markDailyCompleted();
      _ref.invalidate(dailyCompletedProvider);
    }

    _ref.invalidate(highScoresProvider);
    await _storage.clearGame();
  }

  // ── Erase ──────────────────────────────────────
  void eraseCell() => enterNumber(0);

  // ── Undo ──────────────────────────────────────
  void undo() {
    if (state == null || state!.undoHistory.isEmpty) return;

    final history = List<SudokuBoard>.from(state!.undoHistory);
    final previousBoard = history.removeLast();

    // If undoing fixed a mistake, reduce mistake counter
    final currentErrors = state!.board.cells.where((c) => c.isError).length;
    final previousErrors = previousBoard.cells.where((c) => c.isError).length;
    final mistakeDelta = previousErrors < currentErrors ? -1 : 0;

    state = state!.copyWith(
      board: previousBoard,
      undoHistory: history,
      mistakes: (state!.mistakes + mistakeDelta).clamp(0, state!.maxMistakes),
      isGameOver: false,
    );
    _sound.hapticSelect();
    _saveGame();
  }

  // ── Toggle note mode ───────────────────────────
  void toggleNoteMode() {
    if (state == null) return;
    state = state!.copyWith(isNoteMode: !state!.isNoteMode);
  }

  // ── Hint ──────────────────────────────────────
  void useHint() {
    if (state == null || !state!.hasSelection) return;
    if (state!.hintsRemaining <= 0) return;

    final cell = state!.selectedCell!;
    if (cell.isFixed || cell.value != 0) return;

    final hintValue = PuzzleGenerator.getHintForCell(
      state!.board.cells,
      cell.row,
      cell.col,
    );
    if (hintValue == null) return;

    final history = [...state!.undoHistory, state!.board.copyWith()];

    final updatedCells = state!.board.cells.map((c) {
      if (c.row == cell.row && c.col == cell.col) {
        return c.copyWith(value: hintValue, isFixed: true, notes: {});
      }
      return c;
    }).toList();

    final validatedCells = _validateBoard(updatedCells);
    final newBoard = SudokuBoard(
      cells: validatedCells,
      difficulty: state!.board.difficulty,
    );

    state = state!.copyWith(
      board: newBoard,
      hintsRemaining: state!.hintsRemaining - 1,
      undoHistory: history,
      isCompleted: newBoard.isSolved,
    );

    _sound.playHint();

    if (newBoard.isSolved) {
      _stopTimer();
      _sound.playWin();
      _handleCompletion();
    } else {
      _saveGame();
    }
  }

  // ── Pause / resume ────────────────────────────
  void togglePause() {
    if (state == null) return;
    if (state!.isPaused) {
      state = state!.copyWith(isPaused: false);
      _startTimer();
    } else {
      state = state!.copyWith(isPaused: true);
      _stopTimer();
    }
  }

  // ── Timer ─────────────────────────────────────
  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (state != null && !state!.isPaused) {
        state = state!.copyWith(elapsedSeconds: state!.elapsedSeconds + 1);
      }
    });
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
  }

  // ── Validate board ────────────────────────────
  List<SudokuCell> _validateBoard(List<SudokuCell> cells) {
    return cells.map((cell) {
      if (cell.value == 0) return cell.copyWith(isError: false);
      final valid = PuzzleGenerator.isValidMove(
          cells, cell.row, cell.col, cell.value);
      return cell.copyWith(isError: !valid);
    }).toList();
  }

  // Batch save to reduce I/O operations
  Future<void> _saveGame() async {
    if (state != null) await _storage.saveGame(state!);
  }

  @override
  void dispose() {
    _stopTimer();
    super.dispose();
  }
}
