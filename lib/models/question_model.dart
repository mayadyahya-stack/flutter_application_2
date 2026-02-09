/// نموذج بيانات السؤال التحقيقي
/// Investigation Question Model
class QuestionModel {
  final int? id;
  final int caseId;
  final String question;
  final String correctAnswer;
  final String explanation; // شرح الإجابة الصحيحة
  final List<String> options; // خيارات الإجابة
  final int points; // النقاط الممنوحة للإجابة الصحيحة

  QuestionModel({
    this.id,
    required this.caseId,
    required this.question,
    required this.correctAnswer,
    required this.explanation,
    required this.options,
    required this.points,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'case_id': caseId,
      'question': question,
      'correct_answer': correctAnswer,
      'explanation': explanation,
      'options': options.join('|||'), // فصل الخيارات بـ |||
      'points': points,
    };
  }

  factory QuestionModel.fromMap(Map<String, dynamic> map) {
    return QuestionModel(
      id: map['id'] as int?,
      caseId: map['case_id'] as int,
      question: map['question'] as String,
      correctAnswer: map['correct_answer'] as String,
      explanation: map['explanation'] as String,
      options: (map['options'] as String).split('|||'),
      points: map['points'] as int,
    );
  }

  QuestionModel copyWith({
    int? id,
    int? caseId,
    String? question,
    String? correctAnswer,
    String? explanation,
    List<String>? options,
    int? points,
  }) {
    return QuestionModel(
      id: id ?? this.id,
      caseId: caseId ?? this.caseId,
      question: question ?? this.question,
      correctAnswer: correctAnswer ?? this.correctAnswer,
      explanation: explanation ?? this.explanation,
      options: options ?? this.options,
      points: points ?? this.points,
    );
  }
}
