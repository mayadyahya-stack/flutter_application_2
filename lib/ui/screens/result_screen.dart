// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/case_provider.dart';
import '../../providers/progress_provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/app_theme.dart';
import 'home_screen.dart';

/// شاشة النتيجة والتغذية الراجعة
class ResultScreen extends StatefulWidget {
  final int caseId;

  const ResultScreen({super.key, required this.caseId});

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadResults();
    });
  }

  Future<void> _loadResults() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final progressProvider =
        Provider.of<ProgressProvider>(context, listen: false);

    final userId = authProvider.currentUser?.id;
    if (userId == null) return;

    await progressProvider.loadProgress(userId, widget.caseId);
    await Provider.of<CaseProvider>(context, listen: false)
        .selectCase(widget.caseId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.darkBackground,
      appBar: AppBar(
        title: const Text('نتائج التحليل'),
      ),
      body: Consumer3<CaseProvider, ProgressProvider, AuthProvider>(
        builder: (context, caseProvider, progressProvider, authProvider, _) {
          final progress = progressProvider.getProgressForCase(widget.caseId);
          final questions = caseProvider.caseQuestions;
          final decisions = progressProvider.getDecisionsForCase(widget.caseId);

          if (progress == null) {
            return const Center(child: CircularProgressIndicator());
          }

          final percentage = progress.completionPercentage;
          final isPassed = percentage >= 70; // 70% للنجاح

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // بطاقة النتيجة الرئيسية
                Card(
                  color: isPassed ? AppTheme.successColor : AppTheme.errorColor,
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        Icon(
                          isPassed ? Icons.check_circle : Icons.cancel,
                          size: 80,
                          color: AppTheme.textPrimary,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          isPassed ? 'تهانينا! لقد نجحت' : 'لم تنجح هذه المرة',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          '${progress.score} / ${progress.totalScore} نقطة',
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${percentage.toStringAsFixed(1)}%',
                          style: const TextStyle(
                            fontSize: 20,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // تفاصيل الإجابات
                const Text(
                  'تفاصيل الإجابات:',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),

                ...questions.asMap().entries.map((entry) {
                  final index = entry.key;
                  final question = entry.value;
                  final decision = decisions.firstWhere(
                    (d) => d.questionId == question.id,
                    orElse: () => decisions.first, // fallback
                  );

                  final isCorrect = decision.isCorrect;

                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    color: isCorrect
                        ? AppTheme.successColor.withOpacity(0.1)
                        : AppTheme.errorColor.withOpacity(0.1),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                isCorrect ? Icons.check : Icons.close,
                                color: isCorrect
                                    ? AppTheme.successColor
                                    : AppTheme.errorColor,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'السؤال ${index + 1}: ${question.question}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'إجابتك: ${decision.userAnswer}',
                            style: const TextStyle(
                              color: AppTheme.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'الإجابة الصحيحة: ${question.correctAnswer}',
                            style: TextStyle(
                              color: isCorrect
                                  ? AppTheme.successColor
                                  : AppTheme.errorColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppTheme.darkSurface,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'التفسير:',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  question.explanation,
                                  style: const TextStyle(fontSize: 14),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),

                const SizedBox(height: 24),

                // زر العودة
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (_) => const HomeScreen()),
                      (route) => false,
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.all(16),
                  ),
                  child: const Text(
                    'العودة للقائمة الرئيسية',
                    style: TextStyle(fontSize: 16),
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
