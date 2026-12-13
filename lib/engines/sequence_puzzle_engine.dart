import 'dart:math';

import '../core/constants/app_constants.dart';
import '../models/interaction_spec.dart';
import '../models/question.dart';
import '../models/visual_element.dart';
import '../models/visual_spec.dart';
import 'visual_puzzle_engine.dart';

class SequencePuzzleEngine {
  SequencePuzzleEngine._();

  static const List<int> _primes = [
    2,
    3,
    5,
    7,
    11,
    13,
    17,
    19,
    23,
    29,
    31,
    37,
    41,
    43,
    47,
    53,
    59,
    61,
    67,
    71,
  ];

  static Question generate({
    required DifficultyStage difficulty,
    required int seed,
    String? customId,
  }) {
    final rng = Random(seed);
    final id = customId ??
        'seq_v${AppConstants.questionBankVersion}_${difficulty.name}_$seed';

    for (var attempt = 0; attempt < 5; attempt++) {
      final candidate = _generateByDifficulty(
        difficulty: difficulty,
        rng: rng,
        id: id,
        seed: seed,
      );
      if (candidate != null) {
        return VisualPuzzleEngine.sanitize(candidate);
      }
    }

    return _buildSequence(
      id: id,
      difficulty: difficulty,
      terms: const [2, 4, 8, 16, 32],
      answer: 64,
      hint1: 'Look at the ratio between consecutive terms.',
      hint2: 'Each term is multiplied by 2.',
      explanation: 'Geometric progression (×2): 32 × 2 = 64.',
      template: 'fallback_geom',
      seed: seed,
    )!;
  }

  static bool isValidTerms(List<int> terms, int answer) {
    if (terms.length < 5) return false;
    if (terms.toSet().length <= 1) return false;
    if (answer.abs() > 1000000) return false;
    for (final t in terms) {
      if (t.abs() > 1000000) return false;
    }
    return true;
  }

  static Question? _generateByDifficulty({
    required DifficultyStage difficulty,
    required Random rng,
    required String id,
    required int seed,
  }) {
    switch (difficulty) {
      case DifficultyStage.beginner:
        final v = rng.nextInt(4);
        if (v == 0) return _beginnerArithmetic(rng, id, seed);
        if (v == 1) return _beginnerGeometric(rng, id, seed);
        if (v == 2) return _beginnerShapeCycle(rng, id, seed);
        return _beginnerDecreasing(rng, id, seed);

      case DifficultyStage.easy:
        final v = rng.nextInt(4);
        if (v == 0) return _easySquares(rng, id, seed);
        if (v == 1) return _easyIncreasingDiff(rng, id, seed);
        if (v == 2) return _easyRotatingShape(rng, id, seed);
        return _easyAlternatingAddSub(rng, id, seed);

      case DifficultyStage.medium:
        final v = rng.nextInt(4);
        if (v == 0) return _mediumFibonacci(rng, id, seed);
        if (v == 1) return _mediumPronic(rng, id, seed);
        if (v == 2) return _mediumPolygonSides(rng, id, seed);
        return _mediumMultiplyAdd(rng, id, seed);

      case DifficultyStage.hard:
        final v = rng.nextInt(3);
        if (v == 0) return _hardPrimes(rng, id, seed);
        if (v == 1) return _hardInterleaved(rng, id, seed);
        return _hardSecondOrder(rng, id, seed);

      case DifficultyStage.expert:
        final v = rng.nextInt(3);
        if (v == 0) return _expertTribonacci(rng, id, seed);
        if (v == 1) return _expertMultiplicativeSteps(rng, id, seed);
        return _expertAlternatingMulAdd(rng, id, seed);

      case DifficultyStage.master:
        final v = rng.nextInt(3);
        if (v == 0) return _masterCubeOffset(rng, id, seed);
        if (v == 1) return _masterPellRecurrence(rng, id, seed);
        return _masterSquareDifferences(rng, id, seed);
    }
  }

