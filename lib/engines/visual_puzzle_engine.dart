import '../models/interaction_spec.dart';
import '../models/question.dart';
import '../models/visual_element.dart';
import '../models/visual_spec.dart';

class VisualPuzzleEngine {
  VisualPuzzleEngine._();

  /// Returns true when [question] has a non-null, renderable visual specification
  /// consistent with its puzzle data (and valid interaction spec, if interactive).
  static bool isValid(Question question) {
    if (question.visual == null || !_isVisualValid(question, question.visual!)) {
      return false;
    }
    if (question.interaction != null &&
        !_isInteractionValid(question.interaction!)) {
      return false;
    }
    return true;
  }

  /// Ensures [question] ALWAYS has a valid, relevant [VisualSpec] before display.
  /// Never silently falls back to a text-only question.
  static Question ensureVisual(Question question) {
    final interactionOk = question.interaction == null ||
        _isInteractionValid(question.interaction!);
    final visualOk =
        question.visual != null && _isVisualValid(question, question.visual!);

    if (visualOk && interactionOk) return question;

    final safeQuestion = interactionOk
        ? question
        : question.copyWith(clearInteraction: true);

    if (visualOk) return safeQuestion;

    return safeQuestion.copyWith(
      visual: buildContextualVisual(safeQuestion),
    );
  }

  /// Alias retained for callers sanitizing potentially invalid specs.
  static Question sanitize(Question question) => ensureVisual(question);

  /// Generates a relevant procedural [VisualSpec] from [question]'s own metadata,
  /// prompt tokens, or interaction items so no question is ever text-only.
  static VisualSpec buildContextualVisual(Question question) {
    // 1. Sequence metadata terms -> exact sequence diagram
    final metaTerms = question.generationMetadata?['terms'];
    if (metaTerms is List<dynamic> && metaTerms.length >= 4) {
      return VisualSpec(
        type: VisualType.sequenceDiagram,
        aspectRatio: metaTerms.length > 5 ? 2.15 : 2.9,
        sequenceNodes: [
          for (final t in metaTerms) VisualSequenceNode(text: '$t'),
          const VisualSequenceNode(text: '?', isMissing: true),
        ],
      );
    }

    // 2. Interactive items -> arrange matching objects
    if (question.interaction != null && question.interaction!.items.isNotEmpty) {
      return VisualSpec(
        type: VisualType.objectArrangement,
        aspectRatio: 2.3,
        caption: question.interaction!.instruction,
        elements: question.interaction!.items
            .take(4)
            .map((item) => item.element)
            .toList(),
      );
    }

    // 3. Sequence prompt token extraction
    if (question.category == PuzzleCategory.sequencePuzzles) {
      final matches = RegExp(r'-?\d+').allMatches(question.prompt).toList();
      if (matches.length >= 4) {
        return VisualSpec(
          type: VisualType.sequenceDiagram,
          aspectRatio: 2.6,
          sequenceNodes: [
            for (final m in matches.take(6))
              VisualSequenceNode(text: m.group(0)),
            const VisualSequenceNode(text: '?', isMissing: true),
          ],
        );
      }
    }

    // 4. Mathematical prompt token extraction
    if (question.category == PuzzleCategory.mathematicalPuzzles) {
      final nums = RegExp(r'-?\d+')
          .allMatches(question.prompt)
          .map((m) => m.group(0)!)
          .take(4)
          .toList();
      if (nums.isNotEmpty) {
        return VisualSpec(
          type: VisualType.mathDiagram,
          diagramStyle: MathDiagramStyle.equations,
          aspectRatio: 2.4,
          equations: [
            VisualEquationRow(
              terms: [
                for (var i = 0; i < nums.length; i++) ...[
                  if (i > 0) const VisualEquationTerm(text: '•'),
                  VisualEquationTerm(text: nums[i]),
                ],
                const VisualEquationTerm(text: '→'),
                const VisualEquationTerm(text: '?'),
              ],
            ),
          ],
        );
      }
    }

    // 5. Keyword-matched everyday/scene objects from prompt
    final matchedElements = _extractObjectsFromPrompt(question.prompt);
    if (matchedElements.isNotEmpty) {
      return VisualSpec(
        type: VisualType.objectArrangement,
        aspectRatio: 2.2,
        elements: matchedElements,
      );
    }

    // 6. Clean category-relevant reasoning diagram
    return VisualSpec(
      type: VisualType.mathDiagram,
      diagramStyle: MathDiagramStyle.equations,
      aspectRatio: 2.4,
      equations: [
        VisualEquationRow(
          terms: [
            VisualEquationTerm(
              element: VisualElement(
                id: 'ctx_${question.id}',
                kind: question.category == PuzzleCategory.lateralThinking
                    ? VisualElementKind.bulb
                    : VisualElementKind.scale,
                colorRole: VisualColorRole.accent,
              ),
            ),
            const VisualEquationTerm(text: '→'),
            const VisualEquationTerm(text: '?'),
          ],
        ),
      ],
    );
  }

  static List<VisualElement> _extractObjectsFromPrompt(String prompt) {
    final lower = prompt.toLowerCase();
    const keywordMap = <String, VisualElementKind>{
      'clock': VisualElementKind.clock,
      'apple': VisualElementKind.apple,
      'glass': VisualElementKind.glass,
      'bottle': VisualElementKind.bottle,
      'box': VisualElementKind.box,
      'table': VisualElementKind.table,
      'chair': VisualElementKind.chair,
      'key': VisualElementKind.key,
      'door': VisualElementKind.door,
      'coin': VisualElementKind.coin,
      'candle': VisualElementKind.candle,
      'bulb': VisualElementKind.bulb,
      'envelope': VisualElementKind.envelope,
      'scale': VisualElementKind.scale,
      'weigh': VisualElementKind.scale,
      'boat': VisualElementKind.boat,
      'ship': VisualElementKind.boat,
      'mountain': VisualElementKind.mountain,
      'ladder': VisualElementKind.ladder,
      'house': VisualElementKind.house,
      'cube': VisualElementKind.cube,
      'switch': VisualElementKind.switchControl,
      'elevator': VisualElementKind.elevatorPanel,
    };

    final found = <VisualElement>[];
    for (final entry in keywordMap.entries) {
      if (lower.contains(entry.key)) {
        found.add(
          VisualElement(
            id: 'auto_${entry.key}',
            kind: entry.value,
            colorRole: found.isEmpty
                ? VisualColorRole.accent
                : VisualColorRole.ink,
          ),
        );
        if (found.length >= 3) break;
      }
    }
    return found;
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
