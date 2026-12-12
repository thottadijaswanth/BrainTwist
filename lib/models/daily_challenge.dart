class DailyChallengeState {
  const DailyChallengeState({
    required this.dateKey,
    required this.version,
    required this.questionIds,
    required this.completedIndices,
    required this.firstTryIndices,
    required this.startedAtMillis,
    this.completedAtMillis,
  });

  final String dateKey;
  final int version;
  final List<String> questionIds;
  final List<int> completedIndices;
  final List<int> firstTryIndices;
  final int startedAtMillis;
  final int? completedAtMillis;

  int get totalCount => questionIds.length;
  int get solvedCount => completedIndices.length;
  bool get isCompleted =>
      questionIds.isNotEmpty && completedIndices.length >= questionIds.length;
  int get firstTryCount => firstTryIndices.length;

  int? get nextUnsolvedIndex {
    for (var i = 0; i < questionIds.length; i++) {
      if (!completedIndices.contains(i)) {
        return i;
      }
    }
    return null;
  }

  int get elapsedSeconds {
    final end = completedAtMillis ?? startedAtMillis;
    if (end <= startedAtMillis) return 0;
    return ((end - startedAtMillis) / 1000).round();
  }

  DailyChallengeState copyWith({
    String? dateKey,
    int? version,
    List<String>? questionIds,
    List<int>? completedIndices,
    List<int>? firstTryIndices,
    int? startedAtMillis,
    int? completedAtMillis,
  }) {
    return DailyChallengeState(
      dateKey: dateKey ?? this.dateKey,
      version: version ?? this.version,
      questionIds: questionIds ?? this.questionIds,
      completedIndices: completedIndices ?? this.completedIndices,
      firstTryIndices: firstTryIndices ?? this.firstTryIndices,
      startedAtMillis: startedAtMillis ?? this.startedAtMillis,
      completedAtMillis: completedAtMillis ?? this.completedAtMillis,
    );
  }

  Map<String, dynamic> toJson() => {
        'dateKey': dateKey,
        'version': version,
        'questionIds': questionIds,
        'completedIndices': completedIndices,
        'firstTryIndices': firstTryIndices,
        'startedAtMillis': startedAtMillis,
        if (completedAtMillis != null) 'completedAtMillis': completedAtMillis,
      };

  factory DailyChallengeState.fromJson(Map<String, dynamic> json) {
    return DailyChallengeState(
      dateKey: json['dateKey'] as String,
      version: (json['version'] as num?)?.toInt() ?? 1,
      questionIds: (json['questionIds'] as List<dynamic>)
          .map((e) => e.toString())
          .toList(),
      completedIndices: (json['completedIndices'] as List<dynamic>? ?? [])
          .map((e) => (e as num).toInt())
          .toList(),
      firstTryIndices: (json['firstTryIndices'] as List<dynamic>? ?? [])
          .map((e) => (e as num).toInt())
          .toList(),
      startedAtMillis: (json['startedAtMillis'] as num?)?.toInt() ?? 0,
      completedAtMillis: (json['completedAtMillis'] as num?)?.toInt(),
    );
  }
}