  static Question? _buildSequence({
    required String id,
    required DifficultyStage difficulty,
    required List<int> terms,
    required int answer,
    required String hint1,
    required String hint2,
    required String explanation,
    required String template,
    required int seed,
  }) {
    if (!isValidTerms(terms, answer)) return null;
    final ansStr = answer.toString();
    final nodes = <VisualSequenceNode>[
      for (final t in terms) VisualSequenceNode(text: '$t'),
      const VisualSequenceNode(text: '?', isMissing: true),
    ];
    return Question(
      id: id,
      category: PuzzleCategory.sequencePuzzles,
      prompt: 'What number completes the sequence?',
      difficulty: difficulty,
      correctAnswer: ansStr,
      acceptedAnswers: [ansStr],
      inputType: AnswerInputType.numeric,
      hint1: hint1,
      hint2: hint2,
      explanation: explanation,
      source: QuestionSource.generated,
      visual: VisualSpec(
        type: VisualType.sequenceDiagram,
        sequenceNodes: nodes,
        aspectRatio: terms.length > 5 ? 2.15 : 2.9,
      ),
      generationMetadata: {
        'seed': seed,
        'template': template,
        'terms': terms,
        'version': AppConstants.questionBankVersion,
      },
    );
  }

  static Question _beginnerShapeCycle(Random rng, String id, int seed) {
    final threeCycle = rng.nextBool();
    final shapes = threeCycle
        ? [
            (VisualElementKind.circle, 'Circle'),
            (VisualElementKind.square, 'Square'),
            (VisualElementKind.triangle, 'Triangle'),
          ]
        : [
            (VisualElementKind.circle, 'Circle'),
            (VisualElementKind.square, 'Square'),
          ];
    final seqLen = threeCycle ? 5 : 4;
    final nodes = <VisualSequenceNode>[];
    for (var i = 0; i < seqLen; i++) {
      final s = shapes[i % shapes.length];
      nodes.add(
        VisualSequenceNode(
          element: VisualElement(
            id: 'seq_s_$i',
            kind: s.$1,
            filled: i.isEven,
            colorRole: i.isEven ? VisualColorRole.accent : VisualColorRole.ink,
          ),
        ),
      );
    }
    nodes.add(const VisualSequenceNode(text: '?', isMissing: true));

    final nextIdx = seqLen % shapes.length;
    final nextShape = shapes[nextIdx];
    final nextFilled = seqLen.isEven;

    final options = <InteractionItem>[
      InteractionItem(
        id: 'opt_circle_fill',
        label: 'Filled Circle',
        element: const VisualElement(
          id: 'opt_cf',
          kind: VisualElementKind.circle,
          filled: true,
          colorRole: VisualColorRole.accent,
        ),
      ),
      InteractionItem(
        id: 'opt_square_out',
        label: 'Outline Square',
        element: const VisualElement(
          id: 'opt_so',
          kind: VisualElementKind.square,
          filled: false,
          colorRole: VisualColorRole.ink,
        ),
      ),
      InteractionItem(
        id: 'opt_triangle_fill',
        label: 'Filled Triangle',
        element: const VisualElement(
          id: 'opt_tf',
          kind: VisualElementKind.triangle,
          filled: true,
          colorRole: VisualColorRole.accent,
        ),
      ),
      InteractionItem(
        id: 'opt_triangle_out',
        label: 'Outline Triangle',
        element: const VisualElement(
          id: 'opt_to',
          kind: VisualElementKind.triangle,
          filled: false,
          colorRole: VisualColorRole.ink,
        ),
      ),
    ];

    final correctId = threeCycle
        ? 'opt_triangle_out'
        : 'opt_circle_fill';

    // Ensure matching option is accurate for both cycles:
    final _ = nextFilled;
    final correctLabel = threeCycle ? 'Outline Triangle' : 'Filled Circle';

    return Question(
      id: id,
      category: PuzzleCategory.sequencePuzzles,
      prompt: 'Which shape completes the visual pattern?',
      difficulty: DifficultyStage.beginner,
      correctAnswer: correctLabel,
      acceptedAnswers: [correctLabel, nextShape.$2],
      inputType: AnswerInputType.text,
      hint1: 'Watch both the shape order and whether each shape is filled or outlined.',
      hint2: threeCycle
          ? 'The sequence repeats Circle, Square, Triangle while alternating filled and outline.'
          : 'It alternates between Filled Circle and Outline Square.',
      explanation: threeCycle
          ? 'The 3-shape cycle (Circle, Square, Triangle) and filled/outline alternation give an Outline Triangle next.'
          : 'The pattern alternates Filled Circle and Outline Square, so Filled Circle comes next.',
      source: QuestionSource.generated,
      visual: VisualSpec(
        type: VisualType.sequenceDiagram,
        sequenceNodes: nodes,
        aspectRatio: seqLen > 4 ? 2.15 : 2.9,
      ),
      interaction: InteractionSpec(
        type: InteractionType.selectOne,
        instruction: 'Tap the shape that belongs in the ? slot.',
        items: options,
        correctAnswerIds: [correctId],
      ),
      generationMetadata: {
        'seed': seed,
        'template': 'b_shape_cycle',
        'version': AppConstants.questionBankVersion,
      },
    );
  }

