/// نموذج بيانات قرار التحقيق
/// Investigation Decision Model
class DecisionModel {
  final int? id;
  final int userId;
  final int caseId;
  final int questionId;
  final String userAnswer;
  final bool isCorrect;
  final DateTime answeredAt;

  DecisionModel({
    this.id,
    required this.userId,
    required this.caseId,
    required this.questionId,
    required this.userAnswer,
    required this.isCorrect,
    required this.answeredAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'case_id': caseId,
      'question_id': questionId,
      'user_answer': userAnswer,
      'is_correct': isCorrect ? 1 : 0,
      'answered_at': answeredAt.toIso8601String(),
    };
  }

  factory DecisionModel.fromMap(Map<String, dynamic> map) {
    return DecisionModel(
      id: map['id'] as int?,
      userId: map['user_id'] as int,
      caseId: map['case_id'] as int,
      questionId: map['question_id'] as int,
      userAnswer: map['user_answer'] as String,
      isCorrect: (map['is_correct'] as int) == 1,
      answeredAt: DateTime.parse(map['answered_at'] as String),
    );
  }

  DecisionModel copyWith({
    int? id,
    int? userId,
    int? caseId,
    int? questionId,
    String? userAnswer,
    bool? isCorrect,
    DateTime? answeredAt,
  }) {
    return DecisionModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      caseId: caseId ?? this.caseId,
      questionId: questionId ?? this.questionId,
      userAnswer: userAnswer ?? this.userAnswer,
      isCorrect: isCorrect ?? this.isCorrect,
      answeredAt: answeredAt ?? this.answeredAt,
    );
  }
}
