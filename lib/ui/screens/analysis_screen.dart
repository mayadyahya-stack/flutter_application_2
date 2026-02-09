import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/case_provider.dart';
import '../../providers/progress_provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/app_theme.dart';
import 'result_screen.dart';

/// شاشة التحليل واتخاذ القرار
class AnalysisScreen extends StatefulWidget {
  final int caseId;

  const AnalysisScreen({super.key, required this.caseId});

  @override
  State<AnalysisScreen> createState() => _AnalysisScreenState();
}

class _AnalysisScreenState extends State<AnalysisScreen> {
  int _currentQuestionIndex = 0;
  final Map<int, String> _answers = {}; // questionId -> answer

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<CaseProvider>(context, listen: false)
          .selectCase(widget.caseId);
    });
  }

  void _selectAnswer(String answer) {
    setState(() {
      final questionId = Provider.of<CaseProvider>(context, listen: false)
          .caseQuestions[_currentQuestionIndex]
          .id!;
      _answers[questionId] = answer;
    });
  }

  Future<void> _submitAnswer() async {
    final caseProvider = Provider.of<CaseProvider>(context, listen: false);
    final progressProvider = Provider.of<ProgressProvider>(context, listen: false);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    final userId = authProvider.currentUser?.id;
    if (userId == null) return;

    final question = caseProvider.caseQuestions[_currentQuestionIndex];
    final userAnswer = _answers[question.id!] ?? '';

    if (userAnswer.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('يرجى اختيار إجابة'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
      return;
    }

    // حفظ الإجابة
    await progressProvider.saveAnswer(
      userId: userId,
      caseId: widget.caseId,
      questionId: question.id!,
      userAnswer: userAnswer,
      correctAnswer: question.correctAnswer,
      points: question.points,
    );

    // الانتقال للسؤال التالي أو النتيجة
    if (_currentQuestionIndex < caseProvider.caseQuestions.length - 1) {
      setState(() {
        _currentQuestionIndex++;
      });
    } else {
      // إكمال القضية
      await progressProvider.completeCase(userId, widget.caseId);

      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) => ResultScreen(caseId: widget.caseId),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.darkBackground,
      appBar: AppBar(
        title: const Text('التحليل والتحقيق'),
      ),
      body: Consumer<CaseProvider>(
        builder: (context, caseProvider, _) {
          if (caseProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final questions = caseProvider.caseQuestions;
          if (questions.isEmpty) {
            return const Center(child: Text('لا توجد أسئلة متاحة'));
          }

          if (_currentQuestionIndex >= questions.length) {
            return const Center(child: Text('تم إكمال جميع الأسئلة'));
          }

          final question = questions[_currentQuestionIndex];
          final currentAnswer = _answers[question.id!] ?? '';

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // شريط التقدم
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'السؤال ${_currentQuestionIndex + 1} من ${questions.length}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              '${((_currentQuestionIndex + 1) / questions.length * 100).toInt()}%',
                              style: const TextStyle(
                                color: AppTheme.primaryColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        LinearProgressIndicator(
                          value: (_currentQuestionIndex + 1) / questions.length,
                          backgroundColor: AppTheme.darkDivider,
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            AppTheme.primaryColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // السؤال
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'السؤال:',
                          style: TextStyle(
                            fontSize: 14,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          question.question,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // خيارات الإجابة
                ...question.options.map((option) {
                  final isSelected = currentAnswer == option;
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    color: isSelected
                        ? AppTheme.primaryColor.withOpacity(0.2)
                        : null,
                    child: InkWell(
                      onTap: () => _selectAnswer(option),
                      borderRadius: BorderRadius.circular(12),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Radio<String>(
                              value: option,
                              groupValue: currentAnswer,
                              onChanged: (value) {
                                if (value != null) {
                                  _selectAnswer(value);
                                }
                              },
                            ),
                            Expanded(
                              child: Text(
                                option,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: isSelected
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),

                const SizedBox(height: 24),

                // زر الإرسال
                ElevatedButton(
                  onPressed: _submitAnswer,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.all(16),
                  ),
                  child: Text(
                    _currentQuestionIndex < questions.length - 1
                        ? 'التالي'
                        : 'إنهاء التحليل',
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