  static Question _easyRotatingShape(Random rng, String id, int seed) {
    final cw = rng.nextBool();
    final step = cw ? 90.0 : -90.0;
    final startAngle = (rng.nextInt(4) * 90).toDouble();
    final nodes = <VisualSequenceNode>[];
    for (var i = 0; i < 4; i++) {
      final angle = (startAngle + i * step) % 360;
      nodes.add(
        VisualSequenceNode(
          element: VisualElement(
            id: 'rot_$i',
            kind: VisualElementKind.arrow,
            rotationDegrees: angle,
            colorRole: VisualColorRole.ink,
          ),
        ),
      );
    }
    nodes.add(const VisualSequenceNode(text: '?', isMissing: true));
    final expectedAngle = ((startAngle + 4 * step) % 360 + 360) % 360;

    String angleName(double deg) {
      final norm = ((deg % 360) + 360) % 360;
      if (norm == 0) return 'Right (→)';
      if (norm == 90) return 'Down (↓)';
      if (norm == 180) return 'Left (←)';
      return 'Up (↑)';
    }

    final options = [
      for (final deg in [0.0, 90.0, 180.0, 270.0])
        InteractionItem(
          id: 'rot_opt_${deg.toInt()}',
          label: angleName(deg),
          element: VisualElement(
            id: 'rot_el_${deg.toInt()}',
            kind: VisualElementKind.arrow,
            rotationDegrees: deg,
            colorRole: VisualColorRole.accent,
          ),
        ),
    ];

    final correctId = 'rot_opt_${expectedAngle.toInt()}';
    return Question(
      id: id,
      category: PuzzleCategory.sequencePuzzles,
      prompt: 'Which arrow direction comes next in the rotation sequence?',
      difficulty: DifficultyStage.easy,
      correctAnswer: angleName(expectedAngle),
      acceptedAnswers: [angleName(expectedAngle)],
      inputType: AnswerInputType.text,
      hint1: 'Follow how the arrow turns from one box to the next.',
      hint2: cw
          ? 'The arrow rotates 90° clockwise each step.'
          : 'The arrow rotates 90° counter-clockwise each step.',
      explanation:
          'Rotating 90° ${cw ? 'clockwise' : 'counter-clockwise'} at each step returns the arrow to ${angleName(expectedAngle)}.',
      source: QuestionSource.generated,
      visual: VisualSpec(
        type: VisualType.sequenceDiagram,
        sequenceNodes: nodes,
        aspectRatio: 2.9,
      ),
      interaction: InteractionSpec(
        type: InteractionType.selectOne,
        instruction: 'Tap the arrow orientation that comes next.',
        items: options,
        correctAnswerIds: [correctId],
      ),
      generationMetadata: {
        'seed': seed,
        'template': 'e_rotating_arrow',
        'version': AppConstants.questionBankVersion,
      },
    );
  }

