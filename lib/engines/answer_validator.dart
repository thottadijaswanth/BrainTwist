import '../models/question.dart';

class AnswerValidationResult {
  const AnswerValidationResult({
    required this.isCorrect,
    required this.isEmpty,
    required this.normalizedInput,
    this.feedbackMessage,
  });

  final bool isCorrect;
  final bool isEmpty;
  final String normalizedInput;
  final String? feedbackMessage;
}

class AnswerValidator {
  AnswerValidator._();

  static const Map<String, num> _numberWords = {
    'zero': 0,
    'one': 1,
    'two': 2,
    'three': 3,
    'four': 4,
    'five': 5,
    'six': 6,
    'seven': 7,
    'eight': 8,
    'nine': 9,
    'ten': 10,
    'eleven': 11,
    'twelve': 12,
    'thirteen': 13,
    'fourteen': 14,
    'fifteen': 15,
    'sixteen': 16,
    'seventeen': 17,
    'eighteen': 18,
    'nineteen': 19,
    'twenty': 20,
    'thirty': 30,
    'forty': 40,
    'fifty': 50,
    'sixty': 60,
    'seventy': 70,
    'eighty': 80,
    'ninety': 90,
    'hundred': 100,
  };

  static AnswerValidationResult validate(Question question, String rawInput) {
    final trimmed = rawInput.trim();
    if (trimmed.isEmpty) {
      return const AnswerValidationResult(
        isCorrect: false,
        isEmpty: true,
        normalizedInput: '',
        feedbackMessage: 'Please enter an answer before submitting.',
      );
    }

    final normalizedInput = normalizeText(trimmed);
    final strippedInput = stripLeadingArticles(normalizedInput);

    final candidates = <String>{
      question.correctAnswer,
      ...question.acceptedAnswers,
    };

    // 1. Numeric equivalence check first when input parses as a number.
    // This prevents "-42" from matching "42" after punctuation stripping.
    final inputNum = tryParseNumber(trimmed);
    if (inputNum != null) {
      for (final candidate in candidates) {
        final candNum = tryParseNumber(candidate);
        if (candNum != null && (inputNum - candNum).abs() < 1e-9) {
          return AnswerValidationResult(
            isCorrect: true,
            isEmpty: false,
            normalizedInput: normalizedInput,
          );
        }
      }
      if (question.inputType == AnswerInputType.numeric) {
        return AnswerValidationResult(
          isCorrect: false,
          isEmpty: false,
          normalizedInput: normalizedInput,
          feedbackMessage: 'Not quite — take another look or use a hint.',
        );
      }
    }

    // 2. Direct normalized text match against canonical + accepted variations.
    for (final candidate in candidates) {
      final normCandidate = normalizeText(candidate);
      final strippedCandidate = stripLeadingArticles(normCandidate);
      if (normalizedInput == normCandidate ||
          strippedInput == strippedCandidate ||
          normalizedInput == strippedCandidate ||
          strippedInput == normCandidate) {
        return AnswerValidationResult(
          isCorrect: true,
          isEmpty: false,
          normalizedInput: normalizedInput,
        );
      }
    }

    return AnswerValidationResult(
      isCorrect: false,
      isEmpty: false,
      normalizedInput: normalizedInput,
      feedbackMessage: 'Not quite — take another look or use a hint.',
    );
  }

  static String normalizeText(String raw) {
    var s = raw.toLowerCase().trim();
    // Remove apostrophes/curly quotes so "don't" matches "dont"
    s = s.replaceAll(RegExp(r"['’`]"), '');
    // Preserve leading minus before digits (e.g. "-42"), strip other punctuation
    s = s.replaceAll(RegExp(r'(?<!^)-(?!\d)|[,\.\!?;:\(\)\[\]\{\}"“”—–_/\\]+'), ' ');
    s = s.replaceAll(RegExp(r'(?<=[a-z])-'), ' ');
    // Collapse whitespace
    s = s.replaceAll(RegExp(r'\s+'), ' ').trim();
    return s;
  }

  static String stripLeadingArticles(String normalized) {
    var s = normalized;
    const prefixes = ['a ', 'an ', 'the '];
    for (final p in prefixes) {
      if (s.startsWith(p) && s.length > p.length) {
        s = s.substring(p.length).trim();
        break;
      }
    }
    return s;
  }

  static double? tryParseNumber(String raw) {
    var s = raw.trim().toLowerCase();
    if (s.isEmpty) return null;

    // Strip common currency/percent symbols and thousands commas
    s = s.replaceAll(',', '');
    if (s.startsWith('\$')) s = s.substring(1).trim();
    if (s.endsWith('%')) s = s.substring(0, s.length - 1).trim();

    final direct = double.tryParse(s);
    if (direct != null && direct.isFinite) return direct;

    // Mixed fraction e.g. "7 1/2" or simple fraction "1/2"
    final mixedMatch =
        RegExp(r'^(-?\d+)\s+(\d+)\s*/\s*(\d+)$').firstMatch(s);
    if (mixedMatch != null) {
      final whole = double.parse(mixedMatch.group(1)!);
      final numPart = double.parse(mixedMatch.group(2)!);
      final denPart = double.parse(mixedMatch.group(3)!);
      if (denPart != 0) {
        return whole >= 0 ? whole + numPart / denPart : whole - numPart / denPart;
      }
    }
    final fracMatch = RegExp(r'^(-?\d+)\s*/\s*(\d+)$').firstMatch(s);
    if (fracMatch != null) {
      final numPart = double.parse(fracMatch.group(1)!);
      final denPart = double.parse(fracMatch.group(2)!);
      if (denPart != 0) return numPart / denPart;
    }

    // Simple English number words (0..99)
    final wordTokens = normalizeText(s).split(' ');
    if (wordTokens.length == 1 && _numberWords.containsKey(wordTokens[0])) {
      return _numberWords[wordTokens[0]]!.toDouble();
    }
    if (wordTokens.length == 2 &&
        _numberWords.containsKey(wordTokens[0]) &&
        _numberWords.containsKey(wordTokens[1])) {
      final tens = _numberWords[wordTokens[0]]!;
      final ones = _numberWords[wordTokens[1]]!;
      if (tens >= 20 && tens <= 90 && ones >= 1 && ones <= 9) {
        return (tens + ones).toDouble();
      }
    }

    return null;
  }
}
