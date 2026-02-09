/// نموذج بيانات الدليل
/// Evidence Data Model
class EvidenceModel {
  final int? id;
  final int caseId;
  final String type; // image, text, log, file
  final String title;
  final String description;
  final String assetPath; // مسار الصورة أو الملف في Assets
  final String? content; // محتوى نصي للدليل
  final int orderIndex; // ترتيب عرض الدليل

  EvidenceModel({
    this.id,
    required this.caseId,
    required this.type,
    required this.title,
    required this.description,
    required this.assetPath,
    this.content,
    required this.orderIndex,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'case_id': caseId,
      'type': type,
      'title': title,
      'description': description,
      'asset_path': assetPath,
      'content': content,
      'order_index': orderIndex,
    };
  }

  factory EvidenceModel.fromMap(Map<String, dynamic> map) {
    return EvidenceModel(
      id: map['id'] as int?,
      caseId: map['case_id'] as int,
      type: map['type'] as String,
      title: map['title'] as String,
      description: map['description'] as String,
      assetPath: map['asset_path'] as String,
      content: map['content'] as String?,
      orderIndex: map['order_index'] as int,
    );
  }

  EvidenceModel copyWith({
    int? id,
    int? caseId,
    String? type,
    String? title,
    String? description,
    String? assetPath,
    String? content,
    int? orderIndex,
  }) {
    return EvidenceModel(
      id: id ?? this.id,
      caseId: caseId ?? this.caseId,
      type: type ?? this.type,
      title: title ?? this.title,
      description: description ?? this.description,
      assetPath: assetPath ?? this.assetPath,
      content: content ?? this.content,
      orderIndex: orderIndex ?? this.orderIndex,
    );
  }
}