  static Question _mediumPolygonSides(Random rng, String id, int seed) {
    final shapes = [
      VisualElementKind.triangle,
      VisualElementKind.square,
      VisualElementKind.pentagon,
      VisualElementKind.hexagon,
    ];
    const answer = 7;
    final nodes = [
      for (var i = 0; i < shapes.length; i++)
        VisualSequenceNode(
          element: VisualElement(
            id: 'poly_$i',
            kind: shapes[i],
            colorRole: i == 0 ? VisualColorRole.accent : VisualColorRole.ink,
          ),
        ),
      const VisualSequenceNode(text: '?', isMissing: true),
    ];

    return Question(
      id: id,
      category: PuzzleCategory.sequencePuzzles,
      prompt:
          'How many straight sides would the next polygon in this sequence have?',
      difficulty: DifficultyStage.medium,
      correctAnswer: '$answer',
      acceptedAnswers: const ['$answer', 'seven'],
      inputType: AnswerInputType.numeric,
      hint1: 'Count the number of sides on each polygon from left to right.',
      hint2: 'The side counts increase by 1 each step: 3, 4, 5, 6...',
      explanation:
          'Side counts follow 3 (triangle), 4 (square), 5 (pentagon), 6 (hexagon), so the next polygon has 7 sides (a heptagon).',
      source: QuestionSource.generated,
      visual: VisualSpec(
        type: VisualType.sequenceDiagram,
        sequenceNodes: nodes,
        aspectRatio: 2.9,
      ),
      generationMetadata: {
        'seed': seed,
        'template': 'm_polygon_sides',
        'version': AppConstants.questionBankVersion,
      },
    );
  }

  // ---------------- BEGINNER ----------------

  static Question? _beginnerArithmetic(Random rng, String id, int seed) {
    final start = 2 + rng.nextInt(15);
    final step = 3 + rng.nextInt(9);
    final terms = List.generate(5, (i) => start + i * step);
    final answer = start + 5 * step;
    return _buildSequence(
      id: id,
      difficulty: DifficultyStage.beginner,
      terms: terms,
      answer: answer,
      hint1: 'Look at the difference between consecutive numbers.',
      hint2: 'Each term increases by the same constant value.',
      explanation:
          'Arithmetic sequence adding $step each step: ${terms.last} + $step = $answer.',
      template: 'b_arith',
      seed: seed,
    );
  }

  static Question? _beginnerGeometric(Random rng, String id, int seed) {
    final ratio = 2 + rng.nextInt(2); // 2 or 3
    final start = 1 + rng.nextInt(4);
    final terms = <int>[start];
    for (var i = 1; i < 5; i++) {
      terms.add(terms.last * ratio);
    }
    final answer = terms.last * ratio;
    return _buildSequence(
      id: id,
      difficulty: DifficultyStage.beginner,
      terms: terms,
      answer: answer,
      hint1: 'Addition does not stay constant here — check multiplication.',
      hint2: 'Each number is multiplied by $ratio.',
      explanation:
          'Geometric sequence multiplying by $ratio each step: ${terms.last} × $ratio = $answer.',
      template: 'b_geom',
      seed: seed,
    );
  }

