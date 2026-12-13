import 'dart:math';

import '../core/constants/app_constants.dart';
import '../models/question.dart';
import '../models/visual_element.dart';
import '../models/visual_spec.dart';
import 'visual_puzzle_engine.dart';

class MathPuzzleEngine {
  MathPuzzleEngine._();

  static Question generate({
    required DifficultyStage difficulty,
    required int seed,
    String? customId,
  }) {
    final rng = Random(seed);
    final id = customId ??
        'math_v${AppConstants.questionBankVersion}_${difficulty.name}_$seed';

    for (var attempt = 0; attempt < 5; attempt++) {
      final candidate = _generateByDifficulty(
        difficulty: difficulty,
        rng: rng,
        id: id,
        seed: seed,
      );
      if (isValidMathQuestion(candidate)) {
        return VisualPuzzleEngine.sanitize(candidate);
      }
    }

    // Deterministic guaranteed fallback if all attempts somehow rejected.
    return _fallbackQuestion(difficulty: difficulty, id: id, seed: seed);
  }

  static bool isValidMathQuestion(Question q) {
    if (q.prompt.trim().isEmpty ||
        q.correctAnswer.trim().isEmpty ||
        q.explanation.trim().isEmpty) {
      return false;
    }
    final parsed = int.tryParse(q.correctAnswer.trim());
    if (parsed == null) return false;
    if (parsed.abs() > 1000000) return false;
    return true;
  }

  static Question _generateByDifficulty({
    required DifficultyStage difficulty,
    required Random rng,
    required String id,
    required int seed,
  }) {
    switch (difficulty) {
      case DifficultyStage.beginner:
        final variant = rng.nextInt(3);
        if (variant == 0) return _beginnerMissingEquation(rng, id, seed);
        if (variant == 1) return _beginnerBasketWord(rng, id, seed);
        return _beginnerNumberMachine(rng, id, seed);

      case DifficultyStage.easy:
        final variant = rng.nextInt(4);
        if (variant == 0) return _easyCustomPlusOperator(rng, id, seed);
        if (variant == 1) return _easySumDifference(rng, id, seed);
        if (variant == 2) return _easyNumberGrid3x3(rng, id, seed);
        return _easyAgeRatio(rng, id, seed);

      case DifficultyStage.medium:
        final variant = rng.nextInt(4);
        if (variant == 0) return _mediumSymbolWeights(rng, id, seed);
        if (variant == 1) return _mediumReverseOperations(rng, id, seed);
        if (variant == 2) return _mediumGeometricArea(rng, id, seed);
        return _mediumTwoDigitFunction(rng, id, seed);

      case DifficultyStage.hard:
        final variant = rng.nextInt(4);
        if (variant == 0) return _hardThreeEquationSum(rng, id, seed);
        if (variant == 1) return _hardSquareOperator(rng, id, seed);
        if (variant == 2) return _hardBalanceEquation(rng, id, seed);
        return _hardRemainderRiddle(rng, id, seed);

      case DifficultyStage.expert:
        final variant = rng.nextInt(4);
        if (variant == 0) return _expertSumProductSquares(rng, id, seed);
        if (variant == 1) return _expertNestedOperator(rng, id, seed);
        if (variant == 2) return _expertMatrixPattern(rng, id, seed);
        return _expertConsecutiveProduct(rng, id, seed);

      case DifficultyStage.master:
        final variant = rng.nextInt(3);
        if (variant == 0) return _masterDifferenceOfSquares(rng, id, seed);
        if (variant == 1) return _masterPercentageChain(rng, id, seed);
        return _masterTicketSystem(rng, id, seed);
    }
  }

  static Question _build({
    required String id,
    required DifficultyStage difficulty,
    required String prompt,
    required int answer,
    required String hint1,
    required String hint2,
    required String explanation,
    required String template,
    required int seed,
    VisualSpec? visual,
  }) {
    final ansStr = answer.toString();
    return Question(
      id: id,
      category: PuzzleCategory.mathematicalPuzzles,
      prompt: prompt,
      difficulty: difficulty,
      correctAnswer: ansStr,
      acceptedAnswers: [ansStr],
      inputType: AnswerInputType.numeric,
      hint1: hint1,
      hint2: hint2,
      explanation: explanation,
      source: QuestionSource.generated,
      visual: visual,
      generationMetadata: {
        'seed': seed,
        'template': template,
        'version': AppConstants.questionBankVersion,
      },
    );
  }

  // ---------------- BEGINNER ----------------

  static VisualEquationRow _eqRow(List<String> tokens) {
    return VisualEquationRow(
      terms: [for (final t in tokens) VisualEquationTerm(text: t)],
    );
  }

