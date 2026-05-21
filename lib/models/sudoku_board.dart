// ─────────────────────────────────────────────
//  SudokuCell — represents one cell on the board
// ─────────────────────────────────────────────
class SudokuCell {
  final int row;
  final int col;

  int value;           // 0 = empty, 1–9 = filled
  bool isFixed;        // true = pre-filled by puzzle (cannot be edited)
  bool isError;        // true = conflicts with another cell
  Set<int> notes;      // pencil marks (small numbers)

  SudokuCell({
    required this.row,
    required this.col,
    this.value = 0,
    this.isFixed = false,
    this.isError = false,
    Set<int>? notes,
  }) : notes = notes ?? {};

  // Creates a copy with optional overrides — needed by Riverpod (immutable updates)
  SudokuCell copyWith({
    int? value,
    bool? isFixed,
    bool? isError,
    Set<int>? notes,
  }) {
    return SudokuCell(
      row: row,
      col: col,
      value: value ?? this.value,
      isFixed: isFixed ?? this.isFixed,
      isError: isError ?? this.isError,
      notes: notes ?? Set.from(this.notes),
    );
  }

  // Serialize to JSON for saving to device storage
  Map<String, dynamic> toJson() => {
    'row': row,
    'col': col,
    'value': value,
    'isFixed': isFixed,
    'isError': isError,
    'notes': notes.toList(),
  };

  factory SudokuCell.fromJson(Map<String, dynamic> json) => SudokuCell(
    row: json['row'],
    col: json['col'],
    value: json['value'],
    isFixed: json['isFixed'],
    isError: json['isError'],
    notes: Set<int>.from(json['notes']),
  );
}

// ─────────────────────────────────────────────
//  Difficulty enum
// ─────────────────────────────────────────────
enum Difficulty {
  easy,
  medium,
  hard;

  String get label => switch (this) {
    Difficulty.easy   => 'Easy',
    Difficulty.medium => 'Medium',
    Difficulty.hard   => 'Hard',
  };

  // How many cells to REMOVE from a solved board
  int get cellsToRemove => switch (this) {
    Difficulty.easy   => 36,
    Difficulty.medium => 46,
    Difficulty.hard   => 52,
  };

  String get description => switch (this) {
    Difficulty.easy   => 'Great for beginners',
    Difficulty.medium => 'A balanced challenge',
    Difficulty.hard   => 'For seasoned solvers',
  };
}

// ─────────────────────────────────────────────
//  SudokuBoard — the full 9x9 grid
// ─────────────────────────────────────────────
class SudokuBoard {
  // 9x9 grid stored as a flat list of 81 cells
  final List<SudokuCell> cells;
  final Difficulty difficulty;

  SudokuBoard({required this.cells, required this.difficulty});

  // Access a cell by row and column (0-indexed)
  SudokuCell cellAt(int row, int col) => cells[row * 9 + col];

  // Check if all cells are filled correctly
  bool get isSolved {
    return cells.every((cell) => cell.value != 0 && !cell.isError);
  }

  // Count how many cells are still empty
  int get emptyCellCount => cells.where((c) => c.value == 0).length;

  // Create a deep copy of the board (used for undo history)
  SudokuBoard copyWith({List<SudokuCell>? cells}) {
    return SudokuBoard(
      cells: cells ?? this.cells.map((c) => c.copyWith()).toList(),
      difficulty: difficulty,
    );
  }

  // Serialize entire board to JSON
  Map<String, dynamic> toJson() => {
    'cells': cells.map((c) => c.toJson()).toList(),
    'difficulty': difficulty.name,
  };

  factory SudokuBoard.fromJson(Map<String, dynamic> json) => SudokuBoard(
    cells: (json['cells'] as List)
        .map((c) => SudokuCell.fromJson(c))
        .toList(),
    difficulty: Difficulty.values.firstWhere((d) => d.name == json['difficulty']),
  );
}

// ─────────────────────────────────────────────
//  HighScore — best time for a difficulty
// ─────────────────────────────────────────────
class HighScore {
  final Difficulty difficulty;
  final int seconds;    // best time in seconds
  final DateTime date;

  HighScore({
    required this.difficulty,
    required this.seconds,
    required this.date,
  });

  String get timeDisplay {
    final m = (seconds ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  Map<String, dynamic> toJson() => {
    'difficulty': difficulty.name,
    'seconds': seconds,
    'date': date.toIso8601String(),
  };

  factory HighScore.fromJson(Map<String, dynamic> json) => HighScore(
    difficulty: Difficulty.values.firstWhere((d) => d.name == json['difficulty']),
    seconds: json['seconds'],
    date: DateTime.parse(json['date']),
  );
}

// ─────────────────────────────────────────────
//  GameState — everything about a game session
// ─────────────────────────────────────────────
class GameState {
  final SudokuBoard board;
  final int? selectedRow;
  final int? selectedCol;
  final int hintsRemaining;
  final int elapsedSeconds;
  final bool isPaused;
  final bool isCompleted;
  final bool isNoteMode;
  final List<SudokuBoard> undoHistory;

  // New fields
  final int mistakes;           // how many wrong moves made
  final int maxMistakes;        // game over threshold (3)
  final bool isGameOver;        // true when mistakes == maxMistakes
  final bool isDailyChallenge;  // true if this is today's daily puzzle

  static const defaultMaxMistakes = 3;

  const GameState({
    required this.board,
    this.selectedRow,
    this.selectedCol,
    this.hintsRemaining = 3,
    this.elapsedSeconds = 0,
    this.isPaused = false,
    this.isCompleted = false,
    this.isNoteMode = false,
    this.undoHistory = const [],
    this.mistakes = 0,
    this.maxMistakes = defaultMaxMistakes,
    this.isGameOver = false,
    this.isDailyChallenge = false,
  });

  bool get hasSelection => selectedRow != null && selectedCol != null;

  SudokuCell? get selectedCell =>
      hasSelection ? board.cellAt(selectedRow!, selectedCol!) : null;

  // Format timer as MM:SS
  String get timerDisplay {
    final m = (elapsedSeconds ~/ 60).toString().padLeft(2, '0');
    final s = (elapsedSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  GameState copyWith({
    SudokuBoard? board,
    int? selectedRow,
    int? selectedCol,
    bool clearSelection = false,
    int? hintsRemaining,
    int? elapsedSeconds,
    bool? isPaused,
    bool? isCompleted,
    bool? isNoteMode,
    List<SudokuBoard>? undoHistory,
    int? mistakes,
    int? maxMistakes,
    bool? isGameOver,
    bool? isDailyChallenge,
  }) {
    return GameState(
      board: board ?? this.board,
      selectedRow: clearSelection ? null : (selectedRow ?? this.selectedRow),
      selectedCol: clearSelection ? null : (selectedCol ?? this.selectedCol),
      hintsRemaining: hintsRemaining ?? this.hintsRemaining,
      elapsedSeconds: elapsedSeconds ?? this.elapsedSeconds,
      isPaused: isPaused ?? this.isPaused,
      isCompleted: isCompleted ?? this.isCompleted,
      isNoteMode: isNoteMode ?? this.isNoteMode,
      undoHistory: undoHistory ?? this.undoHistory,
      mistakes: mistakes ?? this.mistakes,
      maxMistakes: maxMistakes ?? this.maxMistakes,
      isGameOver: isGameOver ?? this.isGameOver,
      isDailyChallenge: isDailyChallenge ?? this.isDailyChallenge,
    );
  }
}