  static Question? _beginnerDecreasing(Random rng, String id, int seed) {
    final step = 4 + rng.nextInt(8);
    final start = step * 6 + 3 + rng.nextInt(20);
    final terms = List.generate(5, (i) => start - i * step);
    final answer = start - 5 * step;
    return _buildSequence(
      id: id,
      difficulty: DifficultyStage.beginner,
      terms: terms,
      answer: answer,
      hint1: 'Notice that the numbers decrease steadily.',
      hint2: 'Subtract the same fixed amount at each step.',
      explanation:
          'Decreasing arithmetic sequence subtracting $step each step: ${terms.last} − $step = $answer.',
      template: 'b_dec',
      seed: seed,
    );
  }

  // ---------------- EASY ----------------

  static Question? _easySquares(Random rng, String id, int seed) {
    final offset = rng.nextInt(4); // 0..3
    final startN = 1 + rng.nextInt(4);
    final terms = List.generate(5, (i) {
      final n = startN + i;
      return n * n + offset;
    });
    final nextN = startN + 5;
    final answer = nextN * nextN + offset;
    return _buildSequence(
      id: id,
      difficulty: DifficultyStage.easy,
      terms: terms,
      answer: answer,
      hint1: 'Compare each term with perfect squares (1, 4, 9, 16, 25...).',
      hint2: offset == 0
          ? 'These are consecutive square numbers.'
          : 'Each term is a square number plus $offset.',
      explanation: offset == 0
          ? 'Consecutive squares starting at $startN²: $nextN² = $answer.'
          : 'Consecutive squares plus $offset: $nextN² + $offset = ${nextN * nextN} + $offset = $answer.',
      template: 'e_squares',
      seed: seed,
    );
  }

  static Question? _easyIncreasingDiff(Random rng, String id, int seed) {
    final start = 1 + rng.nextInt(8);
    final mult = 1 + rng.nextInt(3);
    final terms = <int>[start];
    for (var i = 1; i < 5; i++) {
      terms.add(terms.last + i * mult);
    }
    final answer = terms.last + 5 * mult;
    return _buildSequence(
      id: id,
      difficulty: DifficultyStage.easy,
      terms: terms,
      answer: answer,
      hint1: 'Write down the difference between each pair of adjacent terms.',
      hint2: 'The differences grow by $mult each time (+$mult, +${2 * mult}, +${3 * mult}, ...).',
      explanation:
          'The gaps increase by $mult at each step (+${1 * mult}, +${2 * mult}, +${3 * mult}, +${4 * mult}, +${5 * mult}). Thus ${terms.last} + ${5 * mult} = $answer.',
      template: 'e_inc_diff',
      seed: seed,
    );
  }

  static Question? _easyAlternatingAddSub(Random rng, String id, int seed) {
    final start = 10 + rng.nextInt(15);
    final add = 5 + rng.nextInt(7);
    final sub = 2 + rng.nextInt(add - 2);
    // 6 visible terms: +add, -sub, +add, -sub, +add -> next is -sub
    final terms = <int>[start];
    for (var i = 0; i < 5; i++) {
      terms.add(i.isEven ? terms.last + add : terms.last - sub);
    }
    final answer = terms.last - sub;
    return _buildSequence(
      id: id,
      difficulty: DifficultyStage.easy,
      terms: terms,
      answer: answer,
      hint1: 'The sequence goes up and down in an alternating rhythm.',
      hint2: 'It alternates between +$add and −$sub.',
      explanation:
          'Alternating rule (+$add, −$sub): after adding $add to reach ${terms.last}, subtract $sub to get $answer.',
      template: 'e_alt_add_sub',
      seed: seed,
    );
  }

  // ---------------- MEDIUM ----------------

  static Question? _mediumFibonacci(Random rng, String id, int seed) {
    final a = 1 + rng.nextInt(5);
    final b = a + 1 + rng.nextInt(5);
    final terms = <int>[a, b];
    for (var i = 2; i < 6; i++) {
      terms.add(terms[i - 1] + terms[i - 2]);
    }
    final answer = terms[4] + terms[5];
    return _buildSequence(
      id: id,
      difficulty: DifficultyStage.medium,
      terms: terms,
      answer: answer,
      hint1: 'Instead of looking at constant steps, add two earlier terms together.',
      hint2: 'Each number equals the sum of the two numbers right before it.',
      explanation:
          'Fibonacci-style rule: each term is the sum of the previous two (${terms[4]} + ${terms[5]} = $answer).',
      template: 'm_fibonacci',
      seed: seed,
    );
  }

