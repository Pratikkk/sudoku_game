import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/sudoku_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/sudoku_grid.dart';
import '../widgets/number_pad.dart';
import '../widgets/game_controls.dart';
// import '../widgets/confetti_overlay.dart';

class GameScreen extends ConsumerStatefulWidget {
  const GameScreen({super.key});

  @override
  ConsumerState<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends ConsumerState<GameScreen> {
  // Key gives us access to ConfettiOverlayController.play()
  final _confettiKey = GlobalKey<ConfettiOverlayController>();

  @override
  Widget build(BuildContext context) {
    final gameState = ref.watch(gameProvider);
    if (gameState == null) return const Scaffold();

    final isDark = ref.watch(themeProvider);
    final soundEnabled = ref.watch(soundEnabledProvider);

    // Listen for game state changes to trigger dialogs/confetti
    ref.listen(gameProvider, (previous, next) {
      // Puzzle solved
      if (previous?.isCompleted == false && next?.isCompleted == true) {
        _confettiKey.currentState?.play();
        Future.delayed(const Duration(milliseconds: 600), () {
          if (context.mounted) _showCompletionDialog(context, ref, next!);
        });
      }
      // Game over (3 mistakes)
      if (previous?.isGameOver == false && next?.isGameOver == true) {
        Future.delayed(const Duration(milliseconds: 300), () {
          if (context.mounted) _showGameOverDialog(context, ref, next!);
        });
      }
    });

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (gameState.isDailyChallenge)
              Container(
                margin: const EdgeInsets.only(right: 8),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color:
                      (isDark ? AppColors.darkPrimary : AppColors.lightPrimary)
                          .withOpacity(0.15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'Daily',
                  style: GoogleFonts.dmSans(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: isDark
                        ? AppColors.darkPrimary
                        : AppColors.lightPrimary,
                  ),
                ),
              ),
            Text(
              gameState.board.difficulty.label,
              style: GoogleFonts.dmSans(
                fontWeight: FontWeight.w600,
                fontSize: 18,
              ),
            ),
          ],
        ),
        actions: [
          // Sound toggle
          IconButton(
            icon: Icon(
              soundEnabled ? Icons.volume_up_rounded : Icons.volume_off_rounded,
            ),
            onPressed: () =>
                ref.read(soundEnabledProvider.notifier).state = !soundEnabled,
          ),
          // Pause
          IconButton(
            icon: Icon(
              gameState.isPaused
                  ? Icons.play_arrow_rounded
                  : Icons.pause_rounded,
            ),
            onPressed: () => ref.read(gameProvider.notifier).togglePause(),
          ),
        ],
      ),
      body: Stack(
        children: [
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  const Gap(8),

                  // ── Stats bar: mistakes + timer + hints ──
                  _StatsBar(isDark: isDark),

                  const Gap(8),

                  // ── Mistake dots (3 strikes) ─────────────
                  _MistakeIndicator(
                    mistakes: gameState.mistakes,
                    maxMistakes: gameState.maxMistakes,
                    isDark: isDark,
                  ),

                  const Gap(12),

                  // ── Board with pause overlay ─────────────
                  Stack(
                    children: [
                      const SudokuGrid(),
                      if (gameState.isPaused)
                        Positioned.fill(
                          child: Container(
                            decoration: BoxDecoration(
                              color:
                                  (isDark
                                          ? AppColors.darkBackground
                                          : AppColors.lightBackground)
                                      .withOpacity(0.92),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.pause_circle_outline_rounded,
                                    size: 48,
                                    color: isDark
                                        ? AppColors.darkTextMuted
                                        : AppColors.lightTextMuted,
                                  ),
                                  const Gap(8),
                                  Text(
                                    'Paused',
                                    style: GoogleFonts.dmSans(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600,
                                      color: isDark
                                          ? AppColors.darkTextMuted
                                          : AppColors.lightTextMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),

                  const Gap(20),
                  const GameControls(),
                  const Gap(20),
                  const NumberPad(),
                  const Gap(16),
                ],
              ),
            ),
          ),

          // ── Confetti layer — sits on top of everything ──
          ConfettiOverlay(key: _confettiKey),
        ],
      ),
    );
  }

  // ── Completion dialog ───────────────────────────
  void _showCompletionDialog(
    BuildContext context,
    WidgetRef ref,
    GameState state,
  ) {
    final isDark = ref.read(themeProvider);
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: isDark
            ? AppColors.darkSurface
            : AppColors.lightSurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(
          state.isDailyChallenge ? '🎉 Daily Complete!' : '🎉 Solved!',
          textAlign: TextAlign.center,
          style: GoogleFonts.playfairDisplay(
            fontSize: 26,
            fontWeight: FontWeight.w700,
            color: isDark ? AppColors.darkText : AppColors.lightText,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${state.board.difficulty.label} • ${state.mistakes} mistake${state.mistakes == 1 ? '' : 's'}',
              style: GoogleFonts.dmSans(
                fontSize: 14,
                color: isDark
                    ? AppColors.darkTextMuted
                    : AppColors.lightTextMuted,
              ),
            ),
            const Gap(8),
            Text(
              state.timerDisplay,
              style: GoogleFonts.dmSans(
                fontSize: 40,
                fontWeight: FontWeight.w700,
                color: isDark ? AppColors.darkPrimary : AppColors.lightPrimary,
              ),
            ),
          ],
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: Text(
              'Home',
              style: GoogleFonts.dmSans(
                color: isDark
                    ? AppColors.darkTextMuted
                    : AppColors.lightTextMuted,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              ref
                  .read(gameProvider.notifier)
                  .startNewGame(state.board.difficulty);
              Navigator.pop(context);
            },
            child: Text(
              'Play Again',
              style: GoogleFonts.dmSans(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  // ── Game over dialog ────────────────────────────
  void _showGameOverDialog(
    BuildContext context,
    WidgetRef ref,
    GameState state,
  ) {
    final isDark = ref.read(themeProvider);
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: isDark
            ? AppColors.darkSurface
            : AppColors.lightSurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(
          '💀 Game Over',
          textAlign: TextAlign.center,
          style: GoogleFonts.playfairDisplay(
            fontSize: 26,
            fontWeight: FontWeight.w700,
            color: isDark ? AppColors.darkError : AppColors.lightError,
          ),
        ),
        content: Text(
          'You made ${state.maxMistakes} mistakes.\nBetter luck next time!',
          textAlign: TextAlign.center,
          style: GoogleFonts.dmSans(
            fontSize: 14,
            color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
          ),
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: Text(
              'Home',
              style: GoogleFonts.dmSans(
                color: isDark
                    ? AppColors.darkTextMuted
                    : AppColors.lightTextMuted,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              ref
                  .read(gameProvider.notifier)
                  .startNewGame(state.board.difficulty);
              Navigator.pop(context);
            },
            child: Text(
              'Try Again',
              style: GoogleFonts.dmSans(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Stats bar ─────────────────────────────────────
class _StatsBar extends ConsumerWidget {
  final bool isDark;
  const _StatsBar({required this.isDark});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gameState = ref.watch(gameProvider);
    if (gameState == null) return const SizedBox.shrink();

    final textColor = isDark ? AppColors.darkText : AppColors.lightText;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _Stat(
          label: 'Hints',
          value: '${gameState.hintsRemaining} left',
          isDark: isDark,
        ),
        Text(
          gameState.timerDisplay,
          style: GoogleFonts.dmSans(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: textColor,
          ),
        ),
        _Stat(
          label: 'Mistakes',
          value: '${gameState.mistakes}/${gameState.maxMistakes}',
          isDark: isDark,
          valueColor: gameState.mistakes > 0
              ? (isDark ? AppColors.darkError : AppColors.lightError)
              : null,
        ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;
  final bool isDark;
  final Color? valueColor;

  const _Stat({
    required this.label,
    required this.value,
    required this.isDark,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: GoogleFonts.dmSans(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color:
                valueColor ??
                (isDark ? AppColors.darkText : AppColors.lightText),
          ),
        ),
        Text(
          label,
          style: GoogleFonts.dmSans(
            fontSize: 11,
            color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
          ),
        ),
      ],
    );
  }
}

// ── Mistake dots indicator ────────────────────────
class _MistakeIndicator extends StatelessWidget {
  final int mistakes;
  final int maxMistakes;
  final bool isDark;

  const _MistakeIndicator({
    required this.mistakes,
    required this.maxMistakes,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(maxMistakes, (index) {
        final isFilled = index < mistakes;
        final errorColor = isDark ? AppColors.darkError : AppColors.lightError;
        final emptyColor = isDark
            ? AppColors.darkBorder
            : AppColors.lightBorder;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.elasticOut,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: isFilled ? 12 : 10,
          height: isFilled ? 12 : 10,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isFilled ? errorColor : emptyColor,
          ),
        );
      }),
    );
  }
}
