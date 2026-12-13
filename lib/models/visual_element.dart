enum VisualElementKind {
  // Geometric primitives
  circle,
  square,
  rectangle,
  triangle,
  pentagon,
  hexagon,
  diamond,
  star,
  dot,
  line,
  arrow,

  // Everyday objects
  apple,
  glass,
  bottle,
  box,
  table,
  chair,
  clock,
  key,
  door,
  container,
  coin,
  candle,
  bulb,
  envelope,
  scale,

  // Scene elements
  person,
  boat,
  mountain,
  ladder,
  house,
  cube,
  switchControl,
  elevatorPanel;

  static VisualElementKind fromKey(String key) {
    return VisualElementKind.values.firstWhere(
      (e) => e.name == key,
      orElse: () => VisualElementKind.circle,
    );
  }
}

enum VisualColorRole {
  ink,
  accent,
  muted,
  success;

  static VisualColorRole fromKey(String? key) {
    return VisualColorRole.values.firstWhere(
      (e) => e.name == key,
      orElse: () => VisualColorRole.ink,
    );
  }
}

class VisualElement {
  const VisualElement({
    required this.id,
    required this.kind,
    this.label,
    this.fillLevel = 0.0,
    this.sizeScale = 1.0,
    this.rotationDegrees = 0.0,
    this.filled = false,
    this.colorRole = VisualColorRole.ink,
    this.count = 1,
    this.dx = 0.5,
    this.dy = 0.5,
    this.clockHour = 3,
    this.clockMinute = 15,
    this.isMissing = false,
    this.metadata,
  });

  final String id;
  final VisualElementKind kind;
  final String? label;
  final double fillLevel;
  final double sizeScale;
  final double rotationDegrees;
  final bool filled;
  final VisualColorRole colorRole;
  final int count;
  final double dx;
  final double dy;
  final int clockHour;
  final int clockMinute;
  final bool isMissing;
  final Map<String, dynamic>? metadata;

  Map<String, dynamic> toJson() => {
        'id': id,
        'kind': kind.name,
        if (label != null) 'label': label,
        if (fillLevel != 0.0) 'fillLevel': fillLevel,
        if (sizeScale != 1.0) 'sizeScale': sizeScale,
        if (rotationDegrees != 0.0) 'rotationDegrees': rotationDegrees,
        if (filled) 'filled': filled,
        if (colorRole != VisualColorRole.ink) 'colorRole': colorRole.name,
        if (count != 1) 'count': count,
        if (dx != 0.5) 'dx': dx,
        if (dy != 0.5) 'dy': dy,
        if (clockHour != 3) 'clockHour': clockHour,
        if (clockMinute != 15) 'clockMinute': clockMinute,
        if (isMissing) 'isMissing': isMissing,
        if (metadata != null) 'metadata': metadata,
      };

  factory VisualElement.fromJson(Map<String, dynamic> json) {
    return VisualElement(
      id: json['id'] as String,
      kind: VisualElementKind.fromKey(json['kind'] as String),
      label: json['label'] as String?,
      fillLevel: (json['fillLevel'] as num?)?.toDouble() ?? 0.0,
      sizeScale: (json['sizeScale'] as num?)?.toDouble() ?? 1.0,
      rotationDegrees: (json['rotationDegrees'] as num?)?.toDouble() ?? 0.0,
      filled: json['filled'] as bool? ?? false,
      colorRole: VisualColorRole.fromKey(json['colorRole'] as String?),
      count: (json['count'] as num?)?.toInt() ?? 1,
      dx: (json['dx'] as num?)?.toDouble() ?? 0.5,
      dy: (json['dy'] as num?)?.toDouble() ?? 0.5,
      clockHour: (json['clockHour'] as num?)?.toInt() ?? 3,
      clockMinute: (json['clockMinute'] as num?)?.toInt() ?? 15,
      isMissing: json['isMissing'] as bool? ?? false,
      metadata: json['metadata'] as Map<String, dynamic>?,
    );
  }
}
