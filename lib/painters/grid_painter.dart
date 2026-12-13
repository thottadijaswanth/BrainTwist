import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../app/theme/colors.dart';
import '../app/theme/typography.dart';

class GridPainter extends CustomPainter {
  const GridPainter({
    required this.rows,
    required this.columns,
    required this.cells,
    required this.palette,
  });

  final int rows;
  final int columns;
  final List<List<String?>> cells;
  final BrainPalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    if (rows <= 0 || columns <= 0) return;

    final cellSize = math.min(size.width / columns, size.height / rows);
    final gridWidth = cellSize * columns;
    final gridHeight = cellSize * rows;
    final startX = (size.width - gridWidth) / 2;
    final startY = (size.height - gridHeight) / 2;

    final borderPaint = Paint()
      ..color = palette.divider
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3;

    final accentBorder = Paint()
      ..color = palette.accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < columns; c++) {
        final rect = Rect.fromLTWH(
          startX + c * cellSize,
          startY + r * cellSize,
          cellSize,
          cellSize,
        );
        final raw =
            (r < cells.length && c < cells[r].length) ? cells[r][c] : null;
        final isMissing = raw == null || raw.trim().isEmpty || raw == '?';

        canvas.drawRect(
          rect,
          Paint()
            ..color = isMissing ? palette.accentSoft : palette.surfaceElevated,
        );
        canvas.drawRect(rect, isMissing ? accentBorder : borderPaint);

        final label = isMissing ? '?' : raw;
        final fontSize = (cellSize * 0.36).clamp(14.0, 24.0);
        final tp = TextPainter(
          text: TextSpan(
            text: label,
            style: TextStyle(
              fontFamily: BrainTypography.editorialSerif,
              fontSize: fontSize,
              fontWeight: FontWeight.w700,
              color: isMissing ? palette.accent : palette.inkPrimary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout(maxWidth: cellSize - 6);

        tp.paint(
          canvas,
          Offset(
            rect.center.dx - tp.width / 2,
            rect.center.dy - tp.height / 2,
          ),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant GridPainter oldDelegate) {
    return oldDelegate.rows != rows ||
        oldDelegate.columns != columns ||
        oldDelegate.cells != cells ||
        oldDelegate.palette != palette;
  }
}
