import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/sudoku_board.dart';
import '../providers/sudoku_provider.dart';
import '../theme/app_theme.dart';

class SudokuCellWidget extends ConsumerWidget {
  final SudokuCell cell;
  final bool isSelected;
  final bool isHighlighted; // same row, col, or box as selected
  final bool isSameNumber;  // same number as selected cell

  const SudokuCellWidget({
    super.key,
    required this.cell,
    required this.isSelected,
    required this.isHighlighted,
    required this.isSameNumber,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // ── Determine background color ──────────────
    Color bgColor;
    if (isSelected) {
      bgColor = isDark ? AppColors.darkSelected : AppColors.lightSelected;
    } else if (isSameNumber && cell.value != 0) {
      bgColor = isDark
          ? AppColors.darkPrimary.withOpacity(0.3)
          : AppColors.lightPrimary.withOpacity(0.2);
    } else if (isHighlighted) {
      bgColor = isDark ? AppColors.darkHighlight : AppColors.lightHighlight;
    } else if (cell.isFixed) {
      bgColor = isDark ? AppColors.darkCellFixed : AppColors.lightCellFixed;
    } else {
      bgColor = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    }

    // ── Determine text color ────────────────────
    Color textColor;
    if (isSelected) {
      textColor = Colors.white;
    } else if (cell.isError) {
      textColor = isDark ? AppColors.darkError : AppColors.lightError;
    } else if (cell.isFixed) {
      textColor = isDark ? AppColors.darkText : AppColors.lightText;
    } else {
      textColor = isDark ? AppColors.darkPrimary : AppColors.lightPrimary;
    }

    return GestureDetector(
      onTap: () => ref.read(gameProvider.notifier).selectCell(cell.row, cell.col),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          color: bgColor,
          // Error cells get a subtle red border
          border: cell.isError
              ? Border.all(
                  color: isDark ? AppColors.darkError : AppColors.lightError,
                  width: 1.5,
                )
              : null,
        ),
        child: Center(
          child: cell.value != 0
              ? _buildNumber(textColor, cell.isFixed)
              : cell.notes.isNotEmpty
                  ? _buildNotes(isDark)
                  : null,
        ),
      ),
    );
  }

  Widget _buildNumber(Color color, bool isFixed) {
    return AnimatedDefaultTextStyle(
      duration: const Duration(milliseconds: 200),
      style: GoogleFonts.dmSans(
        fontSize: 20,
        fontWeight: isFixed ? FontWeight.w700 : FontWeight.w500,
        color: color,
      ),
      child: Text(cell.value.toString()),
    );
  }

  // Pencil marks — 3x3 mini grid inside the cell
  Widget _buildNotes(bool isDark) {
    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(1),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
      ),
      itemCount: 9,
      itemBuilder: (_, index) {
        final num = index + 1;
        final hasNote = cell.notes.contains(num);
        return Center(
          child: hasNote
              ? Text(
                  num.toString(),
                  style: GoogleFonts.dmSans(
                    fontSize: 7,
                    color: isDark
                        ? AppColors.darkTextMuted
                        : AppColors.lightTextMuted,
                    fontWeight: FontWeight.w500,
                  ),
                )
              : null,
        );
      },
    );
  }
}