  static Question _beginnerMissingEquation(Random rng, String id, int seed) {
    final kind = rng.nextInt(3);
    if (kind == 0) {
      final a = 8 + rng.nextInt(25);
      final missing = 5 + rng.nextInt(25);
      final total = a + missing;
      return _build(
        id: id,
        difficulty: DifficultyStage.beginner,
        prompt: 'Find the missing number:\n$a + ? = $total',
        answer: missing,
        hint1: 'What number added to $a gives $total?',
        hint2: 'Subtract $a from $total.',
        explanation: '$total - $a = $missing, so $a + $missing = $total.',
        template: 'b_missing_add',
        seed: seed,
        visual: VisualSpec(
          type: VisualType.mathDiagram,
          diagramStyle: MathDiagramStyle.equations,
          aspectRatio: 2.7,
          equations: [_eqRow(['$a', '+', '?', '=', '$total'])],
        ),
      );
    } else if (kind == 1) {
      final factor = 3 + rng.nextInt(7);
      final missing = 4 + rng.nextInt(9);
      final product = factor * missing;
      return _build(
        id: id,
        difficulty: DifficultyStage.beginner,
        prompt: 'Find the missing number:\n? × $factor = $product',
        answer: missing,
        hint1: 'Use the inverse operation of multiplication.',
        hint2: 'Divide $product by $factor.',
        explanation: '$product ÷ $factor = $missing, so $missing × $factor = $product.',
        template: 'b_missing_mul',
        seed: seed,
        visual: VisualSpec(
          type: VisualType.mathDiagram,
          diagramStyle: MathDiagramStyle.equations,
          aspectRatio: 2.7,
          equations: [_eqRow(['?', '×', '$factor', '=', '$product'])],
        ),
      );
    } else {
      final missing = 12 + rng.nextInt(30);
      final sub = 6 + rng.nextInt(15);
      final rem = missing - sub;
      return _build(
        id: id,
        difficulty: DifficultyStage.beginner,
        prompt: 'Find the missing number:\n? − $sub = $rem',
        answer: missing,
        hint1: 'The starting value must be larger than $rem.',
        hint2: 'Add $sub back to $rem.',
        explanation: '$rem + $sub = $missing, so $missing − $sub = $rem.',
        template: 'b_missing_sub',
        seed: seed,
        visual: VisualSpec(
          type: VisualType.mathDiagram,
          diagramStyle: MathDiagramStyle.equations,
          aspectRatio: 2.7,
          equations: [_eqRow(['?', '−', '$sub', '=', '$rem'])],
        ),
      );
    }
  }

  static Question _beginnerBasketWord(Random rng, String id, int seed) {
    final boxes = 3 + rng.nextInt(5);
    final perBox = 4 + rng.nextInt(8);
    final removed = 2 + rng.nextInt(perBox);
    final answer = boxes * perBox - removed;
    return _build(
      id: id,
      difficulty: DifficultyStage.beginner,
      prompt:
          'You have $boxes boxes with $perBox marbles in each box. If you remove $removed marbles in total, how many marbles remain?',
      answer: answer,
      hint1: 'First find the total number of marbles before removing any.',
      hint2: 'Multiply $boxes × $perBox, then subtract $removed.',
      explanation:
          '$boxes × $perBox = ${boxes * perBox} marbles initially. Removing $removed leaves ${boxes * perBox} − $removed = $answer.',
      template: 'b_basket_word',
      seed: seed,
      visual: VisualSpec(
        type: VisualType.objectArrangement,
        aspectRatio: 2.4,
        expectedCount: boxes,
        caption: '$boxes boxes ($perBox each), then −$removed marbles',
        elements: [
          for (var i = 0; i < boxes; i++)
            VisualElement(
              id: 'b_box_$i',
              kind: VisualElementKind.box,
              label: '$perBox',
            ),
        ],
      ),
    );
  }

  static Question _beginnerNumberMachine(Random rng, String id, int seed) {
    final mult = 2 + rng.nextInt(4);
    final add = 3 + rng.nextInt(9);
    final x = 4 + rng.nextInt(10);
    final out = x * mult + add;
    return _build(
      id: id,
      difficulty: DifficultyStage.beginner,
      prompt:
          'A number machine takes an input, multiplies it by $mult, and then adds $add. If the output is $out, what was the input?',
      answer: x,
      hint1: 'Work backward from $out by undoing the last step first.',
      hint2: 'Subtract $add from $out, then divide by $mult.',
      explanation:
          'Reversing the steps: ($out − $add) ÷ $mult = ${out - add} ÷ $mult = $x.',
      template: 'b_machine',
      seed: seed,
      visual: VisualSpec(
        type: VisualType.mathDiagram,
        diagramStyle: MathDiagramStyle.numberMachine,
        aspectRatio: 2.9,
        caption: 'Input → Operations → Output',
        metadata: {
          'steps': ['?', '×$mult', '+$add', '$out'],
        },
      ),
    );
  }

  // ---------------- EASY ----------------

