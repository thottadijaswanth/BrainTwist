import '../../models/visual_element.dart';
import '../../models/visual_spec.dart';

VisualEquationRow _eq(List<String> tokens) => VisualEquationRow(
      terms: [for (final t in tokens) VisualEquationTerm(text: t)],
    );

/// Tailor-made procedural visual specifications mapped by curated question ID.
/// Ensures 100% of curated Tricky and Lateral puzzles have relevant,
/// non-spoiling illustrations matching their exact scenario data.
final Map<String, VisualSpec> curatedVisualsById = {
  // ---------------- TRICKY QUESTIONS ----------------
  'tricky_001': const VisualSpec(
    type: VisualType.sceneIllustration,
    sceneKey: 'calendar_months',
    aspectRatio: 1.9,
    caption: '12 Months of the Year',
  ),
  'tricky_002': const VisualSpec(
    type: VisualType.sceneIllustration,
    sceneKey: 'border_plane',
    aspectRatio: 2.0,
  ),
  'tricky_003': const VisualSpec(
    type: VisualType.objectArrangement,
    aspectRatio: 2.3,
    caption: 'Ark on the water',
    elements: [
      VisualElement(id: 't3_boat', kind: VisualElementKind.boat, label: 'Ark'),
      VisualElement(
        id: 't3_p1',
        kind: VisualElementKind.person,
        label: 'Moses?',
        colorRole: VisualColorRole.accent,
      ),
    ],
  ),
  'tricky_004': const VisualSpec(
    type: VisualType.mathDiagram,
    diagramStyle: MathDiagramStyle.balanceScale,
    aspectRatio: 2.1,
    metadata: {'left': '1 kg Iron', 'right': '1 kg Feathers'},
  ),
  'tricky_005': const VisualSpec(
    type: VisualType.sceneIllustration,
    sceneKey: 'race_positions',
    aspectRatio: 2.1,
    metadata: {'target': 2},
  ),
  'tricky_006': const VisualSpec(
    type: VisualType.objectArrangement,
    aspectRatio: 2.2,
    elements: [
      VisualElement(
        id: 't6_mtn',
        kind: VisualElementKind.mountain,
        label: 'Tallest Peak',
      ),
    ],
  ),
  'tricky_007': const VisualSpec(
    type: VisualType.sceneIllustration,
    sceneKey: 'pasture_count',
    aspectRatio: 2.2,
    metadata: {'total': 17, 'allBut': 9},
  ),
  'tricky_008': const VisualSpec(
    type: VisualType.objectArrangement,
    aspectRatio: 2.3,
    caption: 'Inside the dark cabin',
    elements: [
      VisualElement(id: 't8_bulb', kind: VisualElementKind.bulb, label: 'Oil Lamp'),
      VisualElement(id: 't8_cndl', kind: VisualElementKind.candle, label: 'Candle'),
      VisualElement(id: 't8_stov', kind: VisualElementKind.box, label: 'Stove'),
    ],
  ),
  'tricky_010': const VisualSpec(
    type: VisualType.sceneIllustration,
    sceneKey: 'pill_timeline',
    aspectRatio: 2.2,
  ),
  'tricky_011': const VisualSpec(
    type: VisualType.sceneIllustration,
    sceneKey: 'race_positions',
    aspectRatio: 2.1,
    metadata: {'target': 'last'},
  ),
  'tricky_012': const VisualSpec(
    type: VisualType.sceneIllustration,
    sceneKey: 'calendar_months',
    aspectRatio: 1.9,
  ),
  'tricky_014': const VisualSpec(
    type: VisualType.objectArrangement,
    aspectRatio: 2.3,
    elements: [
      VisualElement(
        id: 't14_c',
        kind: VisualElementKind.candle,
        label: 'Birthdays?',
        colorRole: VisualColorRole.accent,
      ),
    ],
  ),
  'tricky_015': const VisualSpec(
    type: VisualType.objectArrangement,
    aspectRatio: 2.2,
    caption: '180 cm tall • Size 10 shoes',
    elements: [
      VisualElement(id: 't15_p', kind: VisualElementKind.person, label: 'Butcher'),
      VisualElement(id: 't15_s', kind: VisualElementKind.scale, label: 'Shop Scale'),
    ],
  ),
  'tricky_016': VisualSpec(
    type: VisualType.sequenceDiagram,
    aspectRatio: 2.6,
    sequenceNodes: const [
      VisualSequenceNode(text: 'Nana'),
      VisualSequenceNode(text: 'Nene'),
      VisualSequenceNode(text: 'Nini'),
      VisualSequenceNode(text: 'Nono'),
      VisualSequenceNode(text: '?', isMissing: true),
    ],
  ),
  'tricky_017': const VisualSpec(
    type: VisualType.sceneIllustration,
    sceneKey: 'electric_train',
    aspectRatio: 2.1,
  ),
  'tricky_018': const VisualSpec(
    type: VisualType.sceneIllustration,
    sceneKey: 'empty_hole',
    aspectRatio: 2.2,
  ),
  'tricky_019': const VisualSpec(
    type: VisualType.sceneIllustration,
    sceneKey: 'brick_wall',
    aspectRatio: 2.2,
  ),
  'tricky_020': const VisualSpec(
    type: VisualType.objectArrangement,
    aspectRatio: 2.2,
    caption: 'One-story pink house',
    elements: [
      VisualElement(
        id: 't20_h',
        kind: VisualElementKind.house,
        label: '1 Floor',
        colorRole: VisualColorRole.accent,
      ),
    ],
  ),
  'tricky_021': const VisualSpec(
    type: VisualType.sceneIllustration,
    sceneKey: 'diamond_path',
    aspectRatio: 1.9,
  ),
  'tricky_022': VisualSpec(
    type: VisualType.mathDiagram,
    diagramStyle: MathDiagramStyle.equations,
    aspectRatio: 2.5,
    equations: [_eq(['25', '−', '5', '→', 'How many times?'])],
  ),
  'tricky_023': const VisualSpec(
    type: VisualType.sequenceDiagram,
    aspectRatio: 2.0,
    sequenceNodes: [
      VisualSequenceNode(text: 'J'),
      VisualSequenceNode(text: 'F'),
      VisualSequenceNode(text: 'M'),
      VisualSequenceNode(text: 'A'),
      VisualSequenceNode(text: 'M'),
      VisualSequenceNode(text: 'J'),
      VisualSequenceNode(text: 'J'),
      VisualSequenceNode(text: '?', isMissing: true),
    ],
  ),
  'tricky_024': const VisualSpec(
    type: VisualType.mathDiagram,
    diagramStyle: MathDiagramStyle.numberMachine,
    aspectRatio: 2.9,
    metadata: {'steps': ['30', '÷ 1/2', '+ 10', '?']},
  ),
  'tricky_025': const VisualSpec(
    type: VisualType.objectArrangement,
    aspectRatio: 2.3,
    caption: 'Shoot • Submerge • Hang • Dinner',
    elements: [
      VisualElement(id: 't25_p1', kind: VisualElementKind.person, label: 'Wife'),
      VisualElement(id: 't25_p2', kind: VisualElementKind.person, label: 'Husband'),
    ],
  ),
  'tricky_026': const VisualSpec(
    type: VisualType.sceneIllustration,
    sceneKey: 'dark_drawer',
    aspectRatio: 2.2,
  ),
  'tricky_027': VisualSpec(
    type: VisualType.mathDiagram,
    diagramStyle: MathDiagramStyle.equations,
    aspectRatio: 2.1,
    equations: [
      _eq(['5 machines', '•', '5 min', '→', '5 widgets']),
      _eq(['100 machines', '•', '? min', '→', '100 widgets']),
    ],
  ),
  'tricky_028': const VisualSpec(
    type: VisualType.objectArrangement,
    aspectRatio: 2.3,
    caption: '2 Mothers & 2 Daughters • 3 Eggs total',
    elements: [
      VisualElement(id: 't28_e1', kind: VisualElementKind.circle, label: 'Egg 1'),
      VisualElement(id: 't28_e2', kind: VisualElementKind.circle, label: 'Egg 2'),
      VisualElement(id: 't28_e3', kind: VisualElementKind.circle, label: 'Egg 3'),
    ],
  ),
  'tricky_029': VisualSpec(
    type: VisualType.mathDiagram,
    diagramStyle: MathDiagramStyle.equations,
    aspectRatio: 2.5,
    equations: [_eq(['Letters in spelling', '=', 'Numeric value'])],
  ),
  'tricky_031': const VisualSpec(
    type: VisualType.sceneIllustration,
    sceneKey: 'pond_doubling',
    aspectRatio: 2.1,
  ),
  'tricky_032': const VisualSpec(
    type: VisualType.sceneIllustration,
    sceneKey: 'word_compare',
    aspectRatio: 2.1,
  ),
  'tricky_033': const VisualSpec(
    type: VisualType.mathDiagram,
    diagramStyle: MathDiagramStyle.balanceScale,
    aspectRatio: 2.1,
    metadata: {'left': '1 Book', 'right': '\$10 + ½ Book'},
  ),
  'tricky_034': const VisualSpec(
    type: VisualType.sceneIllustration,
    sceneKey: 'vertical_throw',
    aspectRatio: 2.1,
  ),
  'tricky_036': VisualSpec(
    type: VisualType.mathDiagram,
    diagramStyle: MathDiagramStyle.equations,
    aspectRatio: 2.1,
    equations: [
      _eq(['Bat + Ball', '=', '\$1.10']),
      _eq(['Bat − Ball', '=', '\$1.00']),
      _eq(['Ball (cents)', '=', '?']),
    ],
  ),
  'tricky_037': VisualSpec(
    type: VisualType.mathDiagram,
    diagramStyle: MathDiagramStyle.equations,
    aspectRatio: 2.4,
    equations: [_eq(['a + b + c', '=', 'a × b × c'])],
  ),
  'tricky_038': VisualSpec(
    type: VisualType.mathDiagram,
    diagramStyle: MathDiagramStyle.numberMachine,
    aspectRatio: 2.9,
    metadata: {'steps': ['1990', '+20 yrs', '1970']},
  ),
  'tricky_039': const VisualSpec(
    type: VisualType.sceneIllustration,
    sceneKey: 'tournament_bracket',
    aspectRatio: 2.4,
  ),
  'tricky_040': VisualSpec(
    type: VisualType.mathDiagram,
    diagramStyle: MathDiagramStyle.numberMachine,
    aspectRatio: 2.9,
    metadata: {'steps': ['Word', '+ 2 letters', 'Shorter?']},
  ),
  'tricky_041': const VisualSpec(
    type: VisualType.sceneIllustration,
    sceneKey: 'hill_slope',
    aspectRatio: 2.1,
  ),
  'tricky_042': const VisualSpec(
    type: VisualType.objectArrangement,
    aspectRatio: 2.3,
    caption: 'Overlapping hands over 12 hours',
    elements: [
      VisualElement(
        id: 't42_clk',
        kind: VisualElementKind.clock,
        clockHour: 12,
        clockMinute: 0,
        label: '12:00',
      ),
    ],
  ),
  'tricky_043': const VisualSpec(
    type: VisualType.sequenceDiagram,
    aspectRatio: 2.7,
    sequenceNodes: [
      VisualSequenceNode(text: 'H'),
      VisualSequenceNode(text: 'H'),
      VisualSequenceNode(text: '...'),
      VisualSequenceNode(text: 'H (10th)'),
      VisualSequenceNode(text: '?', isMissing: true),
    ],
  ),
  'tricky_044': const VisualSpec(
    type: VisualType.sceneIllustration,
    sceneKey: 'book_pages',
    aspectRatio: 2.1,
  ),
  'tricky_045': VisualSpec(
    type: VisualType.mathDiagram,
    diagramStyle: MathDiagramStyle.equations,
    aspectRatio: 2.1,
    equations: [
      _eq(['\$30', '=', '\$25 Room', '+', '\$2 Bellhop', '+', '\$3 Refund']),
      _eq(['3 × \$9', '=', '\$27 Paid']),
    ],
  ),
  'tricky_046': const VisualSpec(
    type: VisualType.sceneIllustration,
    sceneKey: 'ratio_room',
    aspectRatio: 2.3,
  ),
  'tricky_048': const VisualSpec(
    type: VisualType.sequenceDiagram,
    aspectRatio: 2.8,
    sequenceNodes: [
      VisualSequenceNode(text: 'A'),
      VisualSequenceNode(text: 'F'),
      VisualSequenceNode(text: 'M'),
      VisualSequenceNode(text: 'Z'),
      VisualSequenceNode(text: '?', isMissing: true),
    ],
  ),
  'tricky_049': const VisualSpec(
    type: VisualType.objectComparison,
    aspectRatio: 2.4,
    caption: 'Compare the fill levels of all four glasses',
    elements: [
      VisualElement(id: 't49_a', kind: VisualElementKind.glass, fillLevel: 0.28, label: 'A'),
      VisualElement(id: 't49_b', kind: VisualElementKind.glass, fillLevel: 0.55, label: 'B'),
      VisualElement(id: 't49_c', kind: VisualElementKind.glass, fillLevel: 0.85, label: 'C'),
      VisualElement(id: 't49_d', kind: VisualElementKind.glass, fillLevel: 0.42, label: 'D'),
    ],
  ),
  'tricky_050': const VisualSpec(
    type: VisualType.objectComparison,
    aspectRatio: 2.4,
    caption: 'Inspect sides and corners',
    elements: [
      VisualElement(id: 't50_1', kind: VisualElementKind.triangle),
      VisualElement(id: 't50_2', kind: VisualElementKind.square),
      VisualElement(id: 't50_3', kind: VisualElementKind.circle),
      VisualElement(id: 't50_4', kind: VisualElementKind.pentagon),
    ],
  ),
  'tricky_051': const VisualSpec(
    type: VisualType.objectComparison,
    aspectRatio: 2.4,
    caption: 'Compare vessel capacities',
    elements: [
      VisualElement(id: 't51_1', kind: VisualElementKind.glass, fillLevel: 0.7),
      VisualElement(id: 't51_2', kind: VisualElementKind.bottle, fillLevel: 0.7),
      VisualElement(id: 't51_3', kind: VisualElementKind.container, fillLevel: 0.7),
    ],
  ),
  'tricky_052': const VisualSpec(
    type: VisualType.objectComparison,
    aspectRatio: 2.4,
    caption: 'Compare clock hand angles',
    elements: [
      VisualElement(id: 't52_1', kind: VisualElementKind.clock, clockHour: 3, clockMinute: 0, label: '3:00'),
      VisualElement(id: 't52_2', kind: VisualElementKind.clock, clockHour: 3, clockMinute: 15, label: '3:15'),
      VisualElement(id: 't52_3', kind: VisualElementKind.clock, clockHour: 6, clockMinute: 0, label: '6:00'),
      VisualElement(id: 't52_4', kind: VisualElementKind.clock, clockHour: 9, clockMinute: 0, label: '9:00'),
    ],
  ),
  'tricky_053': const VisualSpec(
    type: VisualType.objectComparison,
    aspectRatio: 2.4,
    caption: '50% midpoint threshold',
    elements: [
      VisualElement(id: 't53_a', kind: VisualElementKind.glass, fillLevel: 0.30, label: 'A'),
      VisualElement(id: 't53_b', kind: VisualElementKind.bottle, fillLevel: 0.75, label: 'B'),
      VisualElement(id: 't53_c', kind: VisualElementKind.container, fillLevel: 0.45, label: 'C'),
      VisualElement(id: 't53_d', kind: VisualElementKind.glass, fillLevel: 0.85, label: 'D'),
    ],
  ),
  'tricky_054': const VisualSpec(
    type: VisualType.objectComparison,
    aspectRatio: 2.4,
    caption: 'Weights: 2 kg, 5 kg, and 8 kg',
    elements: [
      VisualElement(id: 't54_1', kind: VisualElementKind.box, sizeScale: 0.75, label: '2 kg'),
      VisualElement(id: 't54_2', kind: VisualElementKind.box, sizeScale: 0.9, label: '5 kg'),
      VisualElement(id: 't54_3', kind: VisualElementKind.box, sizeScale: 1.08, label: '8 kg', colorRole: VisualColorRole.accent),
    ],
  ),

  // ---------------- LATERAL THINKING ----------------
  'lateral_001': const VisualSpec(
    type: VisualType.sceneIllustration,
    sceneKey: 'towel_drops',
    aspectRatio: 2.1,
  ),
  'lateral_003': const VisualSpec(
    type: VisualType.sceneIllustration,
    sceneKey: 'keycaps_diagram',
    aspectRatio: 2.3,
  ),
  'lateral_004': const VisualSpec(
    type: VisualType.sceneIllustration,
    sceneKey: 'sound_waves',
    aspectRatio: 2.2,
  ),
  'lateral_005': const VisualSpec(
    type: VisualType.sceneIllustration,
    sceneKey: 'empty_hole',
    aspectRatio: 2.2,
  ),
  'lateral_006': const VisualSpec(
    type: VisualType.objectArrangement,
    aspectRatio: 2.3,
    caption: 'Stays in the corner',
    elements: [
      VisualElement(id: 'l6_env', kind: VisualElementKind.envelope, label: 'Envelope'),
    ],
  ),
  'lateral_007': const VisualSpec(
    type: VisualType.sceneIllustration,
    sceneKey: 'folded_map',
    aspectRatio: 2.2,
  ),
  'lateral_008': const VisualSpec(
    type: VisualType.sceneIllustration,
    sceneKey: 'name_tag',
    aspectRatio: 2.2,
  ),
  'lateral_009': const VisualSpec(
    type: VisualType.sceneIllustration,
    sceneKey: 'rain_head',
    aspectRatio: 2.1,
  ),
  'lateral_010': const VisualSpec(
    type: VisualType.mathDiagram,
    diagramStyle: MathDiagramStyle.numberMachine,
    aspectRatio: 2.9,
    metadata: {'steps': ['Past', 'Now', '?']},
  ),
  'lateral_011': const VisualSpec(
    type: VisualType.objectArrangement,
    aspectRatio: 2.3,
    caption: 'Caught without hands',
    elements: [
      VisualElement(id: 'l11_p', kind: VisualElementKind.person),
    ],
  ),
  'lateral_012': const VisualSpec(
    type: VisualType.objectArrangement,
    aspectRatio: 2.3,
    caption: 'Same moment • Same parents • Not twins',
    elements: [
      VisualElement(id: 'l12_1', kind: VisualElementKind.person, label: 'A'),
      VisualElement(id: 'l12_2', kind: VisualElementKind.person, label: 'B'),
      VisualElement(id: 'l12_3', kind: VisualElementKind.person, label: '?', colorRole: VisualColorRole.accent),
    ],
  ),
  'lateral_013': const VisualSpec(
    type: VisualType.sceneIllustration,
    sceneKey: 'steps_outline',
    aspectRatio: 2.1,
  ),
  'lateral_014': const VisualSpec(
    type: VisualType.objectArrangement,
    aspectRatio: 2.3,
    caption: 'Fills an entire room with zero volume',
    elements: [
      VisualElement(id: 'l14_b', kind: VisualElementKind.bulb, filled: true, colorRole: VisualColorRole.accent),
    ],
  ),
  'lateral_015': const VisualSpec(
    type: VisualType.objectArrangement,
    aspectRatio: 2.3,
    caption: 'Cannot hold for 5 minutes',
    elements: [
      VisualElement(id: 'l15_c', kind: VisualElementKind.clock, clockHour: 12, clockMinute: 5, label: '5 min'),
    ],
  ),
  'lateral_016': VisualSpec(
    type: VisualType.mathDiagram,
    diagramStyle: MathDiagramStyle.equations,
    aspectRatio: 2.2,
    equations: [_eq(['Father', '+', '?', '→', 'Son'])],
  ),
  'lateral_018': const VisualSpec(
    type: VisualType.objectArrangement,
    aspectRatio: 2.3,
    caption: 'Game piece reaches a hotel',
    elements: [
      VisualElement(id: 'l18_h', kind: VisualElementKind.house, label: 'Hotel', colorRole: VisualColorRole.accent),
      VisualElement(id: 'l18_c', kind: VisualElementKind.coin, label: 'Bankrupt'),
    ],
  ),
  'lateral_019': const VisualSpec(
    type: VisualType.sceneIllustration,
    sceneKey: 'one_way_street',
    aspectRatio: 2.1,
  ),
  'lateral_020': const VisualSpec(
    type: VisualType.objectArrangement,
    aspectRatio: 2.3,
    caption: 'Filled with people — yet not a single person',
    elements: [
      VisualElement(id: 'l20_b', kind: VisualElementKind.boat, label: 'Boat'),
    ],
  ),
  'lateral_021': const VisualSpec(
    type: VisualType.mathDiagram,
    diagramStyle: MathDiagramStyle.numberMachine,
    aspectRatio: 2.9,
    metadata: {'steps': ['Maker', 'Buyer', 'User', '?']},
  ),
  'lateral_022': const VisualSpec(
    type: VisualType.objectArrangement,
    aspectRatio: 2.3,
    caption: 'Glass of water + sudden loud shock',
    elements: [
      VisualElement(id: 'l22_g', kind: VisualElementKind.glass, fillLevel: 0.75, label: 'Water'),
      VisualElement(id: 'l22_p', kind: VisualElementKind.person, label: 'Cured!'),
    ],
  ),
  'lateral_023': const VisualSpec(
    type: VisualType.sceneIllustration,
    sceneKey: 'day_night_cycle',
    aspectRatio: 2.2,
  ),
  'lateral_024': VisualSpec(
    type: VisualType.mathDiagram,
    diagramStyle: MathDiagramStyle.equations,
    aspectRatio: 2.4,
    equations: [_eq(['Forward', '=', 'Backward', '=', '180° Flipped'])],
  ),
  'lateral_025': const VisualSpec(
    type: VisualType.objectArrangement,
    aspectRatio: 2.3,
    caption: 'No streetlights • No headlights • Seen clearly',
    elements: [
      VisualElement(id: 'l25_p', kind: VisualElementKind.person, label: 'In Black'),
      VisualElement(id: 'l25_b', kind: VisualElementKind.bulb, filled: false, label: 'Lights Off'),
    ],
  ),
  'lateral_027': const VisualSpec(
    type: VisualType.objectArrangement,
    aspectRatio: 2.3,
    caption: '1 Truth-teller • 1 Liar • 1 Question',
    elements: [
      VisualElement(id: 'l27_d1', kind: VisualElementKind.door, label: 'Door A'),
      VisualElement(id: 'l27_p1', kind: VisualElementKind.person, label: 'Guard 1'),
      VisualElement(id: 'l27_p2', kind: VisualElementKind.person, label: 'Guard 2'),
      VisualElement(id: 'l27_d2', kind: VisualElementKind.door, label: 'Door B'),
    ],
  ),
  'lateral_028': const VisualSpec(
    type: VisualType.sceneIllustration,
    sceneKey: 'field_items',
    aspectRatio: 2.2,
  ),
  'lateral_029': const VisualSpec(
    type: VisualType.objectArrangement,
    aspectRatio: 2.3,
    caption: 'Soup after a shipwreck',
    elements: [
      VisualElement(id: 'l29_b', kind: VisualElementKind.boat, label: 'Shipwreck'),
      VisualElement(id: 'l29_c', kind: VisualElementKind.container, fillLevel: 0.5, label: 'Soup'),
    ],
  ),
  'lateral_030': VisualSpec(
    type: VisualType.mathDiagram,
    diagramStyle: MathDiagramStyle.equations,
    aspectRatio: 2.2,
    equations: [
      _eq(['Master A:', '5 games', '→', '3 wins']),
      _eq(['Master B:', '5 games', '→', '3 wins']),
    ],
  ),
  'lateral_031': const VisualSpec(
    type: VisualType.sceneIllustration,
    sceneKey: 'coin_50bc',
    aspectRatio: 2.2,
  ),
  'lateral_032': const VisualSpec(
    type: VisualType.objectArrangement,
    aspectRatio: 2.2,
    caption: '15-meter ladder',
    elements: [
      VisualElement(id: 'l32_l', kind: VisualElementKind.ladder, label: '15 m'),
    ],
  ),
  'lateral_034': const VisualSpec(
    type: VisualType.sceneIllustration,
    sceneKey: 'two_ropes',
    aspectRatio: 2.1,
  ),
  'lateral_036': const VisualSpec(
    type: VisualType.sceneIllustration,
    sceneKey: 'island_fire',
    aspectRatio: 2.1,
  ),
  'lateral_037': const VisualSpec(
    type: VisualType.sceneIllustration,
    sceneKey: 'ten_dark_coins',
    aspectRatio: 2.2,
  ),
  'lateral_038': VisualSpec(
    type: VisualType.mathDiagram,
    diagramStyle: MathDiagramStyle.equations,
    aspectRatio: 2.2,
    equations: [
      _eq(['If True', '→', 'Beheaded']),
      _eq(['If False', '→', 'Hanged']),
    ],
  ),
  'lateral_039': const VisualSpec(
    type: VisualType.sceneIllustration,
    sceneKey: 'river_chest',
    aspectRatio: 2.2,
  ),
  'lateral_040': const VisualSpec(
    type: VisualType.sceneIllustration,
    sceneKey: 'opposite_banks',
    aspectRatio: 2.2,
  ),
  'lateral_043': const VisualSpec(
    type: VisualType.sceneIllustration,
    sceneKey: 'two_hourglasses',
    aspectRatio: 2.1,
  ),
  'lateral_044': const VisualSpec(
    type: VisualType.sceneIllustration,
    sceneKey: 'hat_line',
    aspectRatio: 2.2,
  ),
  'lateral_045': const VisualSpec(
    type: VisualType.sceneIllustration,
    sceneKey: 'mountain_trail',
    aspectRatio: 2.1,
  ),
  'lateral_046': const VisualSpec(
    type: VisualType.objectComparison,
    aspectRatio: 2.3,
    elements: [
      VisualElement(id: 'l46_a', kind: VisualElementKind.envelope, label: 'Env A: \$100'),
      VisualElement(
        id: 'l46_b',
        kind: VisualElementKind.envelope,
        label: 'Env B: \$50 or \$200',
        colorRole: VisualColorRole.accent,
      ),
    ],
  ),
  'lateral_047': const VisualSpec(
    type: VisualType.sceneIllustration,
    sceneKey: 'pirate_coins',
    aspectRatio: 2.1,
  ),
  'lateral_049': const VisualSpec(
    type: VisualType.objectArrangement,
    aspectRatio: 2.3,
    caption: 'All three box labels are wrong',
    elements: [
      VisualElement(id: 'l49_a', kind: VisualElementKind.box, label: 'Apples'),
      VisualElement(id: 'l49_o', kind: VisualElementKind.box, label: 'Oranges'),
      VisualElement(id: 'l49_m', kind: VisualElementKind.box, label: 'Mixed', colorRole: VisualColorRole.accent),
    ],
  ),
  'lateral_050': const VisualSpec(
    type: VisualType.sceneIllustration,
    sceneKey: 'three_switches_room',
    aspectRatio: 2.1,
  ),
  'lateral_051': const VisualSpec(
    type: VisualType.sceneIllustration,
    sceneKey: 'bridge_flashlight',
    aspectRatio: 2.2,
  ),
  'lateral_052': const VisualSpec(
    type: VisualType.objectArrangement,
    aspectRatio: 2.3,
    caption: 'Sampled Apple from Box "Mixed"',
    elements: [
      VisualElement(id: 'l52_m', kind: VisualElementKind.box, label: 'Box "Mixed"'),
      VisualElement(id: 'l52_a', kind: VisualElementKind.apple, label: 'Pulled Apple'),
    ],
  ),
};
