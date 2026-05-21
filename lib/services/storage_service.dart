import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/sudoku_board.dart';

// ─────────────────────────────────────────────
//  StorageService
//  Saves and loads game state, high scores,
//  daily puzzle progress, and theme preference
// ─────────────────────────────────────────────
class StorageService {
  static const _boardKey        = 'sudoku_board';
  static const _timerKey        = 'sudoku_timer';
  static const _hintsKey        = 'sudoku_hints';
  static const _mistakesKey     = 'sudoku_mistakes';
  static const _isDailyKey      = 'sudoku_is_daily';
  static const _themeKey        = 'sudoku_dark_mode';
  static const _highScoresKey   = 'sudoku_high_scores';
  static const _dailyDateKey    = 'sudoku_daily_date';
  static const _dailyDoneKey    = 'sudoku_daily_done';

  // ── Save current game ─────────────────────────
  Future<void> saveGame(GameState state) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_boardKey, jsonEncode(state.board.toJson()));
    await prefs.setInt(_timerKey, state.elapsedSeconds);
    await prefs.setInt(_hintsKey, state.hintsRemaining);
    await prefs.setInt(_mistakesKey, state.mistakes);
    await prefs.setBool(_isDailyKey, state.isDailyChallenge);
  }

  // ── Load saved game ───────────────────────────
  Future<GameState?> loadGame() async {
    final prefs = await SharedPreferences.getInstance();
    final boardJson = prefs.getString(_boardKey);
    if (boardJson == null) return null;

    try {
      final board     = SudokuBoard.fromJson(jsonDecode(boardJson));
      final timer     = prefs.getInt(_timerKey) ?? 0;
      final hints     = prefs.getInt(_hintsKey) ?? 3;
      final mistakes  = prefs.getInt(_mistakesKey) ?? 0;
      final isDaily   = prefs.getBool(_isDailyKey) ?? false;

      return GameState(
        board: board,
        elapsedSeconds: timer,
        hintsRemaining: hints,
        mistakes: mistakes,
        isDailyChallenge: isDaily,
      );
    } catch (_) {
      await clearGame();
      return null;
    }
  }

  // ── Clear saved game ──────────────────────────
  Future<void> clearGame() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_boardKey);
    await prefs.remove(_timerKey);
    await prefs.remove(_hintsKey);
    await prefs.remove(_mistakesKey);
    await prefs.remove(_isDailyKey);
  }

  // ── High scores ───────────────────────────────
  // Stored as a JSON list of HighScore objects
  Future<List<HighScore>> loadHighScores() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_highScoresKey);
    if (raw == null) return [];
    try {
      final list = jsonDecode(raw) as List;
      return list.map((e) => HighScore.fromJson(e)).toList();
    } catch (_) {
      return [];
    }
  }

  // Save a new score — only keep the best time per difficulty
  Future<void> saveHighScore(HighScore score) async {
    final prefs = await SharedPreferences.getInstance();
    final scores = await loadHighScores();

    // Check if this is better than the existing best for this difficulty
    final existing = scores.where((s) => s.difficulty == score.difficulty);
    if (existing.isNotEmpty && existing.first.seconds <= score.seconds) {
      return; // not a new best — don't save
    }

    // Remove old score for this difficulty, add new best
    scores.removeWhere((s) => s.difficulty == score.difficulty);
    scores.add(score);

    await prefs.setString(
      _highScoresKey,
      jsonEncode(scores.map((s) => s.toJson()).toList()),
    );
  }

  Future<HighScore?> getBestScore(Difficulty difficulty) async {
    final scores = await loadHighScores();
    try {
      return scores.firstWhere((s) => s.difficulty == difficulty);
    } catch (_) {
      return null;
    }
  }

  // ── Daily puzzle tracking ─────────────────────
  // Store today's date string. If it matches saved date → already played today
  String get _todayString {
    final now = DateTime.now();
    return '${now.year}-${now.month}-${now.day}';
  }

  Future<bool> hasDailyBeenCompletedToday() async {
    final prefs = await SharedPreferences.getInstance();
    final savedDate = prefs.getString(_dailyDateKey);
    final done = prefs.getBool(_dailyDoneKey) ?? false;
    return done && savedDate == _todayString;
  }

  Future<void> markDailyCompleted() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_dailyDateKey, _todayString);
    await prefs.setBool(_dailyDoneKey, true);
  }

  // ── Theme ─────────────────────────────────────
  Future<void> saveTheme(bool isDark) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_themeKey, isDark);
  }

  Future<bool> loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_themeKey) ?? false;
  }
}