  static Question _easyCustomPlusOperator(Random rng, String id, int seed) {
    final rule = rng.nextInt(3);
    // Use fixed-distinct pairs so examples never collide
    final pairs = [
      [2 + rng.nextInt(3), 2 + rng.nextInt(3)],
      [5 + rng.nextInt(3), 2 + rng.nextInt(4)],
      [4 + rng.nextInt(4), 5 + rng.nextInt(4)],
      [6 + rng.nextInt(4), 3 + rng.nextInt(5)],
    ];
    // Ensure distinct pairs
    if (pairs[0][0] == pairs[1][0] && pairs[0][1] == pairs[1][1]) {
      pairs[1][0] += 2;
    }

    int evalPair(int a, int b) {
      if (rule == 0) return a * (a + b); // e.g., 2+3=10, 7+2=63, 6+5=66, 8+4=96
      if (rule == 1) return a * b + a;
      return (a + b) * 2 + a;
    }

    String explainPair(int a, int b) {
      if (rule == 0) return '$a × ($a + $b) = ${evalPair(a, b)}';
      if (rule == 1) return '($a × $b) + $a = ${evalPair(a, b)}';
      return '2 × ($a + $b) + $a = ${evalPair(a, b)}';
    }

    final e1 = '${pairs[0][0]} + ${pairs[0][1]} = ${evalPair(pairs[0][0], pairs[0][1])}';
    final e2 = '${pairs[1][0]} + ${pairs[1][1]} = ${evalPair(pairs[1][0], pairs[1][1])}';
    final e3 = '${pairs[2][0]} + ${pairs[2][1]} = ${evalPair(pairs[2][0], pairs[2][1])}';
    final qa = pairs[3][0];
    final qb = pairs[3][1];
    final answer = evalPair(qa, qb);

    final hint2Text = rule == 0
        ? 'Multiply the first number by the sum of both numbers.'
        : (rule == 1
            ? 'Multiply the two numbers, then add the first number.'
            : 'Double the sum of both numbers, then add the first number.');

    final ruleDesc = rule == 0
        ? 'Each expression A + B evaluates to A × (A + B)'
        : (rule == 1
            ? 'Each expression A + B evaluates to (A × B) + A'
            : 'Each expression A + B evaluates to 2 × (A + B) + A');

    return _build(
      id: id,
      difficulty: DifficultyStage.easy,
      prompt: 'If $e1, $e2, and $e3, then what is $qa + $qb?',
      answer: answer,
      hint1: 'The "+" symbol represents a hidden two-step arithmetic rule using both numbers.',
      hint2: hint2Text,
      explanation: '$ruleDesc: ${explainPair(qa, qb)}.',
      template: 'e_custom_plus_$rule',
      seed: seed,
      visual: VisualSpec(
        type: VisualType.mathDiagram,
        diagramStyle: MathDiagramStyle.equations,
        aspectRatio: 1.7,
        equations: [
          _eqRow(['${pairs[0][0]}', '+', '${pairs[0][1]}', '→', '${evalPair(pairs[0][0], pairs[0][1])}']),
          _eqRow(['${pairs[1][0]}', '+', '${pairs[1][1]}', '→', '${evalPair(pairs[1][0], pairs[1][1])}']),
          _eqRow(['${pairs[2][0]}', '+', '${pairs[2][1]}', '→', '${evalPair(pairs[2][0], pairs[2][1])}']),
          _eqRow(['$qa', '+', '$qb', '→', '?']),
        ],
      ),
    );
  }

  static Question _easySumDifference(Random rng, String id, int seed) {
    final smaller = 6 + rng.nextInt(18);
    final diff = 4 + rng.nextInt(14);
    final larger = smaller + diff;
    final sum = smaller + larger;
    final askLarger = rng.nextBool();
    final answer = askLarger ? larger : smaller;
    final targetWord = askLarger ? 'larger' : 'smaller';

    return _build(
      id: id,
      difficulty: DifficultyStage.easy,
      prompt:
          'Two numbers add up to $sum, and the difference between them is $diff. What is the $targetWord number?',
      answer: answer,
      hint1: 'Write x + y = $sum and x − y = $diff.',
      hint2: askLarger
          ? 'Add the two equations together: 2x = $sum + $diff.'
          : 'Subtract the difference from the sum: 2y = $sum − $diff.',
      explanation: askLarger
          ? '($sum + $diff) ÷ 2 = $larger (and the smaller number is $smaller).'
          : '($sum − $diff) ÷ 2 = $smaller (and the larger number is $larger).',
      template: 'e_sum_diff',
      seed: seed,
      visual: VisualSpec(
        type: VisualType.mathDiagram,
        diagramStyle: MathDiagramStyle.equations,
        aspectRatio: 2.1,
        equations: [
          _eqRow(['x', '+', 'y', '=', '$sum']),
          _eqRow(['x', '−', 'y', '=', '$diff']),
          _eqRow([askLarger ? 'x' : 'y', '=', '?']),
        ],
      ),
    );
  }

  static Question _easyAgeRatio(Random rng, String id, int seed) {
    final leoNow = 4 + rng.nextInt(10);
    final mult = 2 + rng.nextInt(3);
    final years = 3 + rng.nextInt(6);
    final mayaNow = leoNow * mult;
    final futureSum = (leoNow + years) + (mayaNow + years);

    return _build(
      id: id,
      difficulty: DifficultyStage.easy,
      prompt:
          'Maya is $mult times as old as Leo. In $years years, the sum of their ages will be $futureSum. How old is Leo right now?',
      answer: leoNow,
      hint1: 'First subtract the extra years both of them will age in $years years.',
      hint2:
          'Today their ages add to $futureSum − ${2 * years} = ${leoNow + mayaNow}, which equals ${mult + 1} times Leo’s age.',
      explanation:
          'In $years years they gain ${2 * years} years combined, so today their ages sum to ${leoNow + mayaNow}. Dividing by ${mult + 1} gives Leo = $leoNow (and Maya = $mayaNow).',
      template: 'e_age_ratio',
      seed: seed,
      visual: VisualSpec(
        type: VisualType.mathDiagram,
        diagramStyle: MathDiagramStyle.equations,
        aspectRatio: 2.1,
        equations: [
          _eqRow(['Maya', '=', '$mult × Leo']),
          _eqRow(['In $years yrs:', 'Maya + Leo', '=', '$futureSum']),
          _eqRow(['Leo now', '=', '?']),
        ],
      ),
    );
  }

