import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../app/theme/colors.dart';
import '../app/theme/typography.dart';
import '../models/visual_spec.dart';
import 'drawing_primitives.dart';

class MathDiagramPainter extends CustomPainter {
  const MathDiagramPainter({
    required this.spec,
    required this.palette,
  });

  final VisualSpec spec;
  final BrainPalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    switch (spec.diagramStyle) {
      case MathDiagramStyle.numberMachine:
        _paintNumberMachine(canvas, size);
        break;
      case MathDiagramStyle.balanceScale:
        _paintBalanceScale(canvas, size);
        break;
      case MathDiagramStyle.geometricArea:
        _paintGeometricDiagram(canvas, size);
        break;
      case MathDiagramStyle.equations:
        _paintEquations(canvas, size);
        break;
    }
  }

  void _paintEquations(Canvas canvas, Size size) {
    final rows = spec.equations;
    if (rows.isEmpty) return;
    final rowHeight = size.height / rows.length;

    for (var r = 0; r < rows.length; r++) {
      final terms = rows[r].terms;
      if (terms.isEmpty) continue;
      final cy = r * rowHeight + rowHeight / 2;

      // Measure intrinsic widths for text & element terms so wide tokens never clip
      final baseFontSize = rows.length >= 4 ? 14.5 : 17.0;
      final measured = <({double w, TextPainter? tp})>[];
      var totalW = 0.0;
      for (final term in terms) {
        if (term.element != null) {
          const w = 34.0;
          measured.add((w: w, tp: null));
          totalW += w;
        } else {
          final txt = term.text ?? '';
          final isQuestion = txt == '?';
          final tp = TextPainter(
            text: TextSpan(
              text: txt,
              style: TextStyle(
                fontFamily: BrainTypography.editorialSerif,
                fontSize: baseFontSize,
                fontWeight: FontWeight.w700,
                color: isQuestion ? palette.accent : palette.inkPrimary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            textDirection: TextDirection.ltr,
          )..layout();
          final w = (tp.width + 10).clamp(22.0, size.width * 0.65);
          measured.add((w: w, tp: tp));
          totalW += w;
        }
      }

      final scale = totalW > size.width - 8 ? (size.width - 8) / totalW : 1.0;
      final scaledTotalW = totalW * scale;
      var cursorX = (size.width - scaledTotalW) / 2;

      for (var i = 0; i < terms.length; i++) {
        final term = terms[i];
        final m = measured[i];
        final itemW = m.w * scale;
        final cellRect = Rect.fromCenter(
          center: Offset(cursorX + itemW / 2, cy),
          width: itemW,
          height: math.min(rowHeight * 0.78, 34.0),
        );
        cursorX += itemW;

        if (term.element != null) {
          BrainDrawingPrimitives.drawElement(
            canvas,
            cellRect.deflate(2),
            term.element!,
            palette,
          );
        } else if (m.tp != null) {
          if (scale < 0.99) {
            canvas.save();
            canvas.translate(cellRect.center.dx, cellRect.center.dy);
            canvas.scale(scale);
            m.tp!.paint(
              canvas,
              Offset(-m.tp!.width / 2, -m.tp!.height / 2),
            );
            canvas.restore();
          } else {
            m.tp!.paint(
              canvas,
              Offset(
                cellRect.center.dx - m.tp!.width / 2,
                cellRect.center.dy - m.tp!.height / 2,
              ),
            );
          }
        }
      }
    }
  }

  void _paintNumberMachine(Canvas canvas, Size size) {
    final steps = spec.metadata?['steps'] as List<dynamic>? ?? ['?', '×2', '+3', '11'];
    final count = steps.length;
    if (count == 0) return;

    final arrowW = count > 4 ? 14.0 : 20.0;
    final boxW = ((size.width - arrowW * (count - 1)) / count).clamp(38.0, 84.0);
    final boxH = math.min(size.height * 0.56, 54.0);
    final totalW = boxW * count + arrowW * (count - 1);
    final startX = (size.width - totalW) / 2;
    final cy = size.height / 2;

    for (var i = 0; i < count; i++) {
      final text = steps[i].toString();
      final isUnknown = text == '?';
      final isOp = i > 0 && i < count - 1;
      final rect = Rect.fromCenter(
        center: Offset(startX + i * (boxW + arrowW) + boxW / 2, cy),
        width: boxW,
        height: boxH,
      );
      final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(7));

      canvas.drawRRect(
        rrect,
        Paint()
          ..color = isUnknown
              ? palette.accentSoft
              : (isOp ? palette.surface : palette.surfaceElevated),
      );
      canvas.drawRRect(
        rrect,
        Paint()
          ..color = isUnknown ? palette.accent : palette.divider
          ..style = PaintingStyle.stroke
          ..strokeWidth = isUnknown ? 1.8 : 1.2,
      );

      final tp = TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(
            fontFamily: BrainTypography.editorialSerif,
            fontSize: count > 4 ? 13.5 : 15.5,
            fontWeight: FontWeight.w700,
            color: isUnknown ? palette.accent : palette.inkPrimary,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: boxW - 4);
      tp.paint(
        canvas,
        Offset(rect.center.dx - tp.width / 2, rect.center.dy - tp.height / 2),
      );

      if (i < count - 1) {
        final ax1 = rect.right + 3;
        final ax2 = rect.right + arrowW - 3;
        final arrowPaint = Paint()
          ..color = palette.inkMuted
          ..strokeWidth = 1.5
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(Offset(ax1, cy), Offset(ax2, cy), arrowPaint);
        canvas.drawLine(Offset(ax2 - 4, cy - 3.5), Offset(ax2, cy), arrowPaint);
        canvas.drawLine(Offset(ax2 - 4, cy + 3.5), Offset(ax2, cy), arrowPaint);
      }
    }
  }

  void _paintBalanceScale(Canvas canvas, Size size) {
    final leftLabel = spec.metadata?['left']?.toString() ?? 'A + B';
    final rightLabel = spec.metadata?['right']?.toString() ?? '12';

    final cx = size.width / 2;
    final cy = size.height * 0.56;
    final beamHalf = math.min(size.width * 0.34, 120.0);

    final stroke = Paint()
      ..color = palette.inkPrimary
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    // Fulcrum triangle
    final fulcrum = Path()
      ..moveTo(cx, cy - 10)
      ..lineTo(cx - 16, cy + 28)
      ..lineTo(cx + 16, cy + 28)
      ..close();
    canvas.drawPath(fulcrum, Paint()..color = palette.surface);
    canvas.drawPath(fulcrum, stroke);

    // Beam
    canvas.drawLine(
      Offset(cx - beamHalf, cy - 10),
      Offset(cx + beamHalf, cy - 10),
      stroke,
    );

    void drawPan(double px, String text, bool highlight) {
      final panRect = Rect.fromCenter(
        center: Offset(px, cy - 28),
        width: beamHalf * 0.9,
        height: 34,
      );
      final rrect = RRect.fromRectAndRadius(panRect, const Radius.circular(6));
      canvas.drawRRect(
        rrect,
        Paint()..color = highlight ? palette.accentSoft : palette.surfaceElevated,
      );
      canvas.drawRRect(
        rrect,
        Paint()
          ..color = highlight ? palette.accent : palette.divider
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.3,
      );
      final tp = TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(
            fontFamily: BrainTypography.editorialSerif,
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: highlight ? palette.accent : palette.inkPrimary,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: panRect.width - 8);
      tp.paint(
        canvas,
        Offset(
          panRect.center.dx - tp.width / 2,
          panRect.center.dy - tp.height / 2,
        ),
      );
    }

    drawPan(cx - beamHalf * 0.72, leftLabel, false);
    drawPan(cx + beamHalf * 0.72, rightLabel, rightLabel.contains('?'));
  }

  void _paintGeometricDiagram(Canvas canvas, Size size) {
    final cols = (spec.metadata?['cols'] as num?)?.toInt() ?? 3;
    final rows = (spec.metadata?['rows'] as num?)?.toInt() ?? 2;
    final widthLabel = spec.metadata?['widthLabel']?.toString() ?? '$cols';
    final heightLabel = spec.metadata?['heightLabel']?.toString() ?? '$rows';

    final cell = math.min(
      (size.width - 64) / cols,
      (size.height - 48) / rows,
    ).clamp(18.0, 42.0);
    final w = cell * cols;
    final h = cell * rows;
    final left = (size.width - w) / 2;
    final top = (size.height - h) / 2 + 6;

    canvas.drawRect(
      Rect.fromLTWH(left, top, w, h),
      Paint()..color = palette.surfaceElevated,
    );
    final gridPaint = Paint()
      ..color = palette.inkSecondary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    for (var r = 0; r <= rows; r++) {
      canvas.drawLine(
        Offset(left, top + r * cell),
        Offset(left + w, top + r * cell),
        gridPaint,
      );
    }
    for (var c = 0; c <= cols; c++) {
      canvas.drawLine(
        Offset(left + c * cell, top),
        Offset(left + c * cell, top + h),
        gridPaint,
      );
    }
    canvas.drawRect(
      Rect.fromLTWH(left, top, w, h),
      Paint()
        ..color = palette.inkPrimary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );

    void drawLabel(String text, Offset pos) {
      final tp = TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(
            fontFamily: BrainTypography.editorialSerif,
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: text == '?' ? palette.accent : palette.inkPrimary,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(pos.dx - tp.width / 2, pos.dy - tp.height / 2));
    }

    drawLabel(widthLabel, Offset(left + w / 2, top - 14));
    drawLabel(heightLabel, Offset(left - 18, top + h / 2));
  }

  @override
  bool shouldRepaint(covariant MathDiagramPainter oldDelegate) {
    return oldDelegate.spec != spec || oldDelegate.palette != palette;
  }
}
