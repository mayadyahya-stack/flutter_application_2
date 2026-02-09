/// نموذج بيانات القضية
/// Case Data Model
class CaseModel {
  final int? id;
  final String title;
  final String description;
  final String difficulty; // easy, medium, hard
  final String category; // hacking, fraud, data_theft, etc.
  final int estimatedTime; // بالدقائق
  final DateTime createdAt;

  CaseModel({
    this.id,
    required this.title,
    required this.description,
    required this.difficulty,
    required this.category,
    required this.estimatedTime,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'difficulty': difficulty,
      'category': category,
      'estimated_time': estimatedTime,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory CaseModel.fromMap(Map<String, dynamic> map) {
    return CaseModel(
      id: map['id'] as int?,
      title: map['title'] as String,
      description: map['description'] as String,
      difficulty: map['difficulty'] as String,
      category: map['category'] as String,
      estimatedTime: map['estimated_time'] as int,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  CaseModel copyWith({
    int? id,
    String? title,
    String? description,
    String? difficulty,
    String? category,
    int? estimatedTime,
    DateTime? createdAt,
  }) {
    return CaseModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      difficulty: difficulty ?? this.difficulty,
      category: category ?? this.category,
      estimatedTime: estimatedTime ?? this.estimatedTime,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
