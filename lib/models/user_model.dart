/// نموذج بيانات المستخدم
/// User Data Model
class UserModel {
  final int? id;
  final String username;
  final String passwordHash; // كلمة المرور مشفرة
  final String? profileImagePath; // مسار الصورة الشخصية
  final DateTime createdAt;

  UserModel({
    this.id,
    required this.username,
    required this.passwordHash,
    this.profileImagePath,
    required this.createdAt,
  });

  // تحويل إلى Map للتخزين في قاعدة البيانات
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'username': username,
      'password_hash': passwordHash,
      'profile_image_path': profileImagePath,
      'created_at': createdAt.toIso8601String(),
    };
  }

  // إنشاء من Map
  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] as int?,
      username: map['username'] as String,
      passwordHash: map['password_hash'] as String,
      profileImagePath: map['profile_image_path'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  // نسخة من الكائن مع تحديث الحقول
  UserModel copyWith({
    int? id,
    String? username,
    String? passwordHash,
    String? profileImagePath,
    DateTime? createdAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      username: username ?? this.username,
      passwordHash: passwordHash ?? this.passwordHash,
      profileImagePath: profileImagePath ?? this.profileImagePath,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
