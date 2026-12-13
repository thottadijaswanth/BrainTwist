import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../app/theme/colors.dart';
import '../app/theme/typography.dart';
import '../models/visual_spec.dart';
import 'drawing_primitives.dart';

class SequenceDiagramPainter extends CustomPainter {
  const SequenceDiagramPainter({
    required this.nodes,
    required this.palette,
  });

  final List<VisualSequenceNode> nodes;
  final BrainPalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    if (nodes.isEmpty) return;

    final count = nodes.length;
    // Use 1 row when <= 6 nodes fit comfortably, or wrap cleanly into 2 rows if needed.
    final useTwoRows = count > 6 || (size.width < 320 && count > 4);
    final topCount = useTwoRows ? (count / 2).ceil() : count;
    final rowCount = useTwoRows ? 2 : 1;

    final rowHeight = size.height / rowCount;
    var index = 0;

    for (var row = 0; row < rowCount; row++) {
      final itemsInRow =
          row == 0 ? topCount : (count - topCount);
      if (itemsInRow <= 0) continue;

      final arrowSpace = 18.0;
      final maxBoxW = ((size.width - arrowSpace * (itemsInRow - 1)) / itemsInRow)
          .clamp(32.0, 68.0);
      final boxH = math.min(rowHeight * 0.72, maxBoxW * 0.96);
      final boxW = maxBoxW;

      final totalRowW = itemsInRow * boxW + (itemsInRow - 1) * arrowSpace;
      final startX = (size.width - totalRowW) / 2;
      final centerY = row * rowHeight + rowHeight / 2;

      for (var i = 0; i < itemsInRow; i++) {
        final node = nodes[index++];
        final x = startX + i * (boxW + arrowSpace);
        final rect = Rect.fromCenter(
          center: Offset(x + boxW / 2, centerY),
          width: boxW,
          height: boxH,
        );
        final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(7));

        final isMissing = node.isMissing;
        canvas.drawRRect(
          rrect,
          Paint()
            ..color = isMissing ? palette.accentSoft : palette.surfaceElevated,
        );
        canvas.drawRRect(
          rrect,
          Paint()
            ..color = isMissing ? palette.accent : palette.divider
            ..style = PaintingStyle.stroke
            ..strokeWidth = isMissing ? 1.8 : 1.2,
        );

        if (node.element != null && !isMissing) {
          final inset = rect.deflate(6);
          BrainDrawingPrimitives.drawElement(
            canvas,
            inset,
            node.element!,
            palette,
          );
        } else {
          final label = isMissing ? '?' : (node.text ?? '');
          final fontSize = label.length >= 4
              ? (boxW * 0.25).clamp(11.0, 16.0)
              : (boxW * 0.34).clamp(13.0, 19.0);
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
          )..layout(maxWidth: boxW - 6);
          tp.paint(
            canvas,
            Offset(
              rect.center.dx - tp.width / 2,
              rect.center.dy - tp.height / 2,
            ),
          );
        }

        // Draw connecting arrow to next item
        if (i < itemsInRow - 1) {
          final ax1 = rect.right + 3;
          final ax2 = rect.right + arrowSpace - 3;
          final arrowPaint = Paint()
            ..color = palette.inkMuted
            ..strokeWidth = 1.4
            ..strokeCap = StrokeCap.round;
          canvas.drawLine(Offset(ax1, centerY), Offset(ax2, centerY), arrowPaint);
          canvas.drawLine(
            Offset(ax2 - 4, centerY - 3.5),
            Offset(ax2, centerY),
            arrowPaint,
          );
          canvas.drawLine(
            Offset(ax2 - 4, centerY + 3.5),
            Offset(ax2, centerY),
            arrowPaint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant SequenceDiagramPainter oldDelegate) {
    return oldDelegate.nodes != nodes || oldDelegate.palette != palette;
  }
}
