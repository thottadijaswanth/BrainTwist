import 'interaction_spec.dart';
import 'visual_spec.dart';

enum PuzzleCategory {
  trickyQuestions,
  mathematicalPuzzles,
  sequencePuzzles,
  lateralThinking;

  String get displayName {
    switch (this) {
      case PuzzleCategory.trickyQuestions:
        return 'Tricky Questions';
      case PuzzleCategory.mathematicalPuzzles:
        return 'Mathematical Puzzles';
      case PuzzleCategory.sequencePuzzles:
        return 'Sequence Puzzles';
      case PuzzleCategory.lateralThinking:
        return 'Lateral Thinking';
    }
  }

  String get shortDescription {
    switch (this) {
      case PuzzleCategory.trickyQuestions:
        return 'Deceptively simple questions with sharp logical answers.';
      case PuzzleCategory.mathematicalPuzzles:
        return 'Algorithmic arithmetic, operators, and algebraic reasoning.';
      case PuzzleCategory.sequencePuzzles:
        return 'Number progressions, recurrences, and hidden patterns.';
      case PuzzleCategory.lateralThinking:
        return 'Clever riddles and scenarios that reward fresh perspectives.';
    }
  }

  String get badgeLabel {
    switch (this) {
      case PuzzleCategory.trickyQuestions:
        return 'TRICKY';
      case PuzzleCategory.mathematicalPuzzles:
        return 'MATH';
      case PuzzleCategory.sequencePuzzles:
        return 'SEQUENCE';
      case PuzzleCategory.lateralThinking:
        return 'LATERAL';
    }
  }

  bool get isCurated =>
      this == PuzzleCategory.trickyQuestions ||
      this == PuzzleCategory.lateralThinking;

  String get storageKey => name;

  static PuzzleCategory fromKey(String key) {
    return PuzzleCategory.values.firstWhere(
      (c) => c.name == key,
      orElse: () => PuzzleCategory.trickyQuestions,
    );
  }
}

enum DifficultyStage {
  beginner,
  easy,
  medium,
  hard,
  expert,
  master;

  String get displayName {
    switch (this) {
      case DifficultyStage.beginner:
        return 'Beginner';
      case DifficultyStage.easy:
        return 'Easy';
      case DifficultyStage.medium:
        return 'Medium';
      case DifficultyStage.hard:
        return 'Hard';
      case DifficultyStage.expert:
        return 'Expert';
      case DifficultyStage.master:
        return 'Master';
    }
  }

  int get rank => index + 1;

  static DifficultyStage fromKey(String key) {
    return DifficultyStage.values.firstWhere(
      (d) => d.name == key,
      orElse: () => DifficultyStage.beginner,
    );
  }
}

enum QuestionSource { curated, generated }

enum AnswerInputType { numeric, text }

class Question {
  const Question({
    required this.id,
    required this.category,
    required this.prompt,
    required this.difficulty,
    required this.correctAnswer,
    required this.acceptedAnswers,
    required this.inputType,
    required this.hint1,
    required this.hint2,
    required this.explanation,
    required this.source,
    this.generationMetadata,
    this.visual,
    this.interaction,
  });

  final String id;
  final PuzzleCategory category;
  final String prompt;
  final DifficultyStage difficulty;
  final String correctAnswer;
  final List<String> acceptedAnswers;
  final AnswerInputType inputType;
  final String hint1;
  final String hint2;
  final String explanation;
  final QuestionSource source;
  final Map<String, dynamic>? generationMetadata;
  final VisualSpec? visual;
  final InteractionSpec? interaction;

  bool get isInteractive => interaction != null;

  String hintAt(int level) => level <= 1 ? hint1 : hint2;

  Question copyWith({
    VisualSpec? visual,
    bool clearVisual = false,
    InteractionSpec? interaction,
    bool clearInteraction = false,
  }) {
    return Question(
      id: id,
      category: category,
      prompt: prompt,
      difficulty: difficulty,
      correctAnswer: correctAnswer,
      acceptedAnswers: acceptedAnswers,
      inputType: inputType,
      hint1: hint1,
      hint2: hint2,
      explanation: explanation,
      source: source,
      generationMetadata: generationMetadata,
      visual: clearVisual ? null : (visual ?? this.visual),
      interaction: clearInteraction ? null : (interaction ?? this.interaction),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'category': category.name,
        'prompt': prompt,
        'difficulty': difficulty.name,
        'correctAnswer': correctAnswer,
        'acceptedAnswers': acceptedAnswers,
        'inputType': inputType.name,
        'hint1': hint1,
        'hint2': hint2,
        'explanation': explanation,
        'source': source.name,
        if (generationMetadata != null)
          'generationMetadata': generationMetadata,
        if (visual != null) 'visual': visual!.toJson(),
        if (interaction != null) 'interaction': interaction!.toJson(),
      };

  factory Question.fromJson(Map<String, dynamic> json) {
    return Question(
      id: json['id'] as String,
      category: PuzzleCategory.fromKey(json['category'] as String),
      prompt: json['prompt'] as String,
      difficulty: DifficultyStage.fromKey(json['difficulty'] as String),
      correctAnswer: json['correctAnswer'] as String,
      acceptedAnswers: (json['acceptedAnswers'] as List<dynamic>)
          .map((e) => e.toString())
          .toList(),
      inputType: json['inputType'] == 'numeric'
          ? AnswerInputType.numeric
          : AnswerInputType.text,
      hint1: json['hint1'] as String,
      hint2: json['hint2'] as String,
      explanation: json['explanation'] as String,
      source: json['source'] == 'generated'
          ? QuestionSource.generated
          : QuestionSource.curated,
      generationMetadata:
          json['generationMetadata'] as Map<String, dynamic>?,
      visual: json['visual'] is Map<String, dynamic>
          ? VisualSpec.fromJson(json['visual'] as Map<String, dynamic>)
          : null,
      interaction: json['interaction'] is Map<String, dynamic>
          ? InteractionSpec.fromJson(
              json['interaction'] as Map<String, dynamic>)
          : null,
    );
  }
}