  static Question _easyNumberGrid3x3(Random rng, String id, int seed) {
    final base = 1 + rng.nextInt(6);
    final colStep = 1 + rng.nextInt(4);
    final rowStep = colStep * 3 + rng.nextInt(3);
    final missingRow = 1 + rng.nextInt(2);
    final missingCol = 1 + rng.nextInt(2);

    int cellVal(int r, int c) => base + r * rowStep + c * colStep;
    final answer = cellVal(missingRow, missingCol);

    final cells = List.generate(3, (r) {
      return List<String?>.generate(3, (c) {
        if (r == missingRow && c == missingCol) return null;
        return cellVal(r, c).toString();
      });
    });

    return _build(
      id: id,
      difficulty: DifficultyStage.easy,
      prompt: 'Find the missing number in the 3×3 grid.',
      answer: answer,
      hint1: 'Check how much numbers increase as you move left to right in each row.',
      hint2: 'Every row increases by +$colStep across columns, and every column increases by +$rowStep downward.',
      explanation:
          'Each column adds +$colStep horizontally and each row adds +$rowStep vertically. Using row ${missingRow + 1}: ${cellVal(missingRow, missingCol - 1)} + $colStep = $answer.',
      template: 'e_number_grid_3x3',
      seed: seed,
      visual: VisualSpec(
        type: VisualType.numberGrid,
        rows: 3,
        columns: 3,
        gridCells: cells,
        aspectRatio: 1.45,
      ),
    );
  }

  // ---------------- MEDIUM ----------------

  static Question _mediumSymbolWeights(Random rng, String id, int seed) {
    final triangle = 3 + rng.nextInt(11);
    final circle = 4 + rng.nextInt(13);
    final eq1 = 2 * triangle + circle;
    final eq2 = triangle + 2 * circle;
    final askTriangle = rng.nextBool();
    final answer = askTriangle ? triangle : circle;
    final targetSymbol = askTriangle ? '▲' : '●';

    return _build(
      id: id,
      difficulty: DifficultyStage.medium,
      prompt:
          'Find the value of $targetSymbol:\n▲ + ▲ + ● = $eq1\n▲ + ● + ● = $eq2',
      answer: answer,
      hint1: 'Add both equations together to find ▲ + ● first.',
      hint2: '3 × (▲ + ●) = ${eq1 + eq2}, so ▲ + ● = ${triangle + circle}.',
      explanation:
          'Adding both equations gives 3▲ + 3● = ${eq1 + eq2}, so ▲ + ● = ${triangle + circle}. Comparing with the first equation gives ▲ = $triangle and ● = $circle.',
      template: 'm_symbol_weights',
      seed: seed,
      visual: VisualSpec(
        type: VisualType.mathDiagram,
        diagramStyle: MathDiagramStyle.equations,
        aspectRatio: 2.2,
        equations: [
          VisualEquationRow(terms: [
            const VisualEquationTerm(
              element: VisualElement(
                id: 'r1_t1',
                kind: VisualElementKind.triangle,
                filled: true,
                colorRole: VisualColorRole.accent,
              ),
            ),
            const VisualEquationTerm(text: '+'),
            const VisualEquationTerm(
              element: VisualElement(
                id: 'r1_t2',
                kind: VisualElementKind.triangle,
                filled: true,
                colorRole: VisualColorRole.accent,
              ),
            ),
            const VisualEquationTerm(text: '+'),
            const VisualEquationTerm(
              element: VisualElement(
                id: 'r1_c1',
                kind: VisualElementKind.circle,
                filled: true,
              ),
            ),
            const VisualEquationTerm(text: '='),
            VisualEquationTerm(text: '$eq1'),
          ]),
          VisualEquationRow(terms: [
            const VisualEquationTerm(
              element: VisualElement(
                id: 'r2_t1',
                kind: VisualElementKind.triangle,
                filled: true,
                colorRole: VisualColorRole.accent,
              ),
            ),
            const VisualEquationTerm(text: '+'),
            const VisualEquationTerm(
              element: VisualElement(
                id: 'r2_c1',
                kind: VisualElementKind.circle,
                filled: true,
              ),
            ),
            const VisualEquationTerm(text: '+'),
            const VisualEquationTerm(
              element: VisualElement(
                id: 'r2_c2',
                kind: VisualElementKind.circle,
                filled: true,
              ),
            ),
            const VisualEquationTerm(text: '='),
            VisualEquationTerm(text: '$eq2'),
          ]),
        ],
      ),
    );
  }

  static Question _mediumGeometricArea(Random rng, String id, int seed) {
    final cols = 3 + rng.nextInt(4);
    final rows = 2 + rng.nextInt(3);
    final askPerimeter = rng.nextBool();
    final answer = askPerimeter ? 2 * (cols + rows) : cols * rows;

    return _build(
      id: id,
      difficulty: DifficultyStage.medium,
      prompt: askPerimeter
          ? 'The rectangle below is built from $cols × $rows unit squares (side length 1 each). What is its outer perimeter?'
          : 'A rectangle is $cols units wide and $rows units tall. How many 1×1 unit squares fit inside it?',
      answer: answer,
      hint1: askPerimeter
          ? 'Add all four outer sides of the rectangle.'
          : 'Count the squares in one row, then multiply by the number of rows.',
      hint2: askPerimeter
          ? 'Perimeter = 2 × ($cols + $rows).'
          : 'Area = $cols × $rows.',
      explanation: askPerimeter
          ? 'Outer perimeter = 2 × ($cols + $rows) = $answer units.'
          : 'The grid contains $rows rows of $cols unit squares: $cols × $rows = $answer squares.',
      template: 'm_geom_grid',
      seed: seed,
      visual: VisualSpec(
        type: VisualType.mathDiagram,
        diagramStyle: MathDiagramStyle.geometricArea,
        aspectRatio: 1.8,
        metadata: {
          'cols': cols,
          'rows': rows,
          'widthLabel': '$cols',
          'heightLabel': '$rows',
        },
      ),
    );
  }

