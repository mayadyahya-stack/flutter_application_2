import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import 'database_service.dart';

/// خدمة المصادقة المحلية
/// Local Authentication Service
class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  final DatabaseService _dbService = DatabaseService();
  static const String _isLoggedInKey = 'is_logged_in';
  static const String _currentUserIdKey = 'current_user_id';
  static const String _currentUsernameKey = 'current_username';

  /// تشفير كلمة المرور باستخدام SHA-256
  String _hashPassword(String password) {
    var bytes = utf8.encode(password);
    var digest = sha256.convert(bytes);
    return digest.toString();
  }

  /// تسجيل مستخدم جديد
  Future<Map<String, dynamic>> register({
    required String username,
    required String password,
  }) async {
    try {
      // التحقق من صحة المدخلات
      if (username.isEmpty || username.length < 3) {
        return {
          'success': false,
          'message': 'اسم المستخدم يجب أن يكون 3 أحرف على الأقل',
        };
      }

      if (password.isEmpty || password.length < 6) {
        return {
          'success': false,
          'message': 'كلمة المرور يجب أن تكون 6 أحرف على الأقل',
        };
      }

      // التحقق من وجود المستخدم
      final existingUser = await _dbService.getUserByUsername(username);
      if (existingUser != null) {
        return {
          'success': false,
          'message': 'اسم المستخدم موجود بالفعل',
        };
      }

      // إنشاء مستخدم جديد
      final user = UserModel(
        username: username,
        passwordHash: _hashPassword(password),
        createdAt: DateTime.now(),
      );

      final userId = await _dbService.insertUser(user);

      if (userId > 0) {
        return {
          'success': true,
          'message': 'تم إنشاء الحساب بنجاح',
          'user': user.copyWith(id: userId),
        };
      } else {
        return {
          'success': false,
          'message': 'فشل إنشاء الحساب',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'حدث خطأ: ${e.toString()}',
      };
    }
  }

  /// تسجيل الدخول
  Future<Map<String, dynamic>> login({
    required String username,
    required String password,
  }) async {
    try {
      // التحقق من صحة المدخلات
      if (username.isEmpty || password.isEmpty) {
        return {
          'success': false,
          'message': 'يرجى إدخال اسم المستخدم وكلمة المرور',
        };
      }

      // البحث عن المستخدم
      final user = await _dbService.getUserByUsername(username);
      if (user == null) {
        return {
          'success': false,
          'message': 'اسم المستخدم أو كلمة المرور غير صحيحة',
        };
      }

      // التحقق من كلمة المرور
      final hashedPassword = _hashPassword(password);
      if (user.passwordHash != hashedPassword) {
        return {
          'success': false,
          'message': 'اسم المستخدم أو كلمة المرور غير صحيحة',
        };
      }

      // حفظ حالة تسجيل الدخول
      await _saveLoginState(user.id!, user.username);

      return {
        'success': true,
        'message': 'تم تسجيل الدخول بنجاح',
        'user': user,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'حدث خطأ: ${e.toString()}',
      };
    }
  }

  /// حفظ حالة تسجيل الدخول
  Future<void> _saveLoginState(int userId, String username) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_isLoggedInKey, true);
    await prefs.setInt(_currentUserIdKey, userId);
    await prefs.setString(_currentUsernameKey, username);
  }

  /// تسجيل الخروج
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_isLoggedInKey, false);
    await prefs.remove(_currentUserIdKey);
    await prefs.remove(_currentUsernameKey);
  }

  /// التحقق من حالة تسجيل الدخول
  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_isLoggedInKey) ?? false;
  }

  /// الحصول على معرف المستخدم الحالي
  Future<int?> getCurrentUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_currentUserIdKey);
  }

  /// الحصول على اسم المستخدم الحالي
  Future<String?> getCurrentUsername() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_currentUsernameKey);
  }

  /// الحصول على بيانات المستخدم الحالي
  Future<UserModel?> getCurrentUser() async {
    final userId = await getCurrentUserId();
    if (userId == null) return null;
    return await _dbService.getUserById(userId);
  }

  /// تحديث الصورة الشخصية للمستخدم
  Future<Map<String, dynamic>> updateProfileImage({
    required int userId,
    required String imagePath,
  }) async {
    try {
      final user = await _dbService.getUserById(userId);
      if (user == null) {
        return {
          'success': false,
          'message': 'المستخدم غير موجود',
        };
      }

      final updatedUser = user.copyWith(profileImagePath: imagePath);
      await _dbService.updateUser(updatedUser);

      return {
        'success': true,
        'message': 'تم تحديث الصورة الشخصية بنجاح',
        'user': updatedUser,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'حدث خطأ: ${e.toString()}',
      };
    }
  }
}
