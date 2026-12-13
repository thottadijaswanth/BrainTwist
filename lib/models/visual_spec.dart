import 'visual_element.dart';

enum VisualType {
  numberGrid,
  sequenceDiagram,
  mathDiagram,
  objectComparison,
  objectArrangement,
  sceneIllustration;

  static VisualType fromKey(String key) {
    return VisualType.values.firstWhere(
      (e) => e.name == key,
      orElse: () => VisualType.mathDiagram,
    );
  }
}

class VisualSequenceNode {
  const VisualSequenceNode({
    this.text,
    this.element,
    this.isMissing = false,
  });

  final String? text;
  final VisualElement? element;
  final bool isMissing;

  Map<String, dynamic> toJson() => {
        if (text != null) 'text': text,
        if (element != null) 'element': element!.toJson(),
        if (isMissing) 'isMissing': isMissing,
      };

  factory VisualSequenceNode.fromJson(Map<String, dynamic> json) {
    return VisualSequenceNode(
      text: json['text'] as String?,
      element: json['element'] is Map<String, dynamic>
          ? VisualElement.fromJson(json['element'] as Map<String, dynamic>)
          : null,
      isMissing: json['isMissing'] as bool? ?? false,
    );
  }
}

class VisualEquationTerm {
  const VisualEquationTerm({
    this.text,
    this.element,
  });

  final String? text;
  final VisualElement? element;

  Map<String, dynamic> toJson() => {
        if (text != null) 'text': text,
        if (element != null) 'element': element!.toJson(),
      };

  factory VisualEquationTerm.fromJson(Map<String, dynamic> json) {
    return VisualEquationTerm(
      text: json['text'] as String?,
      element: json['element'] is Map<String, dynamic>
          ? VisualElement.fromJson(json['element'] as Map<String, dynamic>)
          : null,
    );
  }
}

class VisualEquationRow {
  const VisualEquationRow({required this.terms});

  final List<VisualEquationTerm> terms;

  Map<String, dynamic> toJson() => {
        'terms': terms.map((t) => t.toJson()).toList(),
      };

  factory VisualEquationRow.fromJson(Map<String, dynamic> json) {
    return VisualEquationRow(
      terms: (json['terms'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(VisualEquationTerm.fromJson)
          .toList(),
    );
  }
}

enum MathDiagramStyle {
  equations,
  numberMachine,
  balanceScale,
  geometricArea;

  static MathDiagramStyle fromKey(String? key) {
    return MathDiagramStyle.values.firstWhere(
      (e) => e.name == key,
      orElse: () => MathDiagramStyle.equations,
    );
  }
}

class VisualSpec {
  const VisualSpec({
    required this.type,
    this.caption,
    this.rows,
    this.columns,
    this.gridCells,
    this.sequenceNodes,
    this.elements = const [],
    this.equations = const [],
    this.diagramStyle = MathDiagramStyle.equations,
    this.sceneKey,
    this.aspectRatio = 1.75,
    this.expectedCount,
    this.metadata,
  });

  final VisualType type;
  final String? caption;
  final int? rows;
  final int? columns;
  final List<List<String?>>? gridCells;
  final List<VisualSequenceNode>? sequenceNodes;
  final List<VisualElement> elements;
  final List<VisualEquationRow> equations;
  final MathDiagramStyle diagramStyle;
  final String? sceneKey;
  final double aspectRatio;
  final int? expectedCount;
  final Map<String, dynamic>? metadata;

  Map<String, dynamic> toJson() => {
        'type': type.name,
        if (caption != null) 'caption': caption,
        if (rows != null) 'rows': rows,
        if (columns != null) 'columns': columns,
        if (gridCells != null) 'gridCells': gridCells,
        if (sequenceNodes != null)
          'sequenceNodes': sequenceNodes!.map((n) => n.toJson()).toList(),
        if (elements.isNotEmpty)
          'elements': elements.map((e) => e.toJson()).toList(),
        if (equations.isNotEmpty)
          'equations': equations.map((e) => e.toJson()).toList(),
        if (diagramStyle != MathDiagramStyle.equations)
          'diagramStyle': diagramStyle.name,
        if (sceneKey != null) 'sceneKey': sceneKey,
        'aspectRatio': aspectRatio,
        if (expectedCount != null) 'expectedCount': expectedCount,
        if (metadata != null) 'metadata': metadata,
      };

  factory VisualSpec.fromJson(Map<String, dynamic> json) {
    final rawGrid = json['gridCells'] as List<dynamic>?;
    final parsedGrid = rawGrid
        ?.map(
          (row) => (row as List<dynamic>)
              .map((cell) => cell?.toString())
              .toList(),
        )
        .toList();

    final rawNodes = json['sequenceNodes'] as List<dynamic>?;
    final parsedNodes = rawNodes
        ?.whereType<Map<String, dynamic>>()
        .map(VisualSequenceNode.fromJson)
        .toList();

    return VisualSpec(
      type: VisualType.fromKey(json['type'] as String),
      caption: json['caption'] as String?,
      rows: (json['rows'] as num?)?.toInt(),
      columns: (json['columns'] as num?)?.toInt(),
      gridCells: parsedGrid,
      sequenceNodes: parsedNodes,
      elements: (json['elements'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(VisualElement.fromJson)
          .toList(),
      equations: (json['equations'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(VisualEquationRow.fromJson)
          .toList(),
      diagramStyle: MathDiagramStyle.fromKey(json['diagramStyle'] as String?),
      sceneKey: json['sceneKey'] as String?,
      aspectRatio: (json['aspectRatio'] as num?)?.toDouble() ?? 1.75,
      expectedCount: (json['expectedCount'] as num?)?.toInt(),
      metadata: json['metadata'] as Map<String, dynamic>?,
    );
  }
}
