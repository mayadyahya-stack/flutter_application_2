import 'package:flutter/foundation.dart';
import '../models/progress_model.dart';
import '../models/decision_model.dart';
import '../services/database_service.dart';

/// Provider لإدارة حالة التقدم
/// Progress State Provider
class ProgressProvider with ChangeNotifier {
  final DatabaseService _dbService = DatabaseService();
  
  Map<int, ProgressModel> _userProgress = {}; // caseId -> ProgressModel
  final Map<int, List<DecisionModel>> _caseDecisions = {}; // caseId -> Decisions
  Map<String, dynamic>? _userStatistics;
  bool _isLoading = false;

  Map<int, ProgressModel> get userProgress => _userProgress;
  Map<String, dynamic>? get userStatistics => _userStatistics;
  bool get isLoading => _isLoading;

  /// تحميل تقدم المستخدم لقضية معينة
  Future<ProgressModel?> loadProgress(int userId, int caseId) async {
    _isLoading = true;
    notifyListeners();

    try {
      final progress = await _dbService.getProgress(userId, caseId);
      if (progress != null) {
        _userProgress[caseId] = progress;
        // تحميل القرارات
        final decisions = await _dbService.getDecisionsByProgress(userId, caseId);
        _caseDecisions[caseId] = decisions;
      }
      return progress;
    } catch (e) {
      debugPrint('Error loading progress: $e');
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// بدء قضية جديدة
  Future<ProgressModel> startCase({
    required int userId,
    required int caseId,
    required int totalScore,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      // التحقق من وجود تقدم سابق
      var progress = await _dbService.getProgress(userId, caseId);
      
      if (progress == null) {
        // إنشاء تقدم جديد
        progress = ProgressModel(
          userId: userId,
          caseId: caseId,
          isCompleted: false,
          score: 0,
          totalScore: totalScore,
          startedAt: DateTime.now(),
          answers: {},
        );
        final id = await _dbService.insertProgress(progress);
        progress = progress.copyWith(id: id);
      }

      _userProgress[caseId] = progress;
      return progress;
    } catch (e) {
      debugPrint('Error starting case: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// حفظ إجابة على سؤال
  Future<void> saveAnswer({
    required int userId,
    required int caseId,
    required int questionId,
    required String userAnswer,
    required String correctAnswer,
    required int points,
  }) async {
    try {
      final progress = _userProgress[caseId];
      if (progress == null) return;

      final isCorrect = userAnswer == correctAnswer;
      
      // حفظ القرار
      final decision = DecisionModel(
        userId: userId,
        caseId: caseId,
        questionId: questionId,
        userAnswer: userAnswer,
        isCorrect: isCorrect,
        answeredAt: DateTime.now(),
      );
      await _dbService.insertDecision(decision);

      // تحديث التقدم
      final updatedAnswers = Map<String, String>.from(progress.answers);
      updatedAnswers[questionId.toString()] = userAnswer;

      final newScore = isCorrect 
          ? progress.score + points 
          : progress.score;

      final updatedProgress = progress.copyWith(
        score: newScore,
        answers: updatedAnswers,
      );

      await _dbService.updateProgress(updatedProgress);
      _userProgress[caseId] = updatedProgress;

      // تحديث قائمة القرارات
      if (_caseDecisions[caseId] == null) {
        _caseDecisions[caseId] = [];
      }
      _caseDecisions[caseId]!.add(decision);

      notifyListeners();
    } catch (e) {
      debugPrint('Error saving answer: $e');
    }
  }

  /// إكمال القضية
  Future<void> completeCase(int userId, int caseId) async {
    try {
      final progress = _userProgress[caseId];
      if (progress == null) return;

      final updatedProgress = progress.copyWith(
        isCompleted: true,
        completedAt: DateTime.now(),
      );

      await _dbService.updateProgress(updatedProgress);
      _userProgress[caseId] = updatedProgress;

      // تحديث الإحصائيات
      await loadUserStatistics(userId);

      notifyListeners();
    } catch (e) {
      debugPrint('Error completing case: $e');
    }
  }

  /// تحميل إحصائيات المستخدم
  Future<void> loadUserStatistics(int userId) async {
    _isLoading = true;
    notifyListeners();

    try {
      _userStatistics = await _dbService.getUserStatistics(userId);
    } catch (e) {
      debugPrint('Error loading statistics: $e');
      _userStatistics = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// تحميل جميع تقدم المستخدم
  Future<void> loadAllUserProgress(int userId) async {
    _isLoading = true;
    notifyListeners();

    try {
      final progressList = await _dbService.getUserProgress(userId);
      _userProgress = {
        for (var progress in progressList) progress.caseId: progress
      };
    } catch (e) {
      debugPrint('Error loading all progress: $e');
      _userProgress = {};
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// الحصول على تقدم قضية معينة
  ProgressModel? getProgressForCase(int caseId) {
    return _userProgress[caseId];
  }

  /// الحصول على القرارات لقضية معينة
  List<DecisionModel> getDecisionsForCase(int caseId) {
    return _caseDecisions[caseId] ?? [];
  }
}