  static Question _mediumReverseOperations(Random rng, String id, int seed) {
    final div = 2 + rng.nextInt(4);
    final mult = 2 + rng.nextInt(4);
    // Ensure (div * result - add) is divisible by mult:
    // Choose x first, compute product = x * mult + add divisible by div.
    final x = 4 + rng.nextInt(15);
    final base = x * mult;
    final rem = base % div;
    final add = (div - rem) % div + div * (1 + rng.nextInt(3));
    final finalOut = (base + add) ~/ div;

    return _build(
      id: id,
      difficulty: DifficultyStage.medium,
      prompt:
          'Think of a whole number. Multiply it by $mult, add $add, and then divide by $div to get $finalOut. What number did you start with?',
      answer: x,
      hint1: 'Undo each step in reverse order starting from $finalOut.',
      hint2: 'Multiply $finalOut by $div, subtract $add, then divide by $mult.',
      explanation:
          '($finalOut × $div − $add) ÷ $mult = (${finalOut * div} − $add) ÷ $mult = $base ÷ $mult = $x.',
      template: 'm_reverse_ops',
      seed: seed,
      visual: VisualSpec(
        type: VisualType.mathDiagram,
        diagramStyle: MathDiagramStyle.numberMachine,
        aspectRatio: 3.0,
        metadata: {
          'steps': ['?', '×$mult', '+$add', '÷$div', '$finalOut'],
        },
      ),
    );
  }

  static Question _mediumTwoDigitFunction(Random rng, String id, int seed) {
    final rule = rng.nextInt(2);
    final nums = [
      (2 + rng.nextInt(3)) * 10 + (3 + rng.nextInt(4)),
      (5 + rng.nextInt(3)) * 10 + (2 + rng.nextInt(5)),
      (3 + rng.nextInt(4)) * 10 + (6 + rng.nextInt(3)),
      (6 + rng.nextInt(3)) * 10 + (4 + rng.nextInt(5)),
    ];
    if (nums[0] == nums[1]) nums[1] += 11;
    if (nums[2] == nums[3]) nums[3] += 10;

    int evalNum(int n) {
      final t = n ~/ 10;
      final u = n % 10;
      return rule == 0 ? (t * u) + t + u : (t + u) * t;
    }

    String explainNum(int n) {
      final t = n ~/ 10;
      final u = n % 10;
      return rule == 0
          ? '($t × $u) + $t + $u = ${evalNum(n)}'
          : '($t + $u) × $t = ${evalNum(n)}';
    }

    final answer = evalNum(nums[3]);
    return _build(
      id: id,
      difficulty: DifficultyStage.medium,
      prompt:
          'If f(${nums[0]}) = ${evalNum(nums[0])}, f(${nums[1]}) = ${evalNum(nums[1])}, and f(${nums[2]}) = ${evalNum(nums[2])}, what is f(${nums[3]})?',
      answer: answer,
      hint1: 'Break each two-digit input into its tens digit and units digit.',
      hint2: rule == 0
          ? 'Combine the product of the two digits with their sum.'
          : 'Multiply the sum of the two digits by the first digit.',
      explanation: rule == 0
          ? 'For a two-digit number AB, f(AB) = (A × B) + A + B. Thus ${explainNum(nums[3])}.'
          : 'For a two-digit number AB, f(AB) = (A + B) × A. Thus ${explainNum(nums[3])}.',
      template: 'm_two_digit_fn_$rule',
      seed: seed,
      visual: VisualSpec(
        type: VisualType.mathDiagram,
        diagramStyle: MathDiagramStyle.equations,
        aspectRatio: 1.7,
        equations: [
          _eqRow(['f(${nums[0]})', '→', '${evalNum(nums[0])}']),
          _eqRow(['f(${nums[1]})', '→', '${evalNum(nums[1])}']),
          _eqRow(['f(${nums[2]})', '→', '${evalNum(nums[2])}']),
          _eqRow(['f(${nums[3]})', '→', '?']),
        ],
      ),
    );
  }

  // ---------------- HARD ----------------

  static Question _hardThreeEquationSum(Random rng, String id, int seed) {
    final a = 4 + rng.nextInt(14);
    final b = 5 + rng.nextInt(14);
    final c = 6 + rng.nextInt(14);
    final ab = a + b;
    final bc = b + c;
    final ac = a + c;
    final askProduct = rng.nextBool();
    final answer = askProduct ? (a * b + c) : (a + b + c);
    final targetExpr = askProduct ? '(A × B) + C' : 'A + B + C';

    return _build(
      id: id,
      difficulty: DifficultyStage.hard,
      prompt:
          'If A + B = $ab, B + C = $bc, and A + C = $ac, what is $targetExpr?',
      answer: answer,
      hint1: 'Add all three equations together first.',
      hint2: '2(A + B + C) = ${ab + bc + ac}, so A + B + C = ${a + b + c}.',
      explanation: askProduct
          ? 'Adding all three equations gives A + B + C = ${a + b + c}, yielding A = $a, B = $b, C = $c. Therefore ($a × $b) + $c = $answer.'
          : 'Adding all three equations gives 2(A + B + C) = ${ab + bc + ac}, so A + B + C = $answer.',
      template: 'h_three_eq',
      seed: seed,
      visual: VisualSpec(
        type: VisualType.mathDiagram,
        diagramStyle: MathDiagramStyle.equations,
        aspectRatio: 1.75,
        equations: [
          _eqRow(['A + B', '=', '$ab']),
          _eqRow(['B + C', '=', '$bc']),
          _eqRow(['A + C', '=', '$ac']),
          _eqRow([targetExpr, '=', '?']),
        ],
      ),
    );
  }

