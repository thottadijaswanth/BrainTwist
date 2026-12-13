import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../app/theme/colors.dart';
import '../models/visual_element.dart';

class BrainDrawingPrimitives {
  BrainDrawingPrimitives._();

  static Color resolveColor(VisualColorRole role, BrainPalette p) {
    switch (role) {
      case VisualColorRole.ink:
        return p.inkPrimary;
      case VisualColorRole.accent:
        return p.accent;
      case VisualColorRole.muted:
        return p.inkSecondary;
      case VisualColorRole.success:
        return p.success;
    }
  }

  static Color resolveSoftColor(VisualColorRole role, BrainPalette p) {
    switch (role) {
      case VisualColorRole.ink:
        return p.surface;
      case VisualColorRole.accent:
        return p.accentSoft;
      case VisualColorRole.muted:
        return p.surface;
      case VisualColorRole.success:
        return p.successSoft;
    }
  }

  static void drawElement(
    Canvas canvas,
    Rect bounds,
    VisualElement element,
    BrainPalette p,
  ) {
    final color = resolveColor(element.colorRole, p);
    final soft = resolveSoftColor(element.colorRole, p);
    final scale = element.sizeScale.clamp(0.35, 1.35);
    final center = bounds.center;
    final radius = (math.min(bounds.width, bounds.height) * 0.38) * scale;
    final strokeWidth = (radius * 0.09).clamp(1.6, 2.8);

    final strokePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final fillPaint = Paint()
      ..color = element.filled ? color : soft
      ..style = PaintingStyle.fill;

    canvas.save();
    canvas.translate(center.dx, center.dy);
    if (element.rotationDegrees != 0) {
      canvas.rotate(element.rotationDegrees * math.pi / 180.0);
    }

    switch (element.kind) {
      case VisualElementKind.circle:
        if (element.filled) {
          canvas.drawCircle(Offset.zero, radius, fillPaint);
        } else {
          canvas.drawCircle(Offset.zero, radius, fillPaint);
          canvas.drawCircle(Offset.zero, radius, strokePaint);
        }
        break;

      case VisualElementKind.dot:
        canvas.drawCircle(
          Offset.zero,
          radius * 0.42,
          Paint()..color = color,
        );
        break;

      case VisualElementKind.square:
        final rect = Rect.fromCenter(
          center: Offset.zero,
          width: radius * 1.7,
          height: radius * 1.7,
        );
        if (element.filled) {
          canvas.drawRect(rect, fillPaint);
        } else {
          canvas.drawRect(rect, fillPaint);
          canvas.drawRect(rect, strokePaint);
        }
        break;

      case VisualElementKind.rectangle:
        final rect = Rect.fromCenter(
          center: Offset.zero,
          width: radius * 2.1,
          height: radius * 1.35,
        );
        if (element.filled) {
          canvas.drawRect(rect, fillPaint);
        } else {
          canvas.drawRect(rect, fillPaint);
          canvas.drawRect(rect, strokePaint);
        }
        break;

      case VisualElementKind.triangle:
        _drawPolygon(canvas, 3, radius, -math.pi / 2, element.filled, fillPaint, strokePaint);
        break;

      case VisualElementKind.diamond:
        _drawPolygon(canvas, 4, radius, 0, element.filled, fillPaint, strokePaint);
        break;

      case VisualElementKind.pentagon:
        _drawPolygon(canvas, 5, radius, -math.pi / 2, element.filled, fillPaint, strokePaint);
        break;

      case VisualElementKind.hexagon:
        _drawPolygon(canvas, 6, radius, 0, element.filled, fillPaint, strokePaint);
        break;

      case VisualElementKind.star:
        _drawStar(canvas, radius, element.filled, fillPaint, strokePaint);
        break;

      case VisualElementKind.line:
        canvas.drawLine(
          Offset(-radius, 0),
          Offset(radius, 0),
          strokePaint,
        );
        break;

      case VisualElementKind.arrow:
        canvas.drawLine(
          Offset(-radius * 0.85, 0),
          Offset(radius * 0.75, 0),
          strokePaint,
        );
        final arrowHead = Path()
          ..moveTo(radius * 0.3, -radius * 0.42)
          ..lineTo(radius * 0.85, 0)
          ..lineTo(radius * 0.3, radius * 0.42);
        canvas.drawPath(arrowHead, strokePaint);
        break;

      case VisualElementKind.apple:
        _drawApple(canvas, radius, strokePaint, p);
        break;

      case VisualElementKind.glass:
        _drawGlass(canvas, radius, element.fillLevel, strokePaint, p);
        break;

      case VisualElementKind.bottle:
        _drawBottle(canvas, radius, element.fillLevel, strokePaint, p);
        break;

      case VisualElementKind.container:
        _drawJar(canvas, radius, element.fillLevel, strokePaint, p);
        break;

      case VisualElementKind.box:
        _drawBox(canvas, radius, strokePaint, p);
        break;

      case VisualElementKind.table:
        _drawTable(canvas, radius, strokePaint);
        break;

      case VisualElementKind.chair:
        _drawChair(canvas, radius, strokePaint);
        break;

      case VisualElementKind.clock:
        _drawClock(
          canvas,
          radius,
          element.clockHour,
          element.clockMinute,
          strokePaint,
          p,
        );
        break;

      case VisualElementKind.key:
        _drawKey(canvas, radius, strokePaint);
        break;

      case VisualElementKind.door:
        _drawDoor(canvas, radius, strokePaint, p);
        break;

      case VisualElementKind.coin:
        _drawCoin(canvas, radius, strokePaint, p, element.filled);
        break;

      case VisualElementKind.candle:
        _drawCandle(canvas, radius, strokePaint, p);
        break;

      case VisualElementKind.bulb:
        _drawBulb(canvas, radius, strokePaint, p, element.filled);
        break;

      case VisualElementKind.envelope:
        _drawEnvelope(canvas, radius, strokePaint, p);
        break;

      case VisualElementKind.scale:
        _drawScale(canvas, radius, strokePaint);
        break;

      case VisualElementKind.person:
        _drawPerson(canvas, radius, strokePaint);
        break;

      case VisualElementKind.boat:
        _drawBoat(canvas, radius, strokePaint, p);
        break;

      case VisualElementKind.mountain:
        _drawMountain(canvas, radius, strokePaint, p);
        break;

      case VisualElementKind.ladder:
        _drawLadder(canvas, radius, strokePaint);
        break;

      case VisualElementKind.house:
        _drawHouse(canvas, radius, strokePaint, p);
        break;

      case VisualElementKind.cube:
        _drawCube(canvas, radius, strokePaint, p);
        break;

      case VisualElementKind.switchControl:
        _drawSwitch(canvas, radius, strokePaint, p, element.filled);
        break;

      case VisualElementKind.elevatorPanel:
        _drawElevatorPanel(canvas, radius, strokePaint, p);
        break;
    }

    canvas.restore();
  }

