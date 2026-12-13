import '../models/interaction_spec.dart';
import 'answer_validator.dart';

class InteractiveAnswerState {
  const InteractiveAnswerState({
    this.selectedIds = const {},
    this.orderedIds = const [],
    this.targetAssignments = const {},
  });

  final Set<String> selectedIds;
  final List<String> orderedIds;
  final Map<String, String> targetAssignments;

  InteractiveAnswerState copyWith({
    Set<String>? selectedIds,
    List<String>? orderedIds,
    Map<String, String>? targetAssignments,
  }) {
    return InteractiveAnswerState(
      selectedIds: selectedIds ?? this.selectedIds,
      orderedIds: orderedIds ?? this.orderedIds,
      targetAssignments: targetAssignments ?? this.targetAssignments,
    );
  }
}

class VisualInteractionEngine {
  VisualInteractionEngine._();

  static InteractiveAnswerState initialState(InteractionSpec spec) {
    switch (spec.type) {
      case InteractionType.reorderSequence:
        return InteractiveAnswerState(
          orderedIds: spec.items.map((item) => item.id).toList(),
        );
      case InteractionType.selectOne:
      case InteractionType.selectMultiple:
      case InteractionType.placeIntoTargets:
        return const InteractiveAnswerState();
    }
  }

  static bool isIncomplete(
    InteractionSpec spec,
    InteractiveAnswerState state,
  ) {
    switch (spec.type) {
      case InteractionType.selectOne:
      case InteractionType.selectMultiple:
        return state.selectedIds.isEmpty;
      case InteractionType.reorderSequence:
        return state.orderedIds.length != spec.items.length;
      case InteractionType.placeIntoTargets:
        return state.targetAssignments.length < spec.targets.length;
    }
  }

  static AnswerValidationResult validate(
    InteractionSpec spec,
    InteractiveAnswerState state,
  ) {
    if (isIncomplete(spec, state)) {
      final msg = spec.type == InteractionType.placeIntoTargets
          ? 'Please place an item into every target slot.'
          : 'Please select an answer before submitting.';
      return AnswerValidationResult(
        isCorrect: false,
        isEmpty: true,
        normalizedInput: '',
        feedbackMessage: msg,
      );
    }

    bool correct = false;
    String normalized = '';

    switch (spec.type) {
      case InteractionType.selectOne:
        final chosen = state.selectedIds.first;
        correct = spec.correctAnswerIds.length == 1 &&
            chosen == spec.correctAnswerIds.first;
        normalized = chosen;
        break;

      case InteractionType.selectMultiple:
        final expected = spec.correctAnswerIds.toSet();
        correct = state.selectedIds.length == expected.length &&
            state.selectedIds.containsAll(expected);
        normalized = (state.selectedIds.toList()..sort()).join(',');
        break;

      case InteractionType.reorderSequence:
        if (state.orderedIds.length == spec.correctAnswerIds.length) {
          correct = true;
          for (var i = 0; i < spec.correctAnswerIds.length; i++) {
            if (state.orderedIds[i] != spec.correctAnswerIds[i]) {
              correct = false;
              break;
            }
          }
        }
        normalized = state.orderedIds.join('>');
        break;

      case InteractionType.placeIntoTargets:
        final expectedPairs = <String, String>{};
        for (final entry in spec.correctAnswerIds) {
          final parts = entry.split(':');
          if (parts.length == 2) {
            expectedPairs[parts[0]] = parts[1];
          }
        }
        correct = state.targetAssignments.length == expectedPairs.length &&
            expectedPairs.entries.every(
              (e) => state.targetAssignments[e.key] == e.value,
            );
        normalized = state.targetAssignments.entries
            .map((e) => '${e.key}:${e.value}')
            .join(',');
        break;
    }

    return AnswerValidationResult(
      isCorrect: correct,
      isEmpty: false,
      normalizedInput: normalized,
      feedbackMessage: correct
          ? null
          : 'Not quite — adjust your arrangement or selection and try again.',
    );
  }
}
