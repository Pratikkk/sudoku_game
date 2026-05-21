import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/sudoku_provider.dart';
import '../theme/app_theme.dart';

class GameControls extends ConsumerWidget {
  const GameControls({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gameState = ref.watch(gameProvider);
    if (gameState == null) return const SizedBox.shrink();

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final notifier = ref.read(gameProvider.notifier);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _ControlButton(
          icon: Icons.undo_rounded,
          label: 'Undo',
          isDark: isDark,
          enabled: gameState.undoHistory.isNotEmpty,
          onTap: notifier.undo,
        ),
        _ControlButton(
          icon: Icons.backspace_outlined,
          label: 'Erase',
          isDark: isDark,
          enabled: gameState.hasSelection,
          onTap: notifier.eraseCell,
        ),
        _ControlButton(
          icon: Icons.edit_outlined,
          label: 'Notes',
          isDark: isDark,
          enabled: true,
          isActive: gameState.isNoteMode,
          onTap: notifier.toggleNoteMode,
        ),
        _ControlButton(
          icon: Icons.lightbulb_outline_rounded,
          label: 'Hint (${gameState.hintsRemaining})',
          isDark: isDark,
          enabled: gameState.hintsRemaining > 0 && gameState.hasSelection,
          onTap: notifier.useHint,
        ),
      ],
    );
  }
}

class _ControlButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isDark;
  final bool enabled;
  final bool isActive;
  final VoidCallback onTap;

  const _ControlButton({
    required this.icon,
    required this.label,
    required this.isDark,
    required this.enabled,
    required this.onTap,
    this.isActive = false,
  });

  @override
  Widget build(BuildContext context) {
    final activeColor = isDark ? AppColors.darkPrimary : AppColors.lightPrimary;
    final mutedColor = isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted;
    final color = !enabled ? mutedColor : isActive ? activeColor : mutedColor;

    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 200),
        opacity: enabled ? 1.0 : 0.35,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isActive
                    ? activeColor.withOpacity(isDark ? 0.2 : 0.1)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: GoogleFonts.dmSans(
                fontSize: 11,
                color: color,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
