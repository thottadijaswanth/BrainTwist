import 'package:material_ui/material_ui.dart';

import '../app/theme/colors.dart';
import '../models/visual_element.dart';
import 'drawing_primitives.dart';

class ShapeElementPainter extends CustomPainter {
  const ShapeElementPainter({
    required this.element,
    required this.palette,
  });

  final VisualElement element;
  final BrainPalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    BrainDrawingPrimitives.drawElement(canvas, rect, element, palette);
  }

  @override
  bool shouldRepaint(covariant ShapeElementPainter oldDelegate) {
    return oldDelegate.element.id != element.id ||
        oldDelegate.element.kind != element.kind ||
        oldDelegate.element.fillLevel != element.fillLevel ||
        oldDelegate.element.rotationDegrees != element.rotationDegrees ||
        oldDelegate.element.filled != element.filled ||
        oldDelegate.element.colorRole != element.colorRole ||
        oldDelegate.palette != palette;
  }
}
