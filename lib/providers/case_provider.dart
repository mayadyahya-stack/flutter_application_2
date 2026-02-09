import 'package:flutter/foundation.dart';
import '../models/case_model.dart';
import '../models/evidence_model.dart';
import '../models/question_model.dart';
import '../services/database_service.dart';

/// Provider لإدارة حالة القضايا
/// Case State Provider
class CaseProvider with ChangeNotifier {
  final DatabaseService _dbService = DatabaseService();
  
  List<CaseModel> _cases = [];
  CaseModel? _selectedCase;
  List<EvidenceModel> _caseEvidence = [];
  List<QuestionModel> _caseQuestions = [];
  bool _isLoading = false;

  List<CaseModel> get cases => _cases;
  CaseModel? get selectedCase => _selectedCase;
  List<EvidenceModel> get caseEvidence => _caseEvidence;
  List<QuestionModel> get caseQuestions => _caseQuestions;
  bool get isLoading => _isLoading;

  /// تحميل جميع القضايا
  Future<void> loadCases() async {
    _isLoading = true;
    notifyListeners();

    try {
      _cases = await _dbService.getAllCases();
    } catch (e) {
      debugPrint('Error loading cases: $e');
      _cases = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// تحديد قضية معينة
  Future<void> selectCase(int caseId) async {
    _isLoading = true;
    notifyListeners();

    try {
      _selectedCase = await _dbService.getCaseById(caseId);
      if (_selectedCase != null) {
        _caseEvidence = await _dbService.getEvidenceByCaseId(caseId);
        _caseQuestions = await _dbService.getQuestionsByCaseId(caseId);
      }
    } catch (e) {
      debugPrint('Error selecting case: $e');
      _selectedCase = null;
      _caseEvidence = [];
      _caseQuestions = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// إعادة تعيين القضية المحددة
  void clearSelectedCase() {
    _selectedCase = null;
    _caseEvidence = [];
    _caseQuestions = [];
    notifyListeners();
  }

  /// الحصول على قضية بالمعرف
  Future<CaseModel?> getCaseById(int caseId) async {
    try {
      return await _dbService.getCaseById(caseId);
    } catch (e) {
      debugPrint('Error getting case: $e');
      return null;
    }
  }
}