  static Question _hardSquareOperator(Random rng, String id, int seed) {
    final k = 1 + rng.nextInt(3);
    final pairs = [
      [3, 2],
      [5, 4],
      [4, 7],
      [6, 5],
    ];
    final mode = rng.nextInt(2); // 0: a^2 + k*b, 1: a^2 - b + k

    int evalOp(int a, int b) =>
        mode == 0 ? (a * a + k * b) : (a * a - b + k);

    final qa = 7 + rng.nextInt(3);
    final qb = 3 + rng.nextInt(5);
    final answer = evalOp(qa, qb);

    return _build(
      id: id,
      difficulty: DifficultyStage.hard,
      prompt:
          'If ${pairs[0][0]} ★ ${pairs[0][1]} = ${evalOp(pairs[0][0], pairs[0][1])}, '
          '${pairs[1][0]} ★ ${pairs[1][1]} = ${evalOp(pairs[1][0], pairs[1][1])}, and '
          '${pairs[2][0]} ★ ${pairs[2][1]} = ${evalOp(pairs[2][0], pairs[2][1])}, '
          'what is $qa ★ $qb?',
      answer: answer,
      hint1: 'Compare the output to the square of the first number.',
      hint2: mode == 0
          ? 'Square the first number, then add a multiple of the second.'
          : 'Square the first number, subtract the second, and check the constant offset.',
      explanation: mode == 0
          ? 'The rule is A ★ B = A² + $k·B. So $qa ★ $qb = ${qa * qa} + ${k * qb} = $answer.'
          : 'The rule is A ★ B = A² − B + $k. So $qa ★ $qb = ${qa * qa} − $qb + $k = $answer.',
      template: 'h_sq_op_$mode',
      seed: seed,
      visual: VisualSpec(
        type: VisualType.mathDiagram,
        diagramStyle: MathDiagramStyle.equations,
        aspectRatio: 1.7,
        equations: [
          _eqRow(['${pairs[0][0]} ★ ${pairs[0][1]}', '=', '${evalOp(pairs[0][0], pairs[0][1])}']),
          _eqRow(['${pairs[1][0]} ★ ${pairs[1][1]}', '=', '${evalOp(pairs[1][0], pairs[1][1])}']),
          _eqRow(['${pairs[2][0]} ★ ${pairs[2][1]}', '=', '${evalOp(pairs[2][0], pairs[2][1])}']),
          _eqRow(['$qa ★ $qb', '=', '?']),
        ],
      ),
    );
  }

  static Question _hardRemainderRiddle(Random rng, String id, int seed) {
    const pairs = [
      [3, 5],
      [4, 5],
      [3, 7],
      [5, 6],
      [4, 7],
    ];
    final pair = pairs[rng.nextInt(pairs.length)];
    final d1 = pair[0];
    final d2 = pair[1];
    final r1 = 1 + rng.nextInt(d1 - 1);
    final r2 = 1 + rng.nextInt(d2 - 1);

    var answer = 1;
    while (answer <= d1 * d2) {
      if (answer % d1 == r1 && answer % d2 == r2) break;
      answer++;
    }

    return _build(
      id: id,
      difficulty: DifficultyStage.hard,
      prompt:
          'What is the smallest positive whole number that leaves a remainder of $r1 when divided by $d1, and a remainder of $r2 when divided by $d2?',
      answer: answer,
      hint1: 'List numbers of the form $d2·k + $r2 and test them modulo $d1.',
      hint2: 'Try values $r2, ${d2 + r2}, ${2 * d2 + r2}, ... until one leaves remainder $r1 when divided by $d1.',
      explanation:
          '$answer ÷ $d1 gives remainder ${answer % d1}, and $answer ÷ $d2 gives remainder ${answer % d2}. No smaller positive integer satisfies both.',
      template: 'h_remainder',
      seed: seed,
      visual: VisualSpec(
        type: VisualType.mathDiagram,
        diagramStyle: MathDiagramStyle.equations,
        aspectRatio: 2.3,
        equations: [
          _eqRow(['?', '÷', '$d1', '→', 'rem $r1']),
          _eqRow(['?', '÷', '$d2', '→', 'rem $r2']),
        ],
      ),
    );
  }

  static Question _hardBalanceEquation(Random rng, String id, int seed) {
    final x = 4 + rng.nextInt(12);
    final mult = 2 + rng.nextInt(4);
    final offset = 3 + rng.nextInt(11);
    final total = mult * x + offset;

    return _build(
      id: id,
      difficulty: DifficultyStage.hard,
      prompt:
          'The balance scale below is perfectly level. What whole number does X represent?',
      answer: x,
      hint1: 'Both pans have equal total value.',
      hint2: 'Subtract $offset from both sides, then divide by $mult.',
      explanation:
          '${mult}X + $offset = $total gives ${mult}X = ${total - offset}, so X = $x.',
      template: 'h_balance_scale',
      seed: seed,
      visual: VisualSpec(
        type: VisualType.mathDiagram,
        diagramStyle: MathDiagramStyle.balanceScale,
        aspectRatio: 2.1,
        metadata: {
          'left': '${mult}X + $offset',
          'right': '$total',
        },
      ),
    );
  }