  static void _drawPolygon(
    Canvas canvas,
    int sides,
    double radius,
    double startAngle,
    bool filled,
    Paint fillPaint,
    Paint strokePaint,
  ) {
    final path = Path();
    for (var i = 0; i < sides; i++) {
      final angle = startAngle + (2 * math.pi * i / sides);
      final x = radius * math.cos(angle);
      final y = radius * math.sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    canvas.drawPath(path, fillPaint);
    if (!filled) {
      canvas.drawPath(path, strokePaint);
    }
  }

  static void _drawStar(
    Canvas canvas,
    double radius,
    bool filled,
    Paint fillPaint,
    Paint strokePaint,
  ) {
    final path = Path();
    final inner = radius * 0.45;
    for (var i = 0; i < 10; i++) {
      final r = i.isEven ? radius : inner;
      final angle = -math.pi / 2 + (math.pi * i / 5);
      final x = r * math.cos(angle);
      final y = r * math.sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    canvas.drawPath(path, fillPaint);
    if (!filled) {
      canvas.drawPath(path, strokePaint);
    }
  }

  static void _drawApple(
    Canvas canvas,
    double r,
    Paint stroke,
    BrainPalette p,
  ) {
    final body = Path()
      ..moveTo(0, -r * 0.45)
      ..cubicTo(r * 0.75, -r * 0.75, r * 0.95, r * 0.15, r * 0.45, r * 0.75)
      ..quadraticBezierTo(0, r * 0.95, 0, r * 0.72)
      ..quadraticBezierTo(0, r * 0.95, -r * 0.45, r * 0.75)
      ..cubicTo(-r * 0.95, r * 0.15, -r * 0.75, -r * 0.75, 0, -r * 0.45)
      ..close();
    canvas.drawPath(body, Paint()..color = p.accentSoft);
    canvas.drawPath(
      body,
      Paint()
        ..color = p.accent
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke.strokeWidth
        ..strokeJoin = StrokeJoin.round,
    );
    // Stem + leaf
    canvas.drawLine(
      Offset(0, -r * 0.45),
      Offset(r * 0.08, -r * 0.88),
      stroke,
    );
    final leaf = Path()
      ..moveTo(r * 0.08, -r * 0.75)
      ..quadraticBezierTo(r * 0.55, -r * 0.95, r * 0.45, -r * 0.55)
      ..close();
    canvas.drawPath(leaf, Paint()..color = p.successSoft);
    canvas.drawPath(
      leaf,
      Paint()
        ..color = p.success
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke.strokeWidth * 0.85,
    );
  }

  static void _drawGlass(
    Canvas canvas,
    double r,
    double fillLevel,
    Paint stroke,
    BrainPalette p,
  ) {
    final topW = r * 0.72;
    final botW = r * 0.52;
    final topY = -r * 0.85;
    final botY = r * 0.85;
    final clampedFill = fillLevel.clamp(0.0, 0.95);

    if (clampedFill > 0.01) {
      final waterTopY = botY - (botY - topY) * clampedFill;
      final t = (botY - waterTopY) / (botY - topY);
      final waterTopW = botW + (topW - botW) * t;
      final waterPath = Path()
        ..moveTo(-waterTopW, waterTopY)
        ..lineTo(waterTopW, waterTopY)
        ..lineTo(botW, botY)
        ..lineTo(-botW, botY)
        ..close();
      canvas.drawPath(waterPath, Paint()..color = p.accentSoft);
      canvas.drawLine(
        Offset(-waterTopW, waterTopY),
        Offset(waterTopW, waterTopY),
        Paint()
          ..color = p.accent
          ..strokeWidth = stroke.strokeWidth,
      );
    }

    final glassOutline = Path()
      ..moveTo(-topW, topY)
      ..lineTo(-botW, botY)
      ..lineTo(botW, botY)
      ..lineTo(topW, topY);
    canvas.drawPath(glassOutline, stroke);
    canvas.drawLine(Offset(-topW, topY), Offset(topW, topY), stroke);
  }

  static void _drawBottle(
    Canvas canvas,
    double r,
    double fillLevel,
    Paint stroke,
    BrainPalette p,
  ) {
    final clampedFill = fillLevel.clamp(0.0, 0.95);
    final bodyPath = Path()
      ..moveTo(-r * 0.22, -r * 0.95)
      ..lineTo(r * 0.22, -r * 0.95)
      ..lineTo(r * 0.22, -r * 0.55)
      ..lineTo(r * 0.55, -r * 0.25)
      ..lineTo(r * 0.55, r * 0.9)
      ..lineTo(-r * 0.55, r * 0.9)
      ..lineTo(-r * 0.55, -r * 0.25)
      ..lineTo(-r * 0.22, -r * 0.55)
      ..close();

    if (clampedFill > 0.01) {
      canvas.save();
      canvas.clipPath(bodyPath);
      final waterY = r * 0.9 - (r * 1.65) * clampedFill;
      canvas.drawRect(
        Rect.fromLTRB(-r, waterY, r, r),
        Paint()..color = p.accentSoft,
      );
      canvas.drawLine(
        Offset(-r * 0.55, waterY),
        Offset(r * 0.55, waterY),
        Paint()
          ..color = p.accent
          ..strokeWidth = stroke.strokeWidth,
      );
      canvas.restore();
    }
    canvas.drawPath(bodyPath, stroke);
  }

  static void _drawJar(
    Canvas canvas,
    double r,
    double fillLevel,
    Paint stroke,
    BrainPalette p,
  ) {
    final jarRect = RRect.fromRectAndRadius(
      Rect.fromLTRB(-r * 0.62, -r * 0.62, r * 0.62, r * 0.88),
      Radius.circular(r * 0.14),
    );
    final clampedFill = fillLevel.clamp(0.0, 0.92);
    if (clampedFill > 0.01) {
      canvas.save();
      canvas.clipRRect(jarRect);
      final liquidY = r * 0.88 - (r * 1.45) * clampedFill;
      canvas.drawRect(
        Rect.fromLTRB(-r, liquidY, r, r),
        Paint()..color = p.accentSoft,
      );
      canvas.drawLine(
        Offset(-r * 0.62, liquidY),
        Offset(r * 0.62, liquidY),
        Paint()
          ..color = p.accent
          ..strokeWidth = stroke.strokeWidth,
      );
      canvas.restore();
    }
    canvas.drawRRect(jarRect, stroke);
    canvas.drawRect(
      Rect.fromLTRB(-r * 0.44, -r * 0.85, r * 0.44, -r * 0.62),
      stroke,
    );
  }

  static void _drawBox(
    Canvas canvas,
    double r,
    Paint stroke,
    BrainPalette p,
  ) {
    final rect = Rect.fromCenter(
      center: Offset(0, r * 0.08),
      width: r * 1.45,
      height: r * 1.25,
    );
    canvas.drawRect(rect, Paint()..color = p.surface);
    canvas.drawRect(rect, stroke);
    // Lid line
    final lid = Rect.fromCenter(
      center: Offset(0, -r * 0.56),
      width: r * 1.62,
      height: r * 0.28,
    );
    canvas.drawRect(lid, Paint()..color = p.surfaceElevated);
    canvas.drawRect(lid, stroke);
  }

  static void _drawTable(Canvas canvas, double r, Paint stroke) {
    // Tabletop
    canvas.drawLine(Offset(-r * 0.95, -r * 0.15), Offset(r * 0.95, -r * 0.15), stroke);
    canvas.drawLine(Offset(-r * 0.95, 0), Offset(r * 0.95, 0), stroke);
    // Legs
    canvas.drawLine(Offset(-r * 0.72, 0), Offset(-r * 0.72, r * 0.82), stroke);
    canvas.drawLine(Offset(r * 0.72, 0), Offset(r * 0.72, r * 0.82), stroke);
  }

  static void _drawChair(Canvas canvas, double r, Paint stroke) {
    // Backrest + seat + legs
    canvas.drawLine(Offset(-r * 0.45, -r * 0.85), Offset(-r * 0.45, r * 0.85), stroke);
    canvas.drawLine(Offset(-r * 0.45, r * 0.1), Offset(r * 0.48, r * 0.1), stroke);
    canvas.drawLine(Offset(r * 0.48, r * 0.1), Offset(r * 0.48, r * 0.85), stroke);
  }

  static void _drawClock(
    Canvas canvas,
    double r,
    int hour,
    int minute,
    Paint stroke,
    BrainPalette p,
  ) {
    canvas.drawCircle(Offset.zero, r * 0.92, Paint()..color = p.surfaceElevated);
    canvas.drawCircle(Offset.zero, r * 0.92, stroke);

    // 12 tick marks
    for (var i = 0; i < 12; i++) {
      final a = -math.pi / 2 + i * math.pi / 6;
      final inner = i % 3 == 0 ? r * 0.72 : r * 0.8;
      canvas.drawLine(
        Offset(math.cos(a) * inner, math.sin(a) * inner),
        Offset(math.cos(a) * r * 0.9, math.sin(a) * r * 0.9),
        stroke,
      );
    }

    // Hour hand (moves smoothly with minutes!)
    final hourAngle =
        -math.pi / 2 + ((hour % 12) + minute / 60.0) * (math.pi / 6);
    canvas.drawLine(
      Offset.zero,
      Offset(math.cos(hourAngle) * r * 0.48, math.sin(hourAngle) * r * 0.48),
      Paint()
        ..color = p.inkPrimary
        ..strokeWidth = stroke.strokeWidth * 1.4
        ..strokeCap = StrokeCap.round,
    );

    // Minute hand
    final minAngle = -math.pi / 2 + (minute % 60) * (math.pi / 30);
    canvas.drawLine(
      Offset.zero,
      Offset(math.cos(minAngle) * r * 0.7, math.sin(minAngle) * r * 0.7),
      Paint()
        ..color = p.accent
        ..strokeWidth = stroke.strokeWidth
        ..strokeCap = StrokeCap.round,
    );

    canvas.drawCircle(Offset.zero, r * 0.08, Paint()..color = p.inkPrimary);
  }

  static void _drawKey(Canvas canvas, double r, Paint stroke) {
    canvas.drawCircle(Offset(-r * 0.45, 0), r * 0.34, stroke);
    canvas.drawLine(Offset(-r * 0.11, 0), Offset(r * 0.82, 0), stroke);
    canvas.drawLine(Offset(r * 0.48, 0), Offset(r * 0.48, r * 0.32), stroke);
    canvas.drawLine(Offset(r * 0.76, 0), Offset(r * 0.76, r * 0.38), stroke);
  }

  static void _drawDoor(Canvas canvas, double r, Paint stroke, BrainPalette p) {
    final rect = Rect.fromCenter(
      center: Offset.zero,
      width: r * 1.15,
      height: r * 1.75,
    );
    canvas.drawRect(rect, Paint()..color = p.surface);
    canvas.drawRect(rect, stroke);
    canvas.drawCircle(Offset(r * 0.34, r * 0.05), r * 0.08, Paint()..color = p.accent);
  }

  static void _drawCoin(
    Canvas canvas,
    double r,
    Paint stroke,
    BrainPalette p,
    bool filled,
  ) {
    canvas.drawCircle(
      Offset.zero,
      r * 0.78,
      Paint()..color = filled ? p.accentSoft : p.surface,
    );
    canvas.drawCircle(Offset.zero, r * 0.78, stroke);
    canvas.drawCircle(
      Offset.zero,
      r * 0.52,
      Paint()
        ..color = stroke.color.withValues(alpha: 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke.strokeWidth * 0.7,
    );
  }

  static void _drawCandle(Canvas canvas, double r, Paint stroke, BrainPalette p) {
    final body = Rect.fromLTRB(-r * 0.25, -r * 0.2, r * 0.25, r * 0.85);
    canvas.drawRect(body, Paint()..color = p.surface);
    canvas.drawRect(body, stroke);
    // Flame
    final flame = Path()
      ..moveTo(0, -r * 0.88)
      ..quadraticBezierTo(r * 0.26, -r * 0.48, 0, -r * 0.28)
      ..quadraticBezierTo(-r * 0.26, -r * 0.48, 0, -r * 0.88);
    canvas.drawPath(flame, Paint()..color = p.accentSoft);
    canvas.drawPath(
      flame,
      Paint()
        ..color = p.accent
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke.strokeWidth,
    );
  }

  static void _drawBulb(
    Canvas canvas,
    double r,
    Paint stroke,
    BrainPalette p,
    bool lit,
  ) {
    if (lit) {
      canvas.drawCircle(Offset(0, -r * 0.15), r * 0.56, Paint()..color = p.accentSoft);
    }
    canvas.drawCircle(Offset(0, -r * 0.15), r * 0.56, stroke);
    final base = Rect.fromLTRB(-r * 0.24, r * 0.4, r * 0.24, r * 0.78);
    canvas.drawRect(base, stroke);
  }

  static void _drawEnvelope(
    Canvas canvas,
    double r,
    Paint stroke,
    BrainPalette p,
  ) {
    final rect = Rect.fromCenter(
      center: Offset.zero,
      width: r * 1.75,
      height: r * 1.15,
    );
    canvas.drawRect(rect, Paint()..color = p.surfaceElevated);
    canvas.drawRect(rect, stroke);
    final flap = Path()
      ..moveTo(rect.left, rect.top)
      ..lineTo(0, r * 0.12)
      ..lineTo(rect.right, rect.top);
    canvas.drawPath(flap, stroke);
  }

  static void _drawScale(Canvas canvas, double r, Paint stroke) {
    // Pillar + base + beam + pans
    canvas.drawLine(Offset(0, -r * 0.6), Offset(0, r * 0.8), stroke);
    canvas.drawLine(Offset(-r * 0.45, r * 0.8), Offset(r * 0.45, r * 0.8), stroke);
    canvas.drawLine(Offset(-r * 0.85, -r * 0.45), Offset(r * 0.85, -r * 0.45), stroke);
    // Left pan
    canvas.drawLine(Offset(-r * 0.85, -r * 0.45), Offset(-r * 0.65, r * 0.15), stroke);
    canvas.drawLine(Offset(-r * 0.85, -r * 0.45), Offset(-r * 1.05, r * 0.15), stroke);
    canvas.drawLine(Offset(-r * 1.08, r * 0.15), Offset(-r * 0.62, r * 0.15), stroke);
    // Right pan
    canvas.drawLine(Offset(r * 0.85, -r * 0.45), Offset(r * 0.65, r * 0.15), stroke);
    canvas.drawLine(Offset(r * 0.85, -r * 0.45), Offset(r * 1.05, r * 0.15), stroke);
    canvas.drawLine(Offset(r * 0.62, r * 0.15), Offset(r * 1.08, r * 0.15), stroke);
  }

  static void _drawPerson(Canvas canvas, double r, Paint stroke) {
    canvas.drawCircle(Offset(0, -r * 0.56), r * 0.24, stroke);
    canvas.drawLine(Offset(0, -r * 0.32), Offset(0, r * 0.32), stroke);
    canvas.drawLine(Offset(-r * 0.38, -r * 0.04), Offset(r * 0.38, -r * 0.04), stroke);
    canvas.drawLine(Offset(0, r * 0.32), Offset(-r * 0.28, r * 0.82), stroke);
    canvas.drawLine(Offset(0, r * 0.32), Offset(r * 0.28, r * 0.82), stroke);
  }

  static void _drawBoat(Canvas canvas, double r, Paint stroke, BrainPalette p) {
    final hull = Path()
      ..moveTo(-r * 0.85, r * 0.1)
      ..lineTo(r * 0.85, r * 0.1)
      ..lineTo(r * 0.55, r * 0.55)
      ..lineTo(-r * 0.55, r * 0.55)
      ..close();
    canvas.drawPath(hull, Paint()..color = p.surface);
    canvas.drawPath(hull, stroke);
    canvas.drawLine(Offset(0, r * 0.1), Offset(0, -r * 0.72), stroke);
    final sail = Path()
      ..moveTo(0, -r * 0.7)
      ..lineTo(r * 0.52, -r * 0.05)
      ..lineTo(0, -r * 0.05)
      ..close();
    canvas.drawPath(sail, Paint()..color = p.accentSoft);
    canvas.drawPath(sail, stroke);
  }

  static void _drawMountain(
    Canvas canvas,
    double r,
    Paint stroke,
    BrainPalette p,
  ) {
    final peak = Path()
      ..moveTo(-r * 0.92, r * 0.68)
      ..lineTo(0, -r * 0.72)
      ..lineTo(r * 0.92, r * 0.68)
      ..close();
    canvas.drawPath(peak, Paint()..color = p.surface);
    canvas.drawPath(peak, stroke);
  }

  static void _drawLadder(Canvas canvas, double r, Paint stroke) {
    canvas.drawLine(Offset(-r * 0.32, -r * 0.85), Offset(-r * 0.32, r * 0.85), stroke);
    canvas.drawLine(Offset(r * 0.32, -r * 0.85), Offset(r * 0.32, r * 0.85), stroke);
    for (var i = -2; i <= 2; i++) {
      final y = i * r * 0.3;
      canvas.drawLine(Offset(-r * 0.32, y), Offset(r * 0.32, y), stroke);
    }
  }

  static void _drawHouse(Canvas canvas, double r, Paint stroke, BrainPalette p) {
    final roof = Path()
      ..moveTo(-r * 0.88, -r * 0.08)
      ..lineTo(0, -r * 0.78)
      ..lineTo(r * 0.88, -r * 0.08)
      ..close();
    canvas.drawPath(roof, Paint()..color = p.accentSoft);
    canvas.drawPath(roof, stroke);
    final walls = Rect.fromLTRB(-r * 0.68, -r * 0.08, r * 0.68, r * 0.75);
    canvas.drawRect(walls, Paint()..color = p.surface);
    canvas.drawRect(walls, stroke);
  }

  static void _drawCube(Canvas canvas, double r, Paint stroke, BrainPalette p) {
    final s = r * 0.62;
    final off = r * 0.32;
    final front = Rect.fromLTRB(-s, -s + off * 0.5, s * 0.6, s + off * 0.5);
    final back = front.shift(Offset(off, -off));
    canvas.drawRect(back, stroke);
    canvas.drawRect(front, Paint()..color = p.surface.withValues(alpha: 0.45));
    canvas.drawRect(front, stroke);
    canvas.drawLine(front.topLeft, back.topLeft, stroke);
    canvas.drawLine(front.topRight, back.topRight, stroke);
    canvas.drawLine(front.bottomLeft, back.bottomLeft, stroke);
    canvas.drawLine(front.bottomRight, back.bottomRight, stroke);
    // Highlight opposite corners A -> B
    canvas.drawCircle(front.bottomLeft, r * 0.09, Paint()..color = p.accent);
    canvas.drawCircle(back.topRight, r * 0.09, Paint()..color = p.accent);
  }

  static void _drawSwitch(
    Canvas canvas,
    double r,
    Paint stroke,
    BrainPalette p,
    bool on,
  ) {
    final plate = Rect.fromCenter(center: Offset.zero, width: r * 1.0, height: r * 1.45);
    canvas.drawRect(plate, Paint()..color = p.surfaceElevated);
    canvas.drawRect(plate, stroke);
    final toggle = Rect.fromCenter(
      center: Offset(0, on ? -r * 0.2 : r * 0.2),
      width: r * 0.44,
      height: r * 0.46,
    );
    canvas.drawRect(toggle, Paint()..color = on ? p.accentSoft : p.surface);
    canvas.drawRect(toggle, stroke);
  }

  static void _drawElevatorPanel(
    Canvas canvas,
    double r,
    Paint stroke,
    BrainPalette p,
  ) {
    final panel = Rect.fromCenter(center: Offset.zero, width: r * 0.95, height: r * 1.65);
    canvas.drawRect(panel, Paint()..color = p.surfaceElevated);
    canvas.drawRect(panel, stroke);
    for (var row = 0; row < 4; row++) {
      for (var col = 0; col < 2; col++) {
        final cx = (col == 0 ? -0.2 : 0.2) * r;
        final cy = (-0.52 + row * 0.34) * r;
        canvas.drawCircle(
          Offset(cx, cy),
          r * 0.11,
          Paint()..color = row == 0 ? p.accentSoft : p.surface,
        );
        canvas.drawCircle(Offset(cx, cy), r * 0.11, stroke);
      }
    }
  }
}
