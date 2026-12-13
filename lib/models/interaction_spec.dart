import 'visual_element.dart';

enum InteractionType {
  selectOne,
  selectMultiple,
  reorderSequence,
  placeIntoTargets;

  static InteractionType fromKey(String key) {
    return InteractionType.values.firstWhere(
      (e) => e.name == key,
      orElse: () => InteractionType.selectOne,
    );
  }
}

class InteractionItem {
  const InteractionItem({
    required this.id,
    required this.label,
    required this.element,
    this.sublabel,
  });

  final String id;
  final String label;
  final VisualElement element;
  final String? sublabel;

  Map<String, dynamic> toJson() => {
        'id': id,
        'label': label,
        'element': element.toJson(),
        if (sublabel != null) 'sublabel': sublabel,
      };

  factory InteractionItem.fromJson(Map<String, dynamic> json) {
    return InteractionItem(
      id: json['id'] as String,
      label: json['label'] as String,
      element: VisualElement.fromJson(json['element'] as Map<String, dynamic>),
      sublabel: json['sublabel'] as String?,
    );
  }
}

class InteractionTarget {
  const InteractionTarget({
    required this.id,
    required this.label,
  });

  final String id;
  final String label;

  Map<String, dynamic> toJson() => {
        'id': id,
        'label': label,
      };

  factory InteractionTarget.fromJson(Map<String, dynamic> json) {
    return InteractionTarget(
      id: json['id'] as String,
      label: json['label'] as String,
    );
  }
}

class InteractionSpec {
  const InteractionSpec({
    required this.type,
    required this.instruction,
    required this.items,
    required this.correctAnswerIds,
    this.targets = const [],
  });

  final InteractionType type;
  final String instruction;
  final List<InteractionItem> items;

  /// For `selectOne`: `[itemId]`
  /// For `selectMultiple`: `[itemId1, itemId2, ...]`
  /// For `reorderSequence`: ordered `[itemId1, itemId2, ...]`
  /// For `placeIntoTargets`: `['targetId:itemId', ...]`
  final List<String> correctAnswerIds;
  final List<InteractionTarget> targets;

  Map<String, dynamic> toJson() => {
        'type': type.name,
        'instruction': instruction,
        'items': items.map((e) => e.toJson()).toList(),
        'correctAnswerIds': correctAnswerIds,
        if (targets.isNotEmpty)
          'targets': targets.map((e) => e.toJson()).toList(),
      };

  factory InteractionSpec.fromJson(Map<String, dynamic> json) {
    return InteractionSpec(
      type: InteractionType.fromKey(json['type'] as String),
      instruction: json['instruction'] as String,
      items: (json['items'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(InteractionItem.fromJson)
          .toList(),
      correctAnswerIds: (json['correctAnswerIds'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      targets: (json['targets'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(InteractionTarget.fromJson)
          .toList(),
    );
  }
}