  static Question? _mediumPronic(Random rng, String id, int seed) {
    final startN = 1 + rng.nextInt(3);
    final offset = rng.nextInt(3);
    final terms = List.generate(5, (i) {
      final n = startN + i;
      return n * (n + 1) + offset;
    });
    final nextN = startN + 5;
    final answer = nextN * (nextN + 1) + offset;
    return _buildSequence(
      id: id,
      difficulty: DifficultyStage.medium,
      terms: terms,
      answer: answer,
      hint1: 'Look at the differences between consecutive terms — they increase by 2 each time.',
      hint2: offset == 0
          ? 'Each term is a product of two consecutive integers: n × (n + 1).'
          : 'Each term is n × (n + 1) + $offset.',
      explanation: offset == 0
          ? 'Pronic numbers n(n + 1): $nextN × ${nextN + 1} = $answer.'
          : 'Pattern n(n + 1) + $offset: $nextN × ${nextN + 1} + $offset = $answer.',
      template: 'm_pronic',
      seed: seed,
    );
  }

  static Question? _mediumMultiplyAdd(Random rng, String id, int seed) {
    final mult = 2 + rng.nextInt(2); // 2 or 3
    final add = rng.nextBool() ? (1 + rng.nextInt(3)) : -(1 + rng.nextInt(2));
    final start = 2 + rng.nextInt(4);
    final terms = <int>[start];
    for (var i = 1; i < 5; i++) {
      terms.add(terms.last * mult + add);
    }
    final answer = terms.last * mult + add;
    final sign = add >= 0 ? '+ $add' : '− ${add.abs()}';
    return _buildSequence(
      id: id,
      difficulty: DifficultyStage.medium,
      terms: terms,
      answer: answer,
      hint1: 'Each term is close to $mult times the previous term.',
      hint2: 'Multiply each term by $mult, then adjust by a fixed constant.',
      explanation:
          'Rule: next = (previous × $mult) $sign. So (${terms.last} × $mult) $sign = $answer.',
      template: 'm_mul_add',
      seed: seed,
    );
  }

  // ---------------- HARD ----------------

  static Question? _hardPrimes(Random rng, String id, int seed) {
    final startIndex = rng.nextInt(7); // start from prime 2..17
    final shift = rng.nextInt(3); // 0, +1, or +2? Wait: keep 0 or *2? No, pure primes or prime+shift? Pure consecutive primes!
    // Wait: using consecutive primes directly from startIndex (0..6) with 6 terms is unmistakable.
    final _ = shift;
    final terms = _primes.sublist(startIndex, startIndex + 6);
    final answer = _primes[startIndex + 6];
    return _buildSequence(
      id: id,
      difficulty: DifficultyStage.hard,
      terms: terms,
      answer: answer,
      hint1: 'Check what kind of numbers these are — differences alone do not form a simple arithmetic pattern.',
      hint2: 'Every number in the list has exactly two positive divisors: 1 and itself.',
      explanation:
          'Consecutive prime numbers: the next prime after ${terms.last} is $answer.',
      template: 'h_primes',
      seed: seed,
    );
  }

