/// نموذج بيانات تقدم المستخدم
/// User Progress Model
class ProgressModel {
  final int? id;
  final int userId;
  final int caseId;
  final bool isCompleted;
  final int score; // النقاط المحققة
  final int totalScore; // إجمالي النقاط الممكنة
  final DateTime? startedAt;
  final DateTime? completedAt;
  final Map<String, String> answers; // إجابات المستخدم على الأسئلة

  ProgressModel({
    this.id,
    required this.userId,
    required this.caseId,
    required this.isCompleted,
    required this.score,
    required this.totalScore,
    this.startedAt,
    this.completedAt,
    required this.answers,
  });

  Map<String, dynamic> toMap() {
    // تحويل Map إلى JSON string
    String answersJson = answers.entries
        .map((e) => '"${e.key}":"${e.value}"')
        .join(',');
    answersJson = '{$answersJson}';

    return {
      'id': id,
      'user_id': userId,
      'case_id': caseId,
      'is_completed': isCompleted ? 1 : 0,
      'score': score,
      'total_score': totalScore,
      'started_at': startedAt?.toIso8601String(),
      'completed_at': completedAt?.toIso8601String(),
      'answers': answersJson,
    };
  }

  factory ProgressModel.fromMap(Map<String, dynamic> map) {
    // تحويل JSON string إلى Map
    Map<String, String> answersMap = {};
    String answersStr = map['answers'] as String? ?? '{}';
    if (answersStr.isNotEmpty && answersStr != '{}') {
      // معالجة بسيطة لتحويل JSON string إلى Map
      answersStr = answersStr.replaceAll('{', '').replaceAll('}', '');
      if (answersStr.isNotEmpty) {
        List<String> pairs = answersStr.split(',');
        for (String pair in pairs) {
          List<String> keyValue = pair.split(':');
          if (keyValue.length == 2) {
            String key = keyValue[0].replaceAll('"', '').trim();
            String value = keyValue[1].replaceAll('"', '').trim();
            answersMap[key] = value;
          }
        }
      }
    }

    return ProgressModel(
      id: map['id'] as int?,
      userId: map['user_id'] as int,
      caseId: map['case_id'] as int,
      isCompleted: (map['is_completed'] as int) == 1,
      score: map['score'] as int,
      totalScore: map['total_score'] as int,
      startedAt: map['started_at'] != null
          ? DateTime.parse(map['started_at'] as String)
          : null,
      completedAt: map['completed_at'] != null
          ? DateTime.parse(map['completed_at'] as String)
          : null,
      answers: answersMap,
    );
  }

  ProgressModel copyWith({
    int? id,
    int? userId,
    int? caseId,
    bool? isCompleted,
    int? score,
    int? totalScore,
    DateTime? startedAt,
    DateTime? completedAt,
    Map<String, String>? answers,
  }) {
    return ProgressModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      caseId: caseId ?? this.caseId,
      isCompleted: isCompleted ?? this.isCompleted,
      score: score ?? this.score,
      totalScore: totalScore ?? this.totalScore,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
      answers: answers ?? this.answers,
    );
  }

  // حساب نسبة الإنجاز
  double get completionPercentage {
    if (totalScore == 0) return 0.0;
    return (score / totalScore) * 100;
  }
}
