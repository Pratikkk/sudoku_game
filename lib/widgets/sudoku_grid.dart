import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/sudoku_board.dart';
import '../providers/sudoku_provider.dart';
import '../theme/app_theme.dart';
import 'sudoku_cell.dart';

class SudokuGrid extends ConsumerWidget {
  const SudokuGrid({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gameState = ref.watch(gameProvider);
    if (gameState == null) return const SizedBox.shrink();

    final board = gameState.board;
    final selectedRow = gameState.selectedRow;
    final selectedCol = gameState.selectedCol;
    final selectedValue = gameState.selectedCell?.value ?? 0;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Board takes the full available width, always square
    return AspectRatio(
      aspectRatio: 1,
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(
            color: isDark ? AppColors.darkText : AppColors.lightText,
            width: 2,
          ),
          borderRadius: BorderRadius.circular(4),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(2),
          child: CustomPaint(
            // Draw the thick 3x3 box borders via CustomPainter
            foregroundPainter: _GridLinePainter(isDark: isDark),
            child: GridView.builder(
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 9,
              ),
              itemCount: 81,
              itemBuilder: (context, index) {
                final row = index ~/ 9;
                final col = index % 9;
                final cell = board.cellAt(row, col);

                final isSelected = row == selectedRow && col == selectedCol;

                // Highlight same row, column, or 3x3 box
                final isHighlighted = selectedRow != null &&
                    selectedCol != null &&
                    !isSelected &&
                    (row == selectedRow ||
                        col == selectedCol ||
                        (row ~/ 3 == selectedRow ~/ 3 &&
                            col ~/ 3 == selectedCol ~/ 3));

                // Highlight cells with the same number
                final isSameNumber = selectedValue != 0 &&
                    cell.value == selectedValue &&
                    !isSelected;

                return SudokuCellWidget(
                  cell: cell,
                  isSelected: isSelected,
                  isHighlighted: isHighlighted,
                  isSameNumber: isSameNumber,
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  Custom painter — draws grid lines
//  Thin lines between cells, thick lines between 3x3 boxes
// ─────────────────────────────────────────────
class _GridLinePainter extends CustomPainter {
  final bool isDark;

  _GridLinePainter({required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final cellSize = size.width / 9;

    final thinPaint = Paint()
      ..color = (isDark ? AppColors.darkBorder : AppColors.lightBorder)
      ..strokeWidth = 0.5;

    final thickPaint = Paint()
      ..color = (isDark ? AppColors.darkText : AppColors.lightText)
      ..strokeWidth = 2;

    for (int i = 1; i < 9; i++) {
      final paint = (i % 3 == 0) ? thickPaint : thinPaint;
      final pos = cellSize * i;

      // Vertical line
      canvas.drawLine(Offset(pos, 0), Offset(pos, size.height), paint);
      // Horizontal line
      canvas.drawLine(Offset(0, pos), Offset(size.width, pos), paint);
    }
  }

  @override
  bool shouldRepaint(_GridLinePainter old) => old.isDark != isDark;
}