  static Question? _hardInterleaved(Random rng, String id, int seed) {
    final a0 = 3 + rng.nextInt(8);
    final da = 3 + rng.nextInt(6);
    final b0 = 20 + rng.nextInt(15);
    final db = -(2 + rng.nextInt(4));
    // 6 terms: [a0, b0, a0+da, b0+db, a0+2da, b0+2db], next is a0+3da
    final terms = [
      a0,
      b0,
      a0 + da,
      b0 + db,
      a0 + 2 * da,
      b0 + 2 * db,
    ];
    final answer = a0 + 3 * da;
    return _buildSequence(
      id: id,
      difficulty: DifficultyStage.hard,
      terms: terms,
      answer: answer,
      hint1: 'Try separating the odd-positioned terms from the even-positioned terms.',
      hint2: 'Two independent progressions are interleaved: 1st, 3rd, 5th terms add $da.',
      explanation:
          'Interleaved sequences: positions 1, 3, 5, 7 increase by +$da ($a0, ${a0 + da}, ${a0 + 2 * da}, $answer), while positions 2, 4, 6 change by $db.',
      template: 'h_interleaved',
      seed: seed,
    );
  }

  static Question? _hardSecondOrder(Random rng, String id, int seed) {
    // a_0 = start, first diff d0, second diff d2
    final start = 2 + rng.nextInt(6);
    final d0 = 2 + rng.nextInt(4);
    final d2 = 2 + rng.nextInt(3);
    final terms = <int>[start];
    var diff = d0;
    for (var i = 1; i < 6; i++) {
      terms.add(terms.last + diff);
      diff += d2;
    }
    final answer = terms.last + diff;
    return _buildSequence(
      id: id,
      difficulty: DifficultyStage.hard,
      terms: terms,
      answer: answer,
      hint1: 'Compute the first differences, then compute the differences of those differences.',
      hint2: 'Each step’s jump grows by +$d2 over the previous jump.',
      explanation:
          'Second-order difference is constant (+$d2). The previous jump was ${diff - d2}, so the next jump is $diff: ${terms.last} + $diff = $answer.',
      template: 'h_second_order',
      seed: seed,
    );
  }

  // ---------------- EXPERT ----------------

  static Question? _expertTribonacci(Random rng, String id, int seed) {
    final a = 1 + rng.nextInt(3);
    final b = 1 + rng.nextInt(4);
    final c = 2 + rng.nextInt(4);
    final terms = <int>[a, b, c];
    for (var i = 3; i < 6; i++) {
      terms.add(terms[i - 1] + terms[i - 2] + terms[i - 3]);
    }
    final answer = terms[3] + terms[4] + terms[5];
    return _buildSequence(
      id: id,
      difficulty: DifficultyStage.expert,
      terms: terms,
      answer: answer,
      hint1: 'Adding two preceding terms is not quite enough.',
      hint2: 'Sum the THREE immediately preceding numbers.',
      explanation:
          'Tribonacci-style rule: each term equals the sum of the previous three (${terms[3]} + ${terms[4]} + ${terms[5]} = $answer).',
      template: 'x_tribonacci',
      seed: seed,
    );
  }

  static Question? _expertMultiplicativeSteps(Random rng, String id, int seed) {
    final start = 1 + rng.nextInt(3);
    final offset = rng.nextInt(2); // 0 or 1 -> *2, *3, *4, *5, *6
    final terms = <int>[start];
    for (var i = 0; i < 4; i++) {
      terms.add(terms.last * (i + 1 + offset));
    }
    final nextMult = 5 + offset;
    final answer = terms.last * nextMult;
    return _buildSequence(
      id: id,
      difficulty: DifficultyStage.expert,
      terms: terms,
      answer: answer,
      hint1: 'Divide each term by the term before it.',
      hint2: 'The multiplier increases by 1 at every step.',
      explanation:
          'Factorial-step multiplication: the multipliers are ${1 + offset}, ${2 + offset}, ${3 + offset}, ${4 + offset}, and next ×$nextMult: ${terms.last} × $nextMult = $answer.',
      template: 'x_mult_steps',
      seed: seed,
    );
  }

