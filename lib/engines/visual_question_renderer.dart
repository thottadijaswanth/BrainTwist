import 'package:material_ui/material_ui.dart';

import '../app/theme/colors.dart';
import '../models/visual_spec.dart';
import '../painters/diagram_painter.dart';
import '../painters/grid_painter.dart';
import '../painters/object_painter.dart';
import '../painters/sequence_painter.dart';

class VisualQuestionRenderer {
  VisualQuestionRenderer._();

  static CustomPainter buildPainter(VisualSpec spec, BrainPalette palette) {
    switch (spec.type) {
      case VisualType.numberGrid:
        return GridPainter(
          rows: spec.rows ?? 3,
          columns: spec.columns ?? 3,
          cells: spec.gridCells ?? const [],
          palette: palette,
        );
      case VisualType.sequenceDiagram:
        return SequenceDiagramPainter(
          nodes: spec.sequenceNodes ?? const [],
          palette: palette,
        );
      case VisualType.mathDiagram:
        return MathDiagramPainter(
          spec: spec,
          palette: palette,
        );
      case VisualType.objectComparison:
      case VisualType.objectArrangement:
      case VisualType.sceneIllustration:
        return SceneAndObjectPainter(
          spec: spec,
          palette: palette,
        );
    }
  }
}
