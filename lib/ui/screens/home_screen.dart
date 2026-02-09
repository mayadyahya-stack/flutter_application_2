// ignore_for_file: use_build_context_synchronously

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/case_provider.dart';
import '../../utils/app_theme.dart';
import '../../utils/constants.dart';
import 'case_details_screen.dart';
import 'statistics_screen.dart';
import 'settings_screen.dart';

/// الشاشة الرئيسية (قائمة القضايا)
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<CaseProvider>(context, listen: false).loadCases();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.darkBackground,
      appBar: AppBar(
        title: const Text(AppConstants.appNameAr),
        leading: Consumer<AuthProvider>(
          builder: (context, authProvider, _) {
            final user = authProvider.currentUser;
            return GestureDetector(
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const SettingsScreen()),
                );
              },
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: CircleAvatar(
                  backgroundColor: AppTheme.primaryColor,
                  backgroundImage: user?.profileImagePath != null
                      ? FileImage(File(user!.profileImagePath!))
                      : null,
                  child: user?.profileImagePath == null
                      ? const Icon(Icons.person, color: AppTheme.textPrimary)
                      : null,
                ),
              ),
            );
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              final confirmed = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('تسجيل الخروج'),
                  content: const Text('هل أنت متأكد من تسجيل الخروج؟'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('إلغاء'),
                    ),
                    ElevatedButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text('تسجيل الخروج'),
                    ),
                  ],
                ),
              );

              if (confirmed == true && mounted) {
                await Provider.of<AuthProvider>(context, listen: false).logout();
                if (mounted) {
                  Navigator.of(context).pushNamedAndRemoveUntil(
                    '/login',
                    (route) => false,
                  );
                }
              }
            },
          ),
        ],
      ),
      body: _getBody(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.cases),
            label: 'القضايا',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.analytics),
            label: 'الإحصائيات',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'الإعدادات',
          ),
        ],
      ),
    );
  }

  Widget _getBody() {
    switch (_selectedIndex) {
      case 0:
        return _buildCasesList();
      case 1:
        return const StatisticsScreen();
      case 2:
        return const SettingsScreen();
      default:
        return _buildCasesList();
    }
  }

  Widget _buildCasesList() {
    return Consumer<CaseProvider>(
      builder: (context, caseProvider, _) {
        if (caseProvider.isLoading) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (caseProvider.cases.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.inbox,
                  size: 64,
                  color: AppTheme.textSecondary,
                ),
                SizedBox(height: 16),
                Text(
                  'لا توجد قضايا متاحة',
                  style: TextStyle(color: AppTheme.textSecondary),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: caseProvider.cases.length,
          itemBuilder: (context, index) {
            final caseModel = caseProvider.cases[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 16),
              child: ListTile(
                contentPadding: const EdgeInsets.all(16),
                leading: Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: _getDifficultyColor(caseModel.difficulty),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.folder_special,
                    color: AppTheme.textPrimary,
                  ),
                ),
                title: Text(
                  caseModel.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 8),
                    Text(caseModel.description),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _buildDifficultyChip(caseModel.difficulty),
                        const SizedBox(width: 8),
                        const Icon(
                          Icons.access_time,
                          size: 16,
                          color: AppTheme.textSecondary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${caseModel.estimatedTime} دقيقة',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                trailing: const Icon(Icons.arrow_forward_ios),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => CaseDetailsScreen(caseId: caseModel.id!),
                    ),
                  );
                },
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildDifficultyChip(String difficulty) {
    Color color;
    String label;

    switch (difficulty) {
      case AppConstants.difficultyEasy:
        color = AppTheme.successColor;
        label = 'سهل';
        break;
      case AppConstants.difficultyMedium:
        color = AppTheme.accentColor;
        label = 'متوسط';
        break;
      case AppConstants.difficultyHard:
        color = AppTheme.errorColor;
        label = 'صعب';
        break;
      default:
        color = AppTheme.textSecondary;
        label = difficulty;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Color _getDifficultyColor(String difficulty) {
    switch (difficulty) {
      case AppConstants.difficultyEasy:
        return AppTheme.successColor;
      case AppConstants.difficultyMedium:
        return AppTheme.accentColor;
      case AppConstants.difficultyHard:
        return AppTheme.errorColor;
      default:
        return AppTheme.primaryColor;
    }
  }
}
