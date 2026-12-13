import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../app/theme/colors.dart';
import '../models/visual_element.dart';
import '../models/visual_spec.dart';
import 'drawing_primitives.dart';

class SceneAndObjectPainter extends CustomPainter {
  const SceneAndObjectPainter({
    required this.spec,
    required this.palette,
  });

  final VisualSpec spec;
  final BrainPalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    if (spec.sceneKey != null) {
      _paintNamedScene(canvas, size, spec.sceneKey!);
      return;
    }

    final elements = spec.elements;
    if (elements.isEmpty) return;

    final cols = elements.length <= 4 ? elements.length : (elements.length / 2).ceil();
    final rows = elements.length <= 4 ? 1 : 2;
    final cellW = size.width / cols;
    final cellH = size.height / rows;

    for (var i = 0; i < elements.length; i++) {
      final r = i ~/ cols;
      final c = i % cols;
      final elem = elements[i];
      final cellRect = Rect.fromLTWH(c * cellW, r * cellH, cellW, cellH);
      final drawRect = Rect.fromCenter(
        center: Offset(
          cellRect.center.dx,
          cellRect.center.dy - (elem.label != null ? 10 : 0),
        ),
        width: math.min(cellW * 0.72, 72.0),
        height: math.min(cellH * 0.66, 68.0),
      );
      BrainDrawingPrimitives.drawElement(canvas, drawRect, elem, palette);

      if (elem.label != null) {
        final tp = TextPainter(
          text: TextSpan(
            text: elem.label,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: palette.inkSecondary,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout(maxWidth: cellW - 8);
        tp.paint(
          canvas,
          Offset(
            cellRect.center.dx - tp.width / 2,
            drawRect.bottom + 4,
          ),
        );
      }
    }
  }

  void _paintNamedScene(Canvas canvas, Size size, String key) {
    switch (key) {
      case 'apples_on_table':
        _paintApplesOnTable(canvas, size);
        break;
      case 'snail_well':
        _paintSnailWell(canvas, size);
        break;
      case 'ship_ladder':
        _paintShipLadder(canvas, size);
        break;
      case 'elevator_floors':
        _paintElevatorFloors(canvas, size);
        break;
      case 'three_switches_room':
        _paintSwitchesRoom(canvas, size);
        break;
      case 'two_jars_volume':
        _paintTwoJars(canvas, size);
        break;
      case 'cube_path':
        _paintCubeScene(canvas, size);
        break;
      case 'bridge_flashlight':
        _paintBridgeScene(canvas, size);
        break;
      case 'rooster_roof':
        _paintRoofScene(canvas, size);
        break;
      default:
        // Fallback: render spec.elements if present
        if (spec.elements.isNotEmpty) {
          final w = size.width / spec.elements.length;
          for (var i = 0; i < spec.elements.length; i++) {
            BrainDrawingPrimitives.drawElement(
              canvas,
              Rect.fromLTWH(i * w, 8, w, size.height - 16),
              spec.elements[i],
              palette,
            );
          }
        }
    }
  }

  void _paintApplesOnTable(Canvas canvas, Size size) {
    final appleCount = spec.expectedCount ?? 6;
    final tableRect = Rect.fromCenter(
      center: Offset(size.width / 2, size.height * 0.68),
      width: math.min(size.width * 0.78, 250.0),
      height: 54,
    );
    final stroke = Paint()
      ..color = palette.inkPrimary
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    // Tabletop & legs
    canvas.drawLine(
      Offset(tableRect.left, tableRect.top),
      Offset(tableRect.right, tableRect.top),
      stroke,
    );
    canvas.drawLine(
      Offset(tableRect.left, tableRect.top + 6),
      Offset(tableRect.right, tableRect.top + 6),
      stroke,
    );
    canvas.drawLine(
      Offset(tableRect.left + 18, tableRect.top + 6),
      Offset(tableRect.left + 18, tableRect.bottom),
      stroke,
    );
    canvas.drawLine(
      Offset(tableRect.right - 18, tableRect.top + 6),
      Offset(tableRect.right - 18, tableRect.bottom),
      stroke,
    );

    final spacing = tableRect.width / (appleCount + 1);
    for (var i = 0; i < appleCount; i++) {
      final ax = tableRect.left + spacing * (i + 1);
      final appleRect = Rect.fromCenter(
        center: Offset(ax, tableRect.top - 16),
        width: 28,
        height: 28,
      );
      BrainDrawingPrimitives.drawElement(
        canvas,
        appleRect,
        VisualElement(id: 'apple_$i', kind: VisualElementKind.apple),
        palette,
      );
    }
  }

  void _paintSnailWell(Canvas canvas, Size size) {
    final cx = size.width * 0.42;
    final topY = 18.0;
    final botY = size.height - 18.0;
    final shaftW = 54.0;

    final stroke = Paint()
      ..color = palette.inkPrimary
      ..strokeWidth = 2.0;

    // Well walls
    canvas.drawLine(Offset(cx - shaftW / 2, topY), Offset(cx - shaftW / 2, botY), stroke);
    canvas.drawLine(Offset(cx + shaftW / 2, topY), Offset(cx + shaftW / 2, botY), stroke);
    canvas.drawLine(Offset(cx - shaftW / 2, botY), Offset(cx + shaftW / 2, botY), stroke);

    // Depth ticks (0m .. 10m)
    for (var m = 0; m <= 10; m += 2) {
      final y = botY - (botY - topY) * (m / 10.0);
      canvas.drawLine(
        Offset(cx - shaftW / 2 - 6, y),
        Offset(cx - shaftW / 2, y),
        Paint()..color = palette.inkSecondary..strokeWidth = 1.2,
      );
      _drawText('${m}m', Offset(cx - shaftW / 2 - 28, y), 11.5, palette.inkSecondary, canvas);
    }

    // Snail dot near bottom + +3m / -2m labels
    canvas.drawCircle(
      Offset(cx, botY - 12),
      6,
      Paint()..color = palette.accent,
    );
    _drawText('+3m day', Offset(cx + shaftW + 34, size.height * 0.42), 12.5, palette.success, canvas);
    _drawText('−2m night', Offset(cx + shaftW + 36, size.height * 0.62), 12.5, palette.error, canvas);
  }

  void _paintShipLadder(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final waterY = size.height * 0.72;

    // Water band
    canvas.drawRect(
      Rect.fromLTRB(16, waterY, size.width - 16, size.height - 10),
      Paint()..color = palette.accentSoft.withValues(alpha: 0.45),
    );
    canvas.drawLine(
      Offset(16, waterY),
      Offset(size.width - 16, waterY),
      Paint()..color = palette.accent..strokeWidth = 1.8,
    );

    // Ship hull
    final hull = Path()
      ..moveTo(cx - 95, size.height * 0.25)
      ..lineTo(cx + 95, size.height * 0.25)
      ..lineTo(cx + 70, waterY)
      ..lineTo(cx - 70, waterY)
      ..close();
    canvas.drawPath(hull, Paint()..color = palette.surface);
    canvas.drawPath(
      hull,
      Paint()
        ..color = palette.inkPrimary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );

    // Hanging ladder
    BrainDrawingPrimitives.drawElement(
      canvas,
      Rect.fromCenter(center: Offset(cx + 25, size.height * 0.50), width: 34, height: 64),
      const VisualElement(id: 'ladder', kind: VisualElementKind.ladder),
      palette,
    );

    _drawText('Tide +90 cm ↑', Offset(cx - 60, waterY - 16), 12, palette.accent, canvas);
  }

  void _paintElevatorFloors(Canvas canvas, Size size) {
    final cx = size.width * 0.44;
    final topY = 16.0;
    final botY = size.height - 16.0;

    final box = Rect.fromLTRB(cx - 28, topY, cx + 28, botY);
    canvas.drawRect(box, Paint()..color = palette.surfaceElevated);
    canvas.drawRect(
      box,
      Paint()
        ..color = palette.inkPrimary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8,
    );

    for (var floor = 1; floor <= 12; floor++) {
      final y = botY - ((floor - 0.5) / 12) * (botY - topY);
      final isKeyFloor = floor == 7 || floor == 12 || floor == 1;
      if (isKeyFloor) {
        canvas.drawCircle(
          Offset(cx, y),
          5,
          Paint()..color = floor == 12 ? palette.accent : palette.inkPrimary,
        );
        _drawText(
          floor == 1 ? 'Lobby' : 'Floor $floor',
          Offset(cx + 68, y),
          12,
          floor == 12 ? palette.accent : palette.inkPrimary,
          canvas,
        );
      }
    }
  }

  void _paintSwitchesRoom(Canvas canvas, Size size) {
    // Left side: 3 switches; middle: door; right: bulb
    for (var i = 0; i < 3; i++) {
      BrainDrawingPrimitives.drawElement(
        canvas,
        Rect.fromCenter(
          center: Offset(size.width * 0.16 + i * 36, size.height * 0.5),
          width: 32,
          height: 52,
        ),
        VisualElement(id: 'sw_$i', kind: VisualElementKind.switchControl),
        palette,
      );
    }

    // Wall + door
    canvas.drawLine(
      Offset(size.width * 0.52, 14),
      Offset(size.width * 0.52, size.height - 14),
      Paint()..color = palette.inkPrimary..strokeWidth = 2.0,
    );

    BrainDrawingPrimitives.drawElement(
      canvas,
      Rect.fromCenter(center: Offset(size.width * 0.76, size.height * 0.48), width: 62, height: 62),
      const VisualElement(id: 'bulb', kind: VisualElementKind.bulb),
      palette,
    );
    _drawText('Closed Room', Offset(size.width * 0.76, size.height * 0.84), 11.5, palette.inkSecondary, canvas);
  }

  void _paintTwoJars(Canvas canvas, Size size) {
    BrainDrawingPrimitives.drawElement(
      canvas,
      Rect.fromCenter(center: Offset(size.width * 0.32, size.height * 0.46), width: 70, height: 82),
      const VisualElement(
        id: 'jar_a',
        kind: VisualElementKind.container,
        fillLevel: 0.72,
      ),
      palette,
    );
    _drawText('Jar A: 1L Water', Offset(size.width * 0.32, size.height * 0.86), 12, palette.inkPrimary, canvas);

    BrainDrawingPrimitives.drawElement(
      canvas,
      Rect.fromCenter(center: Offset(size.width * 0.68, size.height * 0.46), width: 70, height: 82),
      const VisualElement(
        id: 'jar_b',
        kind: VisualElementKind.container,
        fillLevel: 0.72,
        colorRole: VisualColorRole.accent,
      ),
      palette,
    );
    _drawText('Jar B: 1L Wine', Offset(size.width * 0.68, size.height * 0.86), 12, palette.accent, canvas);
  }

  void _paintCubeScene(Canvas canvas, Size size) {
    BrainDrawingPrimitives.drawElement(
      canvas,
      Rect.fromCenter(center: Offset(size.width / 2, size.height * 0.46), width: 96, height: 96),
      const VisualElement(id: 'cube', kind: VisualElementKind.cube),
      palette,
    );
    _drawText('1m × 1m × 1m Solid Cube', Offset(size.width / 2, size.height * 0.88), 12, palette.inkSecondary, canvas);
  }

  void _paintBridgeScene(Canvas canvas, Size size) {
    final cy = size.height * 0.6;
    canvas.drawLine(
      Offset(24, cy),
      Offset(size.width - 24, cy),
      Paint()..color = palette.inkPrimary..strokeWidth = 2.4,
    );
    const times = ['1m', '2m', '5m', '10m'];
    for (var i = 0; i < 4; i++) {
      final px = 46.0 + i * 32.0;
      BrainDrawingPrimitives.drawElement(
        canvas,
        Rect.fromCenter(center: Offset(px, cy - 22), width: 26, height: 34),
        VisualElement(id: 'p_$i', kind: VisualElementKind.person),
        palette,
      );
      _drawText(times[i], Offset(px, cy + 16), 11.5, palette.inkSecondary, canvas);
    }
    _drawText('Max 2 • 17 min limit', Offset(size.width * 0.74, cy - 24), 12, palette.accent, canvas);
  }

  void _paintRoofScene(Canvas canvas, Size size) {
    BrainDrawingPrimitives.drawElement(
      canvas,
      Rect.fromCenter(center: Offset(size.width / 2, size.height * 0.52), width: 100, height: 96),
      const VisualElement(id: 'house', kind: VisualElementKind.house),
      palette,
    );
  }

  void _drawText(String text, Offset center, double size, Color color, Canvas canvas) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: size,
          fontWeight: FontWeight.w600,
          color: color,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(center.dx - tp.width / 2, center.dy - tp.height / 2));
  }

  @override
  bool shouldRepaint(covariant SceneAndObjectPainter oldDelegate) {
    return oldDelegate.spec != spec || oldDelegate.palette != palette;
  }
}
