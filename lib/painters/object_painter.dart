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

    final cols = elements.length <= 4
        ? elements.length
        : (elements.length / 2).ceil();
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
              fontSize: 12,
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
      case 'snail_well':
        _paintSnailWell(canvas, size);
      case 'ship_ladder':
        _paintShipLadder(canvas, size);
      case 'elevator_floors':
        _paintElevatorFloors(canvas, size);
      case 'three_switches_room':
        _paintSwitchesRoom(canvas, size);
      case 'two_jars_volume':
        _paintTwoJars(canvas, size);
      case 'cube_path':
        _paintCubeScene(canvas, size);
      case 'bridge_flashlight':
        _paintBridgeScene(canvas, size);
      case 'rooster_roof':
        _paintRoofScene(canvas, size);
      case 'calendar_months':
        _paintCalendarMonths(canvas, size);
      case 'border_plane':
        _paintBorderPlane(canvas, size);
      case 'race_positions':
        _paintRacePositions(canvas, size);
      case 'pasture_count':
        _paintPastureCount(canvas, size);
      case 'pill_timeline':
        _paintPillTimeline(canvas, size);
      case 'electric_train':
        _paintElectricTrain(canvas, size);
      case 'empty_hole':
        _paintEmptyHole(canvas, size);
      case 'brick_wall':
        _paintBrickWall(canvas, size);
      case 'diamond_path':
        _paintDiamondPath(canvas, size);
      case 'dark_drawer':
        _paintDarkDrawer(canvas, size);
      case 'pond_doubling':
        _paintPondDoubling(canvas, size);
      case 'word_compare':
        _paintWordCompare(canvas, size);
      case 'vertical_throw':
        _paintVerticalThrow(canvas, size);
      case 'tournament_bracket':
        _paintTournamentBracket(canvas, size);
      case 'hill_slope':
        _paintHillSlope(canvas, size);
      case 'book_pages':
        _paintBookPages(canvas, size);
      case 'ratio_room':
        _paintRatioRoom(canvas, size);
      case 'towel_drops':
        _paintTowelDrops(canvas, size);
      case 'keycaps_diagram':
        _paintKeycaps(canvas, size);
      case 'sound_waves':
        _paintSoundWaves(canvas, size);
      case 'folded_map':
        _paintFoldedMap(canvas, size);
      case 'name_tag':
        _paintNameTag(canvas, size);
      case 'rain_head':
        _paintRainHead(canvas, size);
      case 'steps_outline':
        _paintStepsOutline(canvas, size);
      case 'one_way_street':
        _paintOneWayStreet(canvas, size);
      case 'day_night_cycle':
        _paintDayNightCycle(canvas, size);
      case 'field_items':
        _paintFieldItems(canvas, size);
      case 'coin_50bc':
        _paintCoin50Bc(canvas, size);
      case 'two_ropes':
        _paintTwoRopes(canvas, size);
      case 'island_fire':
        _paintIslandFire(canvas, size);
      case 'ten_dark_coins':
        _paintTenDarkCoins(canvas, size);
      case 'river_chest':
        _paintRiverChest(canvas, size);
      case 'opposite_banks':
        _paintOppositeBanks(canvas, size);
      case 'two_hourglasses':
        _paintTwoHourglasses(canvas, size);
      case 'hat_line':
        _paintHatLine(canvas, size);
      case 'mountain_trail':
        _paintMountainTrail(canvas, size);
      case 'pirate_coins':
        _paintPirateCoins(canvas, size);
      default:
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

  Paint get _stroke => Paint()
    ..color = palette.inkPrimary
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.8
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  void _paintApplesOnTable(Canvas canvas, Size size) {
    final appleCount = spec.expectedCount ?? 6;
    final tableRect = Rect.fromCenter(
      center: Offset(size.width / 2, size.height * 0.68),
      width: math.min(size.width * 0.78, 250.0),
      height: 54,
    );
    final stroke = _stroke;
    canvas.drawLine(tableRect.topLeft, tableRect.topRight, stroke);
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
      BrainDrawingPrimitives.drawElement(
        canvas,
        Rect.fromCenter(center: Offset(ax, tableRect.top - 16), width: 28, height: 28),
        VisualElement(id: 'apple_$i', kind: VisualElementKind.apple),
        palette,
      );
    }
  }

  void _paintSnailWell(Canvas canvas, Size size) {
    final cx = size.width * 0.42;
    const topY = 18.0;
    final botY = size.height - 18.0;
    const shaftW = 54.0;
    final stroke = _stroke;
    canvas.drawLine(Offset(cx - shaftW / 2, topY), Offset(cx - shaftW / 2, botY), stroke);
    canvas.drawLine(Offset(cx + shaftW / 2, topY), Offset(cx + shaftW / 2, botY), stroke);
    canvas.drawLine(Offset(cx - shaftW / 2, botY), Offset(cx + shaftW / 2, botY), stroke);

    for (var m = 0; m <= 10; m += 2) {
      final y = botY - (botY - topY) * (m / 10.0);
      canvas.drawLine(
        Offset(cx - shaftW / 2 - 6, y),
        Offset(cx - shaftW / 2, y),
        Paint()..color = palette.inkSecondary..strokeWidth = 1.2,
      );
      _drawText('${m}m', Offset(cx - shaftW / 2 - 26, y), 11.5, palette.inkSecondary, canvas);
    }

    canvas.drawCircle(Offset(cx, botY - 12), 6, Paint()..color = palette.accent);
    _drawText('+3m day', Offset(cx + shaftW + 34, size.height * 0.42), 12.5, palette.success, canvas);
    _drawText('−2m night', Offset(cx + shaftW + 36, size.height * 0.62), 12.5, palette.error, canvas);
  }

  void _paintShipLadder(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final waterY = size.height * 0.72;
    canvas.drawRect(
      Rect.fromLTRB(16, waterY, size.width - 16, size.height - 10),
      Paint()..color = palette.accentSoft.withValues(alpha: 0.45),
    );
    canvas.drawLine(
      Offset(16, waterY),
      Offset(size.width - 16, waterY),
      Paint()..color = palette.accent..strokeWidth = 1.8,
    );
    final hull = Path()
      ..moveTo(cx - 95, size.height * 0.25)
      ..lineTo(cx + 95, size.height * 0.25)
      ..lineTo(cx + 70, waterY)
      ..lineTo(cx - 70, waterY)
      ..close();
    canvas.drawPath(hull, Paint()..color = palette.surface);
    canvas.drawPath(hull, _stroke);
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
    const topY = 16.0;
    final botY = size.height - 16.0;
    final box = Rect.fromLTRB(cx - 28, topY, cx + 28, botY);
    canvas.drawRect(box, Paint()..color = palette.surfaceElevated);
    canvas.drawRect(box, _stroke);
    for (var floor = 1; floor <= 12; floor++) {
      final y = botY - ((floor - 0.5) / 12) * (botY - topY);
      if (floor == 7 || floor == 12 || floor == 1) {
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
    canvas.drawLine(
      Offset(size.width * 0.52, 14),
      Offset(size.width * 0.52, size.height - 14),
      _stroke,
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
      const VisualElement(id: 'jar_a', kind: VisualElementKind.container, fillLevel: 0.72),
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

  void _paintCalendarMonths(Canvas canvas, Size size) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    final cellW = math.min((size.width - 24) / 4, 62.0);
    final cellH = math.min((size.height - 20) / 3, 36.0);
    final startX = (size.width - cellW * 4) / 2;
    final startY = (size.height - cellH * 3) / 2;
    for (var i = 0; i < 12; i++) {
      final r = i ~/ 4;
      final c = i % 4;
      final rect = Rect.fromLTWH(startX + c * cellW + 2, startY + r * cellH + 2, cellW - 4, cellH - 4);
      canvas.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(4)), Paint()..color = palette.surface);
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(4)),
        Paint()..color = palette.divider..style = PaintingStyle.stroke..strokeWidth = 1,
      );
      _drawText(months[i], rect.center, 11.5, palette.inkPrimary, canvas);
    }
  }

  void _paintBorderPlane(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final dash = Paint()..color = palette.accent..strokeWidth = 2.0;
    for (var y = 16.0; y < size.height - 16; y += 12) {
      canvas.drawLine(Offset(cx, y), Offset(cx, math.min(y + 6, size.height - 16)), dash);
    }
    _drawText('Country A', Offset(cx - 72, size.height * 0.25), 12.5, palette.inkSecondary, canvas);
    _drawText('Country B', Offset(cx + 72, size.height * 0.25), 12.5, palette.inkSecondary, canvas);
    // Simple airplane silhouette on border
    final p = Path()
      ..moveTo(cx - 24, size.height * 0.6)
      ..lineTo(cx + 24, size.height * 0.6)
      ..moveTo(cx - 4, size.height * 0.6 - 22)
      ..lineTo(cx + 8, size.height * 0.6)
      ..lineTo(cx - 4, size.height * 0.6 + 22);
    canvas.drawPath(p, _stroke);
  }

  void _paintRacePositions(Canvas canvas, Size size) {
    final isLast = spec.metadata?['target'] == 'last';
    final cy = size.height * 0.56;
    canvas.drawLine(Offset(24, cy + 20), Offset(size.width - 24, cy + 20), _stroke);
    final labels = isLast ? ['1st', '...', 'Last'] : ['1st', '2nd', '3rd'];
    for (var i = 0; i < 3; i++) {
      final px = size.width * (0.24 + i * 0.26);
      BrainDrawingPrimitives.drawElement(
        canvas,
        Rect.fromCenter(center: Offset(px, cy - 6), width: 30, height: 40),
        VisualElement(
          id: 'r_$i',
          kind: VisualElementKind.person,
          colorRole: (isLast && i == 2) || (!isLast && i == 1)
              ? VisualColorRole.accent
              : VisualColorRole.ink,
        ),
        palette,
      );
      _drawText(labels[i], Offset(px, cy + 32), 11.5, palette.inkSecondary, canvas);
    }
  }

  void _paintPastureCount(Canvas canvas, Size size) {
    final total = (spec.metadata?['total'] as num?)?.toInt() ?? 17;
    final allBut = (spec.metadata?['allBut'] as num?)?.toInt() ?? 9;
    final box = Rect.fromCenter(center: Offset(size.width / 2, size.height / 2), width: size.width * 0.78, height: size.height * 0.72);
    canvas.drawRRect(RRect.fromRectAndRadius(box, const Radius.circular(8)), Paint()..color = palette.surface);
    canvas.drawRRect(RRect.fromRectAndRadius(box, const Radius.circular(8)), _stroke);
    _drawText('Total: $total sheep', Offset(size.width / 2, size.height * 0.36), 14, palette.inkPrimary, canvas);
    _drawText('"All but $allBut run away"', Offset(size.width / 2, size.height * 0.62), 13, palette.accent, canvas);
  }

  void _paintPillTimeline(Canvas canvas, Size size) {
    final cy = size.height * 0.5;
    final xs = [size.width * 0.2, size.width * 0.5, size.width * 0.8];
    canvas.drawLine(Offset(xs.first, cy), Offset(xs.last, cy), _stroke);
    for (var i = 0; i < 3; i++) {
      canvas.drawCircle(Offset(xs[i], cy), 12, Paint()..color = palette.accentSoft);
      canvas.drawCircle(Offset(xs[i], cy), 12, _stroke);
      _drawText('Pill ${i + 1}', Offset(xs[i], cy - 26), 11.5, palette.inkPrimary, canvas);
    }
    _drawText('30m', Offset((xs[0] + xs[1]) / 2, cy + 20), 11.5, palette.accent, canvas);
    _drawText('30m', Offset((xs[1] + xs[2]) / 2, cy + 20), 11.5, palette.accent, canvas);
  }

  void _paintElectricTrain(Canvas canvas, Size size) {
    final cy = size.height * 0.56;
    // Overhead wire (electric!)
    canvas.drawLine(Offset(24, cy - 34), Offset(size.width - 24, cy - 34), Paint()..color = palette.accent..strokeWidth = 1.6);
    // Track
    canvas.drawLine(Offset(24, cy + 24), Offset(size.width - 24, cy + 24), _stroke);
    // Train body
    final body = Rect.fromCenter(center: Offset(size.width * 0.48, cy), width: 120, height: 42);
    canvas.drawRRect(RRect.fromRectAndRadius(body, const Radius.circular(6)), Paint()..color = palette.surfaceElevated);
    canvas.drawRRect(RRect.fromRectAndRadius(body, const Radius.circular(6)), _stroke);
    _drawText('⚡ Electric • 90 km/h', body.center, 11.5, palette.inkPrimary, canvas);
    _drawText('Wind → 30 km/h', Offset(size.width * 0.5, cy - 50), 11.5, palette.inkSecondary, canvas);
  }

  void _paintEmptyHole(Canvas canvas, Size size) {
    final rect = Rect.fromCenter(center: Offset(size.width / 2, size.height * 0.54), width: 150, height: 64);
    canvas.drawRect(rect, Paint()..color = palette.surface);
    canvas.drawRect(rect, _stroke);
    _drawText('3m × 2m × 2m Hole', Offset(size.width / 2, rect.top - 14), 12, palette.inkSecondary, canvas);
    _drawText('?', rect.center, 18, palette.accent, canvas);
  }

  void _paintBrickWall(Canvas canvas, Size size) {
    final wall = Rect.fromCenter(center: Offset(size.width / 2, size.height * 0.5), width: 170, height: 64);
    canvas.drawRect(wall, Paint()..color = palette.accentSoft);
    canvas.drawRect(wall, _stroke);
    for (var r = 1; r < 3; r++) {
      final y = wall.top + wall.height * r / 3;
      canvas.drawLine(Offset(wall.left, y), Offset(wall.right, y), _stroke);
    }
    _drawText('Already-Built Wall', Offset(size.width / 2, wall.bottom + 14), 11.5, palette.inkSecondary, canvas);
  }

  void _paintDiamondPath(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    const d = 44.0;
    final path = Path()
      ..moveTo(cx, cy + d)
      ..lineTo(cx + d, cy)
      ..lineTo(cx, cy - d)
      ..lineTo(cx - d, cy)
      ..close();
    canvas.drawPath(path, Paint()..color = palette.surface);
    canvas.drawPath(path, _stroke);
    canvas.drawCircle(Offset(cx, cy + d), 5, Paint()..color = palette.accent);
    _drawText('Home', Offset(cx, cy + d + 14), 11.5, palette.accent, canvas);
    _drawText('3 Left Turns', Offset(cx, cy), 11.5, palette.inkSecondary, canvas);
  }

  void _paintDarkDrawer(Canvas canvas, Size size) {
    final box = Rect.fromCenter(center: Offset(size.width / 2, size.height / 2), width: 190, height: 76);
    canvas.drawRect(box, Paint()..color = palette.inkPrimary.withValues(alpha: 0.85));
    _drawText('10 Black • 10 White', Offset(size.width / 2, box.center.dy - 10), 12.5, palette.background, canvas);
    _drawText('Pitch Dark Drawer', Offset(size.width / 2, box.center.dy + 12), 11.5, palette.accentSoft, canvas);
  }

  void _paintPondDoubling(Canvas canvas, Size size) {
    final r = math.min(size.height * 0.34, 42.0);
    final c1 = Offset(size.width * 0.34, size.height * 0.48);
    final c2 = Offset(size.width * 0.66, size.height * 0.48);
    canvas.drawCircle(c1, r, Paint()..color = palette.surface);
    canvas.drawArc(Rect.fromCircle(center: c1, radius: r), -math.pi / 2, math.pi, true, Paint()..color = palette.successSoft);
    canvas.drawCircle(c1, r, _stroke);
    _drawText('Day ? (½)', Offset(c1.dx, c1.dy + r + 14), 11.5, palette.inkSecondary, canvas);

    canvas.drawCircle(c2, r, Paint()..color = palette.successSoft);
    canvas.drawCircle(c2, r, _stroke);
    _drawText('Day 48 (Full)', Offset(c2.dx, c2.dy + r + 14), 11.5, palette.success, canvas);
  }

  void _paintWordCompare(Canvas canvas, Size size) {
    _drawText('1× in M I N U T E', Offset(size.width / 2, size.height * 0.28), 14, palette.inkPrimary, canvas);
    _drawText('2× in M O M E N T', Offset(size.width / 2, size.height * 0.52), 14, palette.accent, canvas);
    _drawText('0× in 1000 Y E A R S', Offset(size.width / 2, size.height * 0.76), 14, palette.inkSecondary, canvas);
  }

  void _paintVerticalThrow(Canvas canvas, Size size) {
    final cx = size.width / 2;
    canvas.drawLine(Offset(cx, size.height * 0.78), Offset(cx, size.height * 0.24), _stroke);
    canvas.drawCircle(Offset(cx, size.height * 0.24), 9, Paint()..color = palette.accentSoft);
    canvas.drawCircle(Offset(cx, size.height * 0.24), 9, _stroke);
    _drawText('Returns to hand', Offset(cx, size.height * 0.88), 11.5, palette.inkSecondary, canvas);
  }

  void _paintTournamentBracket(Canvas canvas, Size size) {
    _drawText('64 Players  →  32  →  16  →  8  →  4  →  2  →  1 Champion', Offset(size.width / 2, size.height * 0.42), 12.5, palette.inkPrimary, canvas);
    _drawText('Single Elimination (1 loser per match)', Offset(size.width / 2, size.height * 0.66), 12, palette.accent, canvas);
  }

  void _paintHillSlope(Canvas canvas, Size size) {
    final p = Path()
      ..moveTo(28, size.height * 0.78)
      ..lineTo(size.width / 2, size.height * 0.24)
      ..lineTo(size.width - 28, size.height * 0.78);
    canvas.drawPath(p, _stroke);
    _drawText('10 km ↑ 20 km/h', Offset(size.width * 0.28, size.height * 0.42), 12, palette.inkPrimary, canvas);
    _drawText('10 km ↓ ? km/h', Offset(size.width * 0.72, size.height * 0.42), 12, palette.accent, canvas);
  }

  void _paintBookPages(Canvas canvas, Size size) {
    final left = Rect.fromCenter(center: Offset(size.width * 0.36, size.height * 0.48), width: 76, height: 84);
    final right = Rect.fromCenter(center: Offset(size.width * 0.64, size.height * 0.48), width: 76, height: 84);
    canvas.drawRect(left, Paint()..color = palette.surfaceElevated);
    canvas.drawRect(right, Paint()..color = palette.surfaceElevated);
    canvas.drawRect(left, _stroke);
    canvas.drawRect(right, _stroke);
    _drawText('Page 1', left.center, 13, palette.inkPrimary, canvas);
    _drawText('Page 100', right.center, 13, palette.accent, canvas);
  }

  void _paintRatioRoom(Canvas canvas, Size size) {
    final bar = Rect.fromCenter(center: Offset(size.width / 2, size.height * 0.48), width: size.width * 0.78, height: 30);
    canvas.drawRect(bar, Paint()..color = palette.surface);
    canvas.drawRect(Rect.fromLTWH(bar.left, bar.top, bar.width * 0.96, bar.height), Paint()..color = palette.accentSoft);
    canvas.drawRect(bar, _stroke);
    _drawText('99 Right-Handed  |  1 Left-Handed', Offset(size.width / 2, bar.bottom + 18), 12, palette.inkSecondary, canvas);
  }

  void _paintTowelDrops(Canvas canvas, Size size) {
    final rect = Rect.fromCenter(center: Offset(size.width / 2, size.height * 0.46), width: 78, height: 74);
    canvas.drawRect(rect, Paint()..color = palette.surface);
    canvas.drawRect(rect, _stroke);
    canvas.drawLine(Offset(rect.left - 14, rect.top), Offset(rect.right + 14, rect.top), _stroke);
    canvas.drawCircle(Offset(rect.center.dx - 14, rect.bottom + 14), 4, Paint()..color = palette.accent);
    canvas.drawCircle(Offset(rect.center.dx + 12, rect.bottom + 18), 4, Paint()..color = palette.accent);
  }

  void _paintKeycaps(Canvas canvas, Size size) {
    for (var i = 0; i < 2; i++) {
      final label = i == 0 ? 'SPACE' : 'ENTER';
      final rect = Rect.fromCenter(center: Offset(size.width * (0.34 + i * 0.32), size.height * 0.5), width: 88, height: 44);
      canvas.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(6)), Paint()..color = palette.surface);
      canvas.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(6)), _stroke);
      _drawText(label, rect.center, 12.5, palette.inkPrimary, canvas);
    }
  }

  void _paintSoundWaves(Canvas canvas, Size size) {
    final cx = size.width * 0.3;
    final cy = size.height * 0.5;
    for (var i = 1; i <= 3; i++) {
      canvas.drawArc(
        Rect.fromCircle(center: Offset(cx, cy), radius: i * 18.0),
        -math.pi / 4,
        math.pi / 2,
        false,
        _stroke,
      );
    }
    BrainDrawingPrimitives.drawElement(
      canvas,
      Rect.fromCenter(center: Offset(size.width * 0.72, cy), width: 72, height: 72),
      const VisualElement(id: 'mtn', kind: VisualElementKind.mountain),
      palette,
    );
  }

  void _paintFoldedMap(Canvas canvas, Size size) {
    final mapRect = Rect.fromCenter(center: Offset(size.width / 2, size.height / 2), width: 150, height: 84);
    canvas.drawRect(mapRect, Paint()..color = palette.surface);
    canvas.drawRect(mapRect, _stroke);
    canvas.drawLine(Offset(mapRect.left + 50, mapRect.top), Offset(mapRect.left + 50, mapRect.bottom), _stroke);
    canvas.drawLine(Offset(mapRect.left + 100, mapRect.top), Offset(mapRect.left + 100, mapRect.bottom), _stroke);
    canvas.drawCircle(mapRect.center, 5, Paint()..color = palette.accent);
  }

  void _paintNameTag(Canvas canvas, Size size) {
    final tag = Rect.fromCenter(center: Offset(size.width / 2, size.height / 2), width: 160, height: 74);
    canvas.drawRRect(RRect.fromRectAndRadius(tag, const Radius.circular(6)), Paint()..color = palette.surfaceElevated);
    canvas.drawRRect(RRect.fromRectAndRadius(tag, const Radius.circular(6)), _stroke);
    _drawText('HELLO, I AM', Offset(tag.center.dx, tag.top + 20), 11, palette.accent, canvas);
    _drawText('_________', Offset(tag.center.dx, tag.center.dy + 12), 14, palette.inkPrimary, canvas);
  }

  void _paintRainHead(Canvas canvas, Size size) {
    final cx = size.width / 2;
    for (var i = -2; i <= 2; i++) {
      canvas.drawLine(Offset(cx + i * 20, 16), Offset(cx + i * 20 - 4, 34), Paint()..color = palette.accent..strokeWidth = 1.6);
    }
    canvas.drawCircle(Offset(cx, size.height * 0.64), 22, Paint()..color = palette.surface);
    canvas.drawCircle(Offset(cx, size.height * 0.64), 22, _stroke);
  }

  void _paintStepsOutline(Canvas canvas, Size size) {
    final p = Path()..moveTo(size.width * 0.25, size.height * 0.78);
    const steps = 4;
    final stepW = (size.width * 0.5) / steps;
    final stepH = (size.height * 0.54) / steps;
    for (var i = 0; i < steps; i++) {
      final x = size.width * 0.25 + i * stepW;
      final y = size.height * 0.78 - i * stepH;
      p.lineTo(x + stepW, y);
      p.lineTo(x + stepW, y - stepH);
    }
    canvas.drawPath(p, _stroke);
  }

  void _paintOneWayStreet(Canvas canvas, Size size) {
    final sign = Rect.fromCenter(center: Offset(size.width * 0.5, size.height * 0.34), width: 124, height: 34);
    canvas.drawRect(sign, Paint()..color = palette.surface);
    canvas.drawRect(sign, _stroke);
    _drawText('ONE WAY →', sign.center, 12.5, palette.accent, canvas);
    BrainDrawingPrimitives.drawElement(
      canvas,
      Rect.fromCenter(center: Offset(size.width * 0.5, size.height * 0.72), width: 32, height: 42),
      const VisualElement(id: 'walker', kind: VisualElementKind.person),
      palette,
    );
  }

  void _paintDayNightCycle(Canvas canvas, Size size) {
    canvas.drawCircle(Offset(size.width * 0.34, size.height * 0.48), 20, Paint()..color = palette.accentSoft);
    canvas.drawCircle(Offset(size.width * 0.34, size.height * 0.48), 20, _stroke);
    _drawText('8 Days', Offset(size.width * 0.34, size.height * 0.8), 12, palette.inkPrimary, canvas);

    canvas.drawArc(
      Rect.fromCircle(center: Offset(size.width * 0.66, size.height * 0.48), radius: 20),
      0.5,
      4.5,
      false,
      _stroke,
    );
    _drawText('Nights', Offset(size.width * 0.66, size.height * 0.8), 12, palette.inkSecondary, canvas);
  }

  void _paintFieldItems(Canvas canvas, Size size) {
    canvas.drawLine(Offset(24, size.height * 0.72), Offset(size.width - 24, size.height * 0.72), _stroke);
    BrainDrawingPrimitives.drawElement(
      canvas,
      Rect.fromCenter(center: Offset(size.width * 0.3, size.height * 0.56), width: 26, height: 26),
      const VisualElement(id: 'carrot', kind: VisualElementKind.triangle, rotationDegrees: 90, colorRole: VisualColorRole.accent),
      palette,
    );
    for (var i = 0; i < 5; i++) {
      canvas.drawCircle(Offset(size.width * 0.5 + i * 16, size.height * 0.66), 4, Paint()..color = palette.inkPrimary);
    }
    _drawText('Carrot + Scarf + 5 Pebbles', Offset(size.width / 2, size.height * 0.86), 11.5, palette.inkSecondary, canvas);
  }

  void _paintCoin50Bc(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    canvas.drawCircle(c, 38, Paint()..color = palette.accentSoft);
    canvas.drawCircle(c, 38, _stroke);
    _drawText('50 BC', c, 15, palette.inkPrimary, canvas);
  }

  void _paintTwoRopes(Canvas canvas, Size size) {
    for (var r = 0; r < 2; r++) {
      final y = size.height * (0.36 + r * 0.3);
      final p = Path()..moveTo(40, y);
      for (var x = 40.0; x < size.width - 40; x += 24) {
        p.quadraticBezierTo(x + 12, y + (r == 0 ? -8 : 8), x + 24, y);
      }
      canvas.drawPath(p, _stroke);
      _drawText('Rope ${r + 1} (60 min uneven)', Offset(size.width / 2, y - 16), 11.5, palette.inkSecondary, canvas);
    }
  }

  void _paintIslandFire(Canvas canvas, Size size) {
    final island = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(size.width / 2, size.height * 0.54), width: size.width * 0.78, height: 54),
      const Radius.circular(26),
    );
    canvas.drawRRect(island, Paint()..color = palette.surface);
    canvas.drawRRect(island, _stroke);
    _drawText('Fire (W)', Offset(size.width * 0.24, size.height * 0.54), 12, palette.error, canvas);
    _drawText('Wind →', Offset(size.width * 0.5, size.height * 0.24), 12, palette.accent, canvas);
    BrainDrawingPrimitives.drawElement(
      canvas,
      Rect.fromCenter(center: Offset(size.width * 0.62, size.height * 0.54), width: 26, height: 32),
      const VisualElement(id: 'man_isl', kind: VisualElementKind.person),
      palette,
    );
  }

  void _paintTenDarkCoins(Canvas canvas, Size size) {
    final box = Rect.fromCenter(center: Offset(size.width / 2, size.height / 2), width: 210, height: 76);
    canvas.drawRect(box, Paint()..color = palette.inkPrimary.withValues(alpha: 0.85));
    _drawText('10 Coins in Darkness', Offset(size.width / 2, box.center.dy - 10), 12.5, palette.background, canvas);
    _drawText('4 Heads • 6 Tails', Offset(size.width / 2, box.center.dy + 12), 12, palette.accentSoft, canvas);
  }

  void _paintRiverChest(Canvas canvas, Size size) {
    canvas.drawRect(
      Rect.fromCenter(center: Offset(size.width / 2, size.height / 2), width: 70, height: size.height - 16),
      Paint()..color = palette.accentSoft.withValues(alpha: 0.4),
    );
    BrainDrawingPrimitives.drawElement(
      canvas,
      Rect.fromCenter(center: Offset(size.width * 0.2, size.height * 0.5), width: 46, height: 46),
      const VisualElement(id: 'chest', kind: VisualElementKind.box),
      palette,
    );
    BrainDrawingPrimitives.drawElement(
      canvas,
      Rect.fromCenter(center: Offset(size.width * 0.8, size.height * 0.5), width: 40, height: 40),
      const VisualElement(id: 'k2', kind: VisualElementKind.key),
      palette,
    );
    _drawText('River Ferry', Offset(size.width / 2, size.height * 0.86), 11.5, palette.inkSecondary, canvas);
  }

  void _paintOppositeBanks(Canvas canvas, Size size) {
    canvas.drawRect(
      Rect.fromCenter(center: Offset(size.width / 2, size.height / 2), width: 84, height: size.height - 16),
      Paint()..color = palette.accentSoft.withValues(alpha: 0.4),
    );
    BrainDrawingPrimitives.drawElement(
      canvas,
      Rect.fromCenter(center: Offset(size.width * 0.2, size.height * 0.5), width: 32, height: 44),
      const VisualElement(id: 't1', kind: VisualElementKind.person),
      palette,
    );
    BrainDrawingPrimitives.drawElement(
      canvas,
      Rect.fromCenter(center: Offset(size.width * 0.5, size.height * 0.5), width: 44, height: 40),
      const VisualElement(id: 'b1', kind: VisualElementKind.boat),
      palette,
    );
    BrainDrawingPrimitives.drawElement(
      canvas,
      Rect.fromCenter(center: Offset(size.width * 0.8, size.height * 0.5), width: 32, height: 44),
      const VisualElement(id: 't2', kind: VisualElementKind.person),
      palette,
    );
  }

  void _paintTwoHourglasses(Canvas canvas, Size size) {
    for (var i = 0; i < 2; i++) {
      final cx = size.width * (0.34 + i * 0.32);
      final cy = size.height * 0.45;
      final p = Path()
        ..moveTo(cx - 22, cy - 28)
        ..lineTo(cx + 22, cy - 28)
        ..lineTo(cx - 22, cy + 28)
        ..lineTo(cx + 22, cy + 28)
        ..close();
      canvas.drawPath(p, Paint()..color = palette.surface);
      canvas.drawPath(p, _stroke);
      _drawText(i == 0 ? '7 min' : '11 min', Offset(cx, cy + 44), 12, palette.inkPrimary, canvas);
    }
  }

  void _paintHatLine(Canvas canvas, Size size) {
    for (var i = 0; i < 5; i++) {
      final x = size.width * (0.2 + i * 0.15);
      final cy = size.height * 0.56;
      BrainDrawingPrimitives.drawElement(
        canvas,
        Rect.fromCenter(center: Offset(x, cy), width: 28, height: 40),
        VisualElement(id: 'pr_$i', kind: VisualElementKind.person),
        palette,
      );
      canvas.drawRect(
        Rect.fromCenter(center: Offset(x, cy - 24), width: 18, height: 9),
        Paint()..color = i.isEven ? palette.inkPrimary : palette.surfaceElevated,
      );
      canvas.drawRect(
        Rect.fromCenter(center: Offset(x, cy - 24), width: 18, height: 9),
        _stroke,
      );
    }
    _drawText('100 Prisoners →', Offset(size.width / 2, size.height * 0.86), 11.5, palette.inkSecondary, canvas);
  }

  void _paintMountainTrail(Canvas canvas, Size size) {
    BrainDrawingPrimitives.drawElement(
      canvas,
      Rect.fromCenter(center: Offset(size.width / 2, size.height * 0.46), width: 110, height: 76),
      const VisualElement(id: 'trail_mtn', kind: VisualElementKind.mountain),
      palette,
    );
    _drawText('8:00 AM Base ↔ 4:00 PM Summit', Offset(size.width / 2, size.height * 0.86), 11.5, palette.inkSecondary, canvas);
  }

  void _paintPirateCoins(Canvas canvas, Size size) {
    for (var i = 0; i < 5; i++) {
      final x = size.width * (0.2 + i * 0.15);
      BrainDrawingPrimitives.drawElement(
        canvas,
        Rect.fromCenter(center: Offset(x, size.height * 0.44), width: 26, height: 36),
        VisualElement(id: 'pir_$i', kind: VisualElementKind.person),
        palette,
      );
      _drawText('#${5 - i}', Offset(x, size.height * 0.72), 11.5, i == 0 ? palette.accent : palette.inkSecondary, canvas);
    }
    _drawText('100 Gold Coins', Offset(size.width / 2, size.height * 0.88), 11.5, palette.inkPrimary, canvas);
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
