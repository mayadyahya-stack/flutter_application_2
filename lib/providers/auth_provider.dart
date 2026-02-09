import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

/// Provider لإدارة حالة المصادقة
/// Authentication State Provider
class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();
  
  UserModel? _currentUser;
  bool _isLoading = false;
  bool _isAuthenticated = false;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _isAuthenticated;

  AuthProvider() {
    _checkAuthStatus();
  }

  /// التحقق من حالة تسجيل الدخول عند بدء التطبيق
  Future<void> _checkAuthStatus() async {
    _isLoading = true;
    notifyListeners();

    try {
      final isLoggedIn = await _authService.isLoggedIn();
      if (isLoggedIn) {
        _currentUser = await _authService.getCurrentUser();
        _isAuthenticated = _currentUser != null;
      } else {
        _isAuthenticated = false;
        _currentUser = null;
      }
    } catch (e) {
      debugPrint('Error checking auth status: $e');
      _isAuthenticated = false;
      _currentUser = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// تسجيل الدخول
  Future<Map<String, dynamic>> login({
    required String username,
    required String password,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final result = await _authService.login(
        username: username,
        password: password,
      );

      if (result['success'] == true) {
        _currentUser = result['user'] as UserModel;
        _isAuthenticated = true;
      } else {
        _isAuthenticated = false;
        _currentUser = null;
      }

      return result;
    } catch (e) {
      return {
        'success': false,
        'message': 'حدث خطأ: ${e.toString()}',
      };
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// تسجيل مستخدم جديد
  Future<Map<String, dynamic>> register({
    required String username,
    required String password,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final result = await _authService.register(
        username: username,
        password: password,
      );

      if (result['success'] == true) {
        _currentUser = result['user'] as UserModel;
        _isAuthenticated = true;
      } else {
        _isAuthenticated = false;
        _currentUser = null;
      }

      return result;
    } catch (e) {
      return {
        'success': false,
        'message': 'حدث خطأ: ${e.toString()}',
      };
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// تسجيل الخروج
  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();

    try {
      await _authService.logout();
      _currentUser = null;
      _isAuthenticated = false;
    } catch (e) {
      debugPrint('Error logging out: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// تحديث الصورة الشخصية
  Future<Map<String, dynamic>> updateProfileImage(String imagePath) async {
    if (_currentUser == null) {
      return {
        'success': false,
        'message': 'لا يوجد مستخدم مسجل دخول',
      };
    }

    _isLoading = true;
    notifyListeners();

    try {
      final result = await _authService.updateProfileImage(
        userId: _currentUser!.id!,
        imagePath: imagePath,
      );

      if (result['success'] == true) {
        _currentUser = result['user'] as UserModel;
      }

      return result;
    } catch (e) {
      return {
        'success': false,
        'message': 'حدث خطأ: ${e.toString()}',
      };
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// تحديث بيانات المستخدم الحالي
  Future<void> refreshCurrentUser() async {
    if (_currentUser?.id != null) {
      _currentUser = await _authService.getCurrentUser();
      notifyListeners();
    }
  }
}
