import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/case_provider.dart';
import '../../utils/app_theme.dart';

/// شاشة عرض الأدلة
class EvidenceScreen extends StatefulWidget {
  final int caseId;

  const EvidenceScreen({super.key, required this.caseId});

  @override
  State<EvidenceScreen> createState() => _EvidenceScreenState();
}

class _EvidenceScreenState extends State<EvidenceScreen> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<CaseProvider>(context, listen: false)
          .selectCase(widget.caseId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.darkBackground,
      appBar: AppBar(
        title: const Text('الأدلة الرقمية'),
      ),
      body: Consumer<CaseProvider>(
        builder: (context, caseProvider, _) {
          if (caseProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final evidenceList = caseProvider.caseEvidence;
          if (evidenceList.isEmpty) {
            return const Center(
              child: Text('لا توجد أدلة متاحة'),
            );
          }

          // تحديد الدليل الحالي
          if (_selectedIndex >= evidenceList.length) {
            _selectedIndex = 0;
          }
          final currentEvidence = evidenceList[_selectedIndex];

          return Column(
            children: [
              // عرض الدليل الحالي
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  currentEvidence.title,
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              Text(
                                '${_selectedIndex + 1} / ${evidenceList.length}',
                                style: const TextStyle(
                                  color: AppTheme.textSecondary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            currentEvidence.description,
                            style: const TextStyle(
                              fontSize: 16,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 24),
                          
                          // عرض الصورة أو المحتوى
                          if (currentEvidence.type == 'image')
                            _buildImageEvidence(currentEvidence.assetPath)
                          else if (currentEvidence.type == 'text' ||
                              currentEvidence.type == 'log')
                            _buildTextEvidence(currentEvidence.content ?? ''),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // أزرار التنقل
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.darkSurface,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 10,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    ElevatedButton.icon(
                      onPressed: _selectedIndex > 0
                          ? () {
                              setState(() {
                                _selectedIndex--;
                              });
                            }
                          : null,
                      icon: const Icon(Icons.arrow_back),
                      label: const Text('السابق'),
                    ),
                    ElevatedButton.icon(
                      onPressed: _selectedIndex < evidenceList.length - 1
                          ? () {
                              setState(() {
                                _selectedIndex++;
                              });
                            }
                          : null,
                      icon: const Icon(Icons.arrow_forward),
                      label: const Text('التالي'),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildImageEvidence(String assetPath) {
    return Container(
      width: double.infinity,
      height: 300,
      decoration: BoxDecoration(
        color: AppTheme.darkSurface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.asset(
          assetPath,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.broken_image,
                    size: 64,
                    color: AppTheme.textSecondary,
                  ),
                  SizedBox(height: 8),
                  Text(
                    'الصورة غير متاحة',
                    style: TextStyle(color: AppTheme.textSecondary),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildTextEvidence(String content) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.darkSurface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: SelectableText(
        content,
        style: const TextStyle(
          fontSize: 14,
          fontFamily: 'monospace',
        ),
      ),
    );
  }
}