  static Question _expertMatrixPattern(Random rng, String id, int seed) {
    final r1a = 2 + rng.nextInt(5);
    final r1b = 3 + rng.nextInt(5);
    final r2a = 4 + rng.nextInt(5);
    final r2b = 2 + rng.nextInt(6);
    final r3a = 5 + rng.nextInt(5);
    final r3b = 4 + rng.nextInt(5);
    final c = 1 + rng.nextInt(4);

    int evalRow(int a, int b) => a * b + c;
    final answer = evalRow(r3a, r3b);

    return _build(
      id: id,
      difficulty: DifficultyStage.expert,
      prompt:
          'Each row in the 3×3 grid follows the same arithmetic rule from left to right. Find the missing number.',
      answer: answer,
      hint1: 'Multiply the first two numbers in each row and compare with the third.',
      hint2: 'In each row: (Column 1 × Column 2) + constant = Column 3.',
      explanation:
          'Every row satisfies (Col 1 × Col 2) + $c = Col 3. For row 3: ($r3a × $r3b) + $c = ${r3a * r3b} + $c = $answer.',
      template: 'x_matrix_pattern',
      seed: seed,
      visual: VisualSpec(
        type: VisualType.numberGrid,
        rows: 3,
        columns: 3,
        aspectRatio: 1.45,
        gridCells: [
          ['$r1a', '$r1b', '${evalRow(r1a, r1b)}'],
          ['$r2a', '$r2b', '${evalRow(r2a, r2b)}'],
          ['$r3a', '$r3b', null],
        ],
      ),
    );
  }

  // ---------------- EXPERT ----------------

  static Question _expertSumProductSquares(Random rng, String id, int seed) {
    final x = 3 + rng.nextInt(9);
    final y = 2 + rng.nextInt(9);
    final sum = x + y;
    final prod = x * y;
    final answer = x * x + y * y;

    return _build(
      id: id,
      difficulty: DifficultyStage.expert,
      prompt:
          'If two numbers satisfy x + y = $sum and x × y = $prod, what is x² + y²?',
      answer: answer,
      hint1: 'You do not even have to solve for x and y individually.',
      hint2: 'Expand the algebraic identity (x + y)² = x² + 2xy + y².',
      explanation:
          'x² + y² = (x + y)² − 2xy = $sum² − 2($prod) = ${sum * sum} − ${2 * prod} = $answer.',
      template: 'x_sum_prod_sq',
      seed: seed,
      visual: VisualSpec(
        type: VisualType.mathDiagram,
        diagramStyle: MathDiagramStyle.equations,
        aspectRatio: 1.9,
        equations: [
          _eqRow(['x + y', '=', '$sum']),
          _eqRow(['x × y', '=', '$prod']),
          _eqRow(['x² + y²', '=', '?']),
        ],
      ),
    );
  }

  static Question _expertNestedOperator(Random rng, String id, int seed) {
    final m = 2 + rng.nextInt(2); // 2 or 3
    final n = 1 + rng.nextInt(3);
    final p = 2 + rng.nextInt(5);
    final q = 1 + rng.nextInt(5);
    final r = 2 + rng.nextInt(5);

    int op(int a, int b) => m * a + n * b;
    final inner = op(p, q);
    final answer = op(inner, r);

    return _build(
      id: id,
      difficulty: DifficultyStage.expert,
      prompt:
          'Define the operation a ◇ b = ${m}a + ${n == 1 ? '' : n}b. What is ($p ◇ $q) ◇ $r?',
      answer: answer,
      hint1: 'Evaluate the expression inside the parentheses first.',
      hint2: '$p ◇ $q = $m($p) + $n($q) = $inner.',
      explanation:
          'First, $p ◇ $q = ${m * p} + ${n * q} = $inner. Next, $inner ◇ $r = ${m * inner} + ${n * r} = $answer.',
      template: 'x_nested_op',
      seed: seed,
      visual: VisualSpec(
        type: VisualType.mathDiagram,
        diagramStyle: MathDiagramStyle.equations,
        aspectRatio: 2.3,
        equations: [
          _eqRow(['a ◇ b', '=', '${m}a + ${n == 1 ? '' : n}b']),
          _eqRow(['($p ◇ $q) ◇ $r', '=', '?']),
        ],
      ),
    );
  }

  static Question _expertConsecutiveProduct(Random rng, String id, int seed) {
    final mid = 4 + rng.nextInt(9); // 4..12
    final prod = (mid - 1) * mid * (mid + 1);

    return _build(
      id: id,
      difficulty: DifficultyStage.expert,
      prompt:
          'The product of three consecutive positive whole numbers is $prod. What is the middle number?',
      answer: mid,
      hint1: 'The cube of the middle number is slightly larger than $prod.',
      hint2: 'Find the cube root near $prod: ($mid − 1) × $mid × ($mid + 1) = $mid³ − $mid.',
      explanation:
          '${mid - 1} × $mid × ${mid + 1} = $prod, so the middle number is $mid.',
      template: 'x_consec_prod',
      seed: seed,
      visual: VisualSpec(
        type: VisualType.mathDiagram,
        diagramStyle: MathDiagramStyle.equations,
        aspectRatio: 2.7,
        equations: [
          _eqRow(['(n − 1)', '×', '?', '×', '(n + 1)', '=', '$prod']),
        ],
      ),
    );
  }

  // ---------------- MASTER ----------------

