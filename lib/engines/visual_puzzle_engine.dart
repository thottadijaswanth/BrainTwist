import '../models/interaction_spec.dart';
import '../models/question.dart';
import '../models/visual_spec.dart';

class VisualPuzzleEngine {
  VisualPuzzleEngine._();

  /// Validates that [question.visual] and [question.interaction] are internally
  /// consistent and match the underlying puzzle data.
  static bool isValid(Question question) {
    if (question.visual != null && !_isVisualValid(question, question.visual!)) {
      return false;
    }
    if (question.interaction != null &&
        !_isInteractionValid(question.interaction!)) {
      return false;
    }
    return true;
  }

  /// Returns [question] if valid, or safely strips invalid visual/interaction
  /// specifications so gameplay falls back to clean text-only presentation.
  static Question sanitize(Question question) {
    final visualOk =
        question.visual == null || _isVisualValid(question, question.visual!);
    final interactionOk = question.interaction == null ||
        _isInteractionValid(question.interaction!);

    if (visualOk && interactionOk) return question;
    return question.copyWith(
      clearVisual: !visualOk,
      clearInteraction: !interactionOk,
    );
  }

  static bool _isVisualValid(Question question, VisualSpec visual) {
    switch (visual.type) {
      case VisualType.numberGrid:
        final rows = visual.rows ?? 0;
        final cols = visual.columns ?? 0;
        final cells = visual.gridCells;
        if (rows < 2 || cols < 2 || cells == null || cells.length != rows) {
          return false;
        }
        var missingCount = 0;
        var filledCount = 0;
        for (final row in cells) {
          if (row.length != cols) return false;
          for (final cell in row) {
            if (cell == null || cell.trim().isEmpty || cell == '?') {
              missingCount++;
            } else {
              filledCount++;
            }
          }
        }
        return missingCount >= 1 && filledCount >= 2;

      case VisualType.sequenceDiagram:
        final nodes = visual.sequenceNodes;
        if (nodes == null || nodes.length < 4) return false;
        final missingCount = nodes.where((n) => n.isMissing).length;
        if (missingCount != 1) return false;

        // Verify numeric sequence visual matches underlying generator terms when present
        final metaTerms = question.generationMetadata?['terms'];
        if (metaTerms is List<dynamic> && metaTerms.isNotEmpty) {
          if (nodes.length != metaTerms.length + 1) return false;
          for (var i = 0; i < metaTerms.length; i++) {
            if (nodes[i].text != metaTerms[i].toString()) return false;
          }
        }
        return true;

      case VisualType.mathDiagram:
        switch (visual.diagramStyle) {
          case MathDiagramStyle.equations:
            return visual.equations.isNotEmpty &&
                visual.equations.every((r) => r.terms.isNotEmpty);
          case MathDiagramStyle.numberMachine:
            final steps = visual.metadata?['steps'];
            return steps is List<dynamic> && steps.length >= 3;
          case MathDiagramStyle.balanceScale:
            return visual.metadata?['left'] != null &&
                visual.metadata?['right'] != null;
          case MathDiagramStyle.geometricArea:
            final rows = (visual.metadata?['rows'] as num?)?.toInt() ?? 0;
            final cols = (visual.metadata?['cols'] as num?)?.toInt() ?? 0;
            return rows >= 1 && cols >= 1;
        }

      case VisualType.objectComparison:
      case VisualType.objectArrangement:
        if (visual.elements.isEmpty &&
            (visual.sceneKey == null || visual.sceneKey!.isEmpty)) {
          return false;
        }
        if (visual.expectedCount != null &&
            visual.elements.isNotEmpty &&
            visual.elements.length != visual.expectedCount) {
          return false;
        }
        return true;

      case VisualType.sceneIllustration:
        return (visual.sceneKey != null && visual.sceneKey!.isNotEmpty) ||
            visual.elements.isNotEmpty;
    }
  }

  static bool _isInteractionValid(InteractionSpec spec) {
    if (spec.items.isEmpty || spec.correctAnswerIds.isEmpty) return false;
    final itemIds = spec.items.map((e) => e.id).toSet();
    if (itemIds.length != spec.items.length) return false;

    switch (spec.type) {
      case InteractionType.selectOne:
        return spec.correctAnswerIds.length == 1 &&
            itemIds.contains(spec.correctAnswerIds.first);

      case InteractionType.selectMultiple:
        return spec.correctAnswerIds.every(itemIds.contains);

      case InteractionType.reorderSequence:
        return spec.correctAnswerIds.length == spec.items.length &&
            spec.correctAnswerIds.toSet().length == itemIds.length &&
            spec.correctAnswerIds.every(itemIds.contains);

      case InteractionType.placeIntoTargets:
        if (spec.targets.isEmpty) return false;
        final targetIds = spec.targets.map((t) => t.id).toSet();
        if (targetIds.length != spec.targets.length) return false;
        if (spec.correctAnswerIds.length != spec.targets.length) return false;
        for (final pair in spec.correctAnswerIds) {
          final parts = pair.split(':');
          if (parts.length != 2) return false;
          if (!targetIds.contains(parts[0]) || !itemIds.contains(parts[1])) {
            return false;
          }
        }
        return true;
    }
  }
}
