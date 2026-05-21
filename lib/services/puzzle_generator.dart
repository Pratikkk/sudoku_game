import 'dart:math';
import '../models/sudoku_board.dart';

// ─────────────────────────────────────────────
//  PuzzleGenerator
//  1. Fills a blank board using backtracking
//  2. Removes cells based on difficulty
//  3. Returns a SudokuBoard ready to play
// ─────────────────────────────────────────────
class PuzzleGenerator {
  final Random _random;

  // Default constructor — random puzzle each time
  PuzzleGenerator() : _random = Random();

  // Seeded constructor — same puzzle for the same seed
  // Used for daily challenge: seed = YYYYMMDD integer
  PuzzleGenerator.seeded(int seed) : _random = Random(seed);

  // ── Daily puzzle factory ──────────────────────
  // Converts today's date to an integer seed → same puzzle for everyone today
  factory PuzzleGenerator.daily() {
    final now = DateTime.now();
    // e.g. 20260521 — changes every day at midnight
    final seed = now.year * 10000 + now.month * 100 + now.day;
    return PuzzleGenerator.seeded(seed);
  }

  SudokuBoard generate(Difficulty difficulty) {
    // Step 1: Create a solved 9x9 grid
    final solution = List.filled(81, 0);
    _fillBoard(solution);

    // Step 2: Copy solution and remove cells to create the puzzle
    final puzzle = List<int>.from(solution);
    _removeCells(puzzle, difficulty.cellsToRemove);

    // Step 3: Convert to SudokuCell list
    final cells = List.generate(81, (index) {
      final row = index ~/ 9;
      final col = index % 9;
      final value = puzzle[index];
      return SudokuCell(
        row: row,
        col: col,
        value: value,
        isFixed: value != 0, // pre-filled cells are fixed (not editable)
      );
    });

    return SudokuBoard(cells: cells, difficulty: difficulty);
  }

  // ── Backtracking solver ──────────────────────
  // Tries numbers 1-9 in random order for each empty cell.
  // If a number is valid, place it and recurse.
  // If stuck, backtrack and try next number.
  bool _fillBoard(List<int> board) {
    final emptyIndex = board.indexOf(0);
    if (emptyIndex == -1) return true; // no empty cells = solved

    final numbers = [1, 2, 3, 4, 5, 6, 7, 8, 9]..shuffle(_random);

    for (final num in numbers) {
      final row = emptyIndex ~/ 9;
      final col = emptyIndex % 9;

      if (_isValidPlacement(board, row, col, num)) {
        board[emptyIndex] = num;
        if (_fillBoard(board)) return true;
        board[emptyIndex] = 0; // backtrack
      }
    }

    return false; // trigger backtrack in parent call
  }

  // ── Remove cells from a solved board ────────
  void _removeCells(List<int> board, int count) {
    final indices = List.generate(81, (i) => i)..shuffle(_random);
    int removed = 0;

    for (final index in indices) {
      if (removed >= count) break;
      if (board[index] != 0) {
        board[index] = 0;
        removed++;
      }
    }
  }

  // ── Validation ───────────────────────────────
  // Checks if placing 'num' at (row, col) breaks any Sudoku rule
  bool _isValidPlacement(List<int> board, int row, int col, int num) {
    // Check row
    for (int c = 0; c < 9; c++) {
      if (board[row * 9 + c] == num) return false;
    }

    // Check column
    for (int r = 0; r < 9; r++) {
      if (board[r * 9 + col] == num) return false;
    }

    // Check 3x3 box
    // Find the top-left corner of this cell's box
    final boxRow = (row ~/ 3) * 3;
    final boxCol = (col ~/ 3) * 3;
    for (int r = boxRow; r < boxRow + 3; r++) {
      for (int c = boxCol; c < boxCol + 3; c++) {
        if (board[r * 9 + c] == num) return false;
      }
    }

    return true;
  }

  // ── Public validation for game logic ─────────
  // Used by the provider to highlight errors after each input
  static bool isValidMove(List<SudokuCell> cells, int row, int col, int value) {
    if (value == 0) return true;

    for (final cell in cells) {
      if (cell.value != value) continue;
      if (cell.row == row && cell.col == col) continue; // skip self

      // Same row
      if (cell.row == row) return false;

      // Same column
      if (cell.col == col) return false;

      // Same 3x3 box
      if ((cell.row ~/ 3) == (row ~/ 3) && (cell.col ~/ 3) == (col ~/ 3)) {
        return false;
      }
    }

    return true;
  }

  // ── Hint: find the correct value for a cell ──
  // We re-solve the current board state to find the answer
  static int? getHintForCell(List<SudokuCell> cells, int row, int col) {
    final boardCopy = List<int>.filled(81, 0);

    // Fill in all current fixed values
    for (final cell in cells) {
      if (cell.isFixed) {
        boardCopy[cell.row * 9 + cell.col] = cell.value;
      }
    }

    // Solve from fixed values only
    final generator = PuzzleGenerator();
    final solution = List<int>.from(boardCopy);
    generator._fillBoard(solution);

    return solution[row * 9 + col];
  }
}