  static Question? _expertAlternatingMulAdd(Random rng, String id, int seed) {
    final start = 2 + rng.nextInt(4);
    final mult = 2 + rng.nextInt(2); // 2 or 3
    final add = 3 + rng.nextInt(6);
    // 6 terms: *mult, +add, *mult, +add, *mult -> next is +add
    final terms = <int>[start];
    for (var i = 0; i < 5; i++) {
      terms.add(i.isEven ? terms.last * mult : terms.last + add);
    }
    final answer = terms.last + add;
    return _buildSequence(
      id: id,
      difficulty: DifficultyStage.expert,
      terms: terms,
      answer: answer,
      hint1: 'Look at pairs of operations rather than a single rule.',
      hint2: 'The sequence alternates between ×$mult and +$add.',
      explanation:
          'Alternating operations (×$mult, +$add): the last step multiplied by $mult to reach ${terms.last}, so next add $add to get $answer.',
      template: 'x_alt_mul_add',
      seed: seed,
    );
  }

  // ---------------- MASTER ----------------

  static Question? _masterCubeOffset(Random rng, String id, int seed) {
    final startN = 1 + rng.nextInt(3);
    final mode = rng.nextInt(2); // 0: n^3 - n, 1: n^3 + k
    final k = 1 + rng.nextInt(4);

    int evalTerm(int n) => mode == 0 ? (n * n * n - n) : (n * n * n + k);
    final terms = List.generate(5, (i) => evalTerm(startN + i));
    final nextN = startN + 5;
    final answer = evalTerm(nextN);

    return _buildSequence(
      id: id,
      difficulty: DifficultyStage.master,
      terms: terms,
      answer: answer,
      hint1: 'Compare the numbers against perfect cubes (1, 8, 27, 64, 125, 216...).',
      hint2: mode == 0
          ? 'Subtract n from n³ for each consecutive integer n.'
          : 'Add a small constant ($k) to consecutive cubes.',
      explanation: mode == 0
          ? 'Rule n³ − n starting at n = $startN: $nextN³ − $nextN = ${nextN * nextN * nextN} − $nextN = $answer.'
          : 'Rule n³ + $k starting at n = $startN: $nextN³ + $k = ${nextN * nextN * nextN} + $k = $answer.',
      template: 'z_cube_offset_$mode',
      seed: seed,
    );
  }

  static Question? _masterPellRecurrence(Random rng, String id, int seed) {
    final a = 1 + rng.nextInt(3);
    final b = 2 + rng.nextInt(4);
    final terms = <int>[a, b];
    for (var i = 2; i < 6; i++) {
      terms.add(2 * terms[i - 1] + terms[i - 2]);
    }
    final answer = 2 * terms[5] + terms[4];
    return _buildSequence(
      id: id,
      difficulty: DifficultyStage.master,
      terms: terms,
      answer: answer,
      hint1: 'Each term is a little more than double the previous term.',
      hint2: 'Try doubling the previous term and adding the term before that.',
      explanation:
          'Recurrence aₙ = 2·aₙ₋₁ + aₙ₋₂: 2(${terms[5]}) + ${terms[4]} = ${2 * terms[5]} + ${terms[4]} = $answer.',
      template: 'z_pell',
      seed: seed,
    );
  }

  static Question? _masterSquareDifferences(Random rng, String id, int seed) {
    final start = 2 + rng.nextInt(7);
    final terms = <int>[start];
    for (var i = 1; i <= 5; i++) {
      terms.add(terms.last + i * i);
    }
    final answer = terms.last + 36;
    return _buildSequence(
      id: id,
      difficulty: DifficultyStage.master,
      terms: terms,
      answer: answer,
      hint1: 'Look closely at the differences between adjacent terms.',
      hint2: 'The gaps are 1, 4, 9, 16, 25 — consecutive square numbers.',
      explanation:
          'Differences are consecutive squares (+1², +2², +3², +4², +5², +6²). Adding 6² = 36 to ${terms.last} gives $answer.',
      template: 'z_sq_diffs',
      seed: seed,
    );
  }
}