  static Question _masterDifferenceOfSquares(Random rng, String id, int seed) {
    final y = 3 + rng.nextInt(12);
    final diff = 2 + rng.nextInt(8);
    final x = y + diff;
    final k = x * x - y * y;
    final askX = rng.nextBool();
    final answer = askX ? x : y;
    final target = askX ? 'larger number x' : 'smaller number y';

    return _build(
      id: id,
      difficulty: DifficultyStage.master,
      prompt:
          'Two positive numbers x and y satisfy x − y = $diff and x² − y² = $k. What is the $target?',
      answer: answer,
      hint1: 'Factor x² − y² into (x − y)(x + y).',
      hint2: 'Divide $k by $diff to get x + y = ${x + y}.',
      explanation:
          'Since x² − y² = (x − y)(x + y), we get x + y = $k ÷ $diff = ${x + y}. Solving with x − y = $diff gives x = $x and y = $y.',
      template: 'z_diff_sq',
      seed: seed,
      visual: VisualSpec(
        type: VisualType.mathDiagram,
        diagramStyle: MathDiagramStyle.equations,
        aspectRatio: 2.0,
        equations: [
          _eqRow(['x − y', '=', '$diff']),
          _eqRow(['x² − y²', '=', '$k']),
          _eqRow([askX ? 'x' : 'y', '=', '?']),
        ],
      ),
    );
  }

  static Question _masterPercentageChain(Random rng, String id, int seed) {
    const combos = [
      [50, 20, 120],
      [20, 25, 90],
      [60, 25, 120],
      [25, 40, 75],
      [40, 25, 105],
    ];
    final c = combos[rng.nextInt(combos.length)];
    final inc = c[0];
    final dec = c[1];
    final netPct = c[2];
    final base = 2 + rng.nextInt(9);
    final original = base * 100;
    final finalPrice = base * netPct;

    return _build(
      id: id,
      difficulty: DifficultyStage.master,
      prompt:
          'An item’s price is increased by $inc%, and then that new price is decreased by $dec%, leaving a final price of \$$finalPrice. What was the original price in dollars?',
      answer: original,
      hint1: 'Multiply the two percentage multipliers together: ${(100 + inc) / 100} × ${(100 - dec) / 100}.',
      hint2: 'The final price is $netPct% of the original price.',
      explanation:
          'Increasing by $inc% and decreasing by $dec% multiplies the price by ${(100 + inc) / 100} × ${(100 - dec) / 100} = ${netPct / 100}. Thus \$$finalPrice ÷ ${netPct / 100} = \$$original.',
      template: 'z_pct_chain',
      seed: seed,
      visual: VisualSpec(
        type: VisualType.mathDiagram,
        diagramStyle: MathDiagramStyle.numberMachine,
        aspectRatio: 2.9,
        metadata: {
          'steps': ['?', '+$inc%', '−$dec%', '\$$finalPrice'],
        },
      ),
    );
  }

  static Question _masterTicketSystem(Random rng, String id, int seed) {
    final adultPrice = 9 + rng.nextInt(6);
    final studentPrice = 4 + rng.nextInt(4);
    final adults = 6 + rng.nextInt(15);
    final students = 5 + rng.nextInt(15);
    final totalTickets = adults + students;
    final totalRev = adults * adultPrice + students * studentPrice;

    return _build(
      id: id,
      difficulty: DifficultyStage.master,
      prompt:
          'A museum sells adult tickets for \$$adultPrice and student tickets for \$$studentPrice. If $totalTickets tickets were sold for a total of \$$totalRev, how many adult tickets were sold?',
      answer: adults,
      hint1: 'Suppose all $totalTickets tickets had been student tickets — how much revenue would that give?',
      hint2:
          'Each adult ticket adds \$${adultPrice - studentPrice} above a student ticket; divide the difference by ${adultPrice - studentPrice}.',
      explanation:
          'If all $totalTickets were student tickets, revenue would be \$${totalTickets * studentPrice}. The extra \$${totalRev - totalTickets * studentPrice} divided by \$${adultPrice - studentPrice} per adult ticket equals $adults adult tickets.',
      template: 'z_ticket_system',
      seed: seed,
      visual: VisualSpec(
        type: VisualType.mathDiagram,
        diagramStyle: MathDiagramStyle.equations,
        aspectRatio: 2.0,
        equations: [
          _eqRow(['Adults + Students', '=', '$totalTickets']),
          _eqRow(['\$$adultPrice·A + \$$studentPrice·S', '=', '\$$totalRev']),
          _eqRow(['Adults (A)', '=', '?']),
        ],
      ),
    );
  }

  static Question _fallbackQuestion({
    required DifficultyStage difficulty,
    required String id,
    required int seed,
  }) {
    return _build(
      id: id,
      difficulty: difficulty,
      prompt: 'If 2 + 3 = 10, 7 + 2 = 63, and 6 + 5 = 66, then what is 8 + 4?',
      answer: 96,
      hint1: 'Look at the sum of each pair multiplied by one of the terms.',
      hint2: 'Multiply the first number by (first + second).',
      explanation: 'Each expression A + B computes A × (A + B): 8 × (8 + 4) = 96.',
      template: 'fallback',
      seed: seed,
      visual: VisualSpec(
        type: VisualType.mathDiagram,
        diagramStyle: MathDiagramStyle.equations,
        aspectRatio: 1.7,
        equations: [
          _eqRow(['2', '+', '3', '→', '10']),
          _eqRow(['7', '+', '2', '→', '63']),
          _eqRow(['6', '+', '5', '→', '66']),
          _eqRow(['8', '+', '4', '→', '?']),
        ],
      ),
    );
  }
}
