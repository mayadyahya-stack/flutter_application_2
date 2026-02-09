import '../models/case_model.dart';
import '../models/evidence_model.dart';
import '../models/question_model.dart';
import '../utils/constants.dart';
import 'database_service.dart';

/// خدمة تهيئة البيانات التجريبية
/// Data Initialization Service
class DataInitializer {
  final DatabaseService _dbService = DatabaseService();

  /// تهيئة البيانات التجريبية
  Future<void> initializeData() async {
    // إنشاء القضايا التجريبية (سيضيف فقط القضايا غير الموجودة)
    await _createSampleCases();
  }

  Future<void> _createSampleCases() async {
    // الحصول على القضايا الموجودة للتحقق من التكرار
    final existingCases = await _dbService.getAllCases();
    final existingTitles = existingCases.map((c) => c.title).toSet();
    
    // دالة مساعدة للتحقق من وجود القضية قبل إضافتها
    Future<int?> addCaseIfNotExists(CaseModel caseModel) async {
      if (existingTitles.contains(caseModel.title)) {
        // البحث عن القضية الموجودة
        final existing = existingCases.firstWhere(
          (c) => c.title == caseModel.title,
        );
        return existing.id;
      }
      return await _dbService.insertCase(caseModel);
    }
    
    // القضية 1: اختراق الشبكة
    final case1 = CaseModel(
      title: 'اختراق شبكة الشركة',
      description:
          'تم اكتشاف محاولة اختراق لشبكة شركة تقنية. يجب تحليل الأدلة الرقمية لتحديد مصدر الهجوم وطبيعته.',
      difficulty: AppConstants.difficultyEasy,
      category: AppConstants.categoryHacking,
      estimatedTime: 15,
      createdAt: DateTime.now(),
    );
    final case1Id = await addCaseIfNotExists(case1);
    if (case1Id == null) return;

    // أدلة القضية 1
    await _dbService.insertEvidence(EvidenceModel(
      caseId: case1Id,
      type: AppConstants.evidenceTypeLog,
      title: 'سجل محاولات الدخول',
      description: 'سجل يوضح محاولات الدخول الفاشلة والناجحة',
      assetPath: 'assets/evidence/log1.txt',
      content: '''
[2024-01-15 10:23:45] محاولة دخول فاشلة من IP: 192.168.1.100
[2024-01-15 10:23:50] محاولة دخول فاشلة من IP: 192.168.1.100
[2024-01-15 10:23:55] محاولة دخول فاشلة من IP: 192.168.1.100
[2024-01-15 10:24:00] تسجيل دخول ناجح من IP: 192.168.1.100
[2024-01-15 10:24:05] الوصول إلى الملف: /var/www/sensitive_data.txt
[2024-01-15 10:24:10] تنزيل الملف: /var/www/sensitive_data.txt
      ''',
      orderIndex: 1,
    ));

    await _dbService.insertEvidence(EvidenceModel(
      caseId: case1Id,
      type: AppConstants.evidenceTypeImage,
      title: 'صورة شاشة النظام',
      description: 'لقطة شاشة من نظام المراقبة',
      assetPath: 'assets/evidence/screenshot1.png',
      orderIndex: 2,
    ));

    // أسئلة القضية 1
    await _dbService.insertQuestion(QuestionModel(
      caseId: case1Id,
      question: 'ما هو عنوان IP للمهاجم؟',
      correctAnswer: '192.168.1.100',
      explanation:
          'عنوان IP 192.168.1.100 ظهر في جميع محاولات الدخول الفاشلة والناجحة.',
      options: ['192.168.1.100', '192.168.1.101', '10.0.0.1', '172.16.0.1'],
      points: 10,
    ));

    await _dbService.insertQuestion(QuestionModel(
      caseId: case1Id,
      question: 'ما هو نوع الهجوم المستخدم في هذه القضية؟',
      correctAnswer: 'Brute Force Attack',
      explanation:
          'الهجوم من نوع Brute Force حيث تمت محاولات متعددة للدخول قبل النجاح.',
      options: [
        'Brute Force Attack',
        'SQL Injection',
        'Phishing',
        'DDoS Attack'
      ],
      points: 15,
    ));

    // القضية 2: سرقة البيانات
    final case2 = CaseModel(
      title: 'سرقة بيانات العملاء',
      description:
          'تم اكتشاف تسريب لبيانات عملاء شركة مالية. يجب تحليل الأدلة لتحديد كيفية حدوث التسريب.',
      difficulty: AppConstants.difficultyMedium,
      category: AppConstants.categoryDataTheft,
      estimatedTime: 25,
      createdAt: DateTime.now(),
    );
    final case2Id = await addCaseIfNotExists(case2);
    if (case2Id == null) return;

    // أدلة القضية 2
    await _dbService.insertEvidence(EvidenceModel(
      caseId: case2Id,
      type: AppConstants.evidenceTypeText,
      title: 'تقرير الأمان',
      description: 'تقرير من قسم الأمن المعلوماتي',
      assetPath: 'assets/evidence/report1.txt',
      content: '''
تقرير الأمان - 2024-01-20

تم اكتشاف نشاط مشبوه على الخادم الرئيسي في الساعة 14:30.
تم الوصول إلى قاعدة بيانات العملاء من حساب غير مصرح به.
تم تنزيل ملف يحتوي على 5000 سجل عميل.
الملف: customer_data_export_20240120.csv
      ''',
      orderIndex: 1,
    ));

    await _dbService.insertEvidence(EvidenceModel(
      caseId: case2Id,
      type: AppConstants.evidenceTypeLog,
      title: 'سجل قاعدة البيانات',
      description: 'سجل الوصول لقاعدة البيانات',
      assetPath: 'assets/evidence/db_log.txt',
      content: '''
[2024-01-20 14:30:15] اتصال من المستخدم: admin@internal
[2024-01-20 14:30:20] استعلام SQL: SELECT * FROM customers LIMIT 5000
[2024-01-20 14:30:25] تنفيذ استعلام التصدير
[2024-01-20 14:30:30] إنشاء الملف: customer_data_export_20240120.csv
[2024-01-20 14:30:35] تنزيل الملف عبر FTP
      ''',
      orderIndex: 2,
    ));

    // أسئلة القضية 2
    await _dbService.insertQuestion(QuestionModel(
      caseId: case2Id,
      question: 'كم عدد سجلات العملاء التي تم سرقتها؟',
      correctAnswer: '5000',
      explanation: 'التقرير يوضح أن 5000 سجل عميل تم تنزيلها.',
      options: ['1000', '2500', '5000', '10000'],
      points: 10,
    ));

    await _dbService.insertQuestion(QuestionModel(
      caseId: case2Id,
      question: 'ما هي طريقة نقل البيانات المسروقة؟',
      correctAnswer: 'FTP',
      explanation: 'السجل يوضح أن الملف تم تنزيله عبر FTP.',
      options: ['HTTP', 'FTP', 'Email', 'USB'],
      points: 15,
    ));

    await _dbService.insertQuestion(QuestionModel(
      caseId: case2Id,
      question: 'ما هو الحساب المستخدم في الوصول غير المصرح به؟',
      correctAnswer: 'admin@internal',
      explanation: 'سجل قاعدة البيانات يوضح أن الحساب admin@internal استخدم للوصول.',
      options: [
        'admin@internal',
        'user@external',
        'guest@public',
        'root@system'
      ],
      points: 20,
    ));

    // القضية 3: البرمجيات الخبيثة (Ransomware)
    final case3 = CaseModel(
      title: 'هجوم برمجية الفدية',
      description:
          'تم اكتشاف برمجية فدية على أحد أجهزة الشركة. يجب تحليل السلوك لتحديد نوع البرمجية.',
      difficulty: AppConstants.difficultyHard,
      category: AppConstants.categoryMalware,
      estimatedTime: 35,
      createdAt: DateTime.now(),
    );
    final case3Id = await addCaseIfNotExists(case3);
    if (case3Id == null) return;

    // أدلة القضية 3
    await _dbService.insertEvidence(EvidenceModel(
      caseId: case3Id,
      type: AppConstants.evidenceTypeLog,
      title: 'سجل نشاط برمجية الفدية',
      description: 'سجل يوضح نشاط برمجية الفدية',
      assetPath: 'assets/evidence/malware_log.txt',
      content: '''
[2024-01-25 09:15:00] بدء العملية: malware.exe
[2024-01-25 09:15:05] اتصال شبكي: 203.0.113.45:443
[2024-01-25 09:15:10] بدء تشفير الملفات
[2024-01-25 09:15:15] عدد الملفات المشفرة: 150
[2024-01-25 09:15:20] إنشاء ملف المطالبة: README.txt
[2024-01-25 09:15:25] اتصال شبكي: 203.0.113.45:443 (إرسال البيانات)
      ''',
      orderIndex: 1,
    ));

    await _dbService.insertEvidence(EvidenceModel(
      caseId: case3Id,
      type: AppConstants.evidenceTypeText,
      title: 'ملف المطالبة بالفدية',
      description: 'ملف المطالبة بالفدية',
      assetPath: 'assets/evidence/ransom_note.txt',
      content: '''
تم تشفير ملفاتك!
لفك التشفير، أرسل 0.5 BTC إلى:
1A1zP1eP5QGefi2DMPTfTL5SLmv7DivfNa

للتواصل: decrypt@example.com
      ''',
      orderIndex: 2,
    ));

    // أسئلة القضية 3
    await _dbService.insertQuestion(QuestionModel(
      caseId: case3Id,
      question: 'ما هو نوع برمجية الفدية المستخدمة؟',
      correctAnswer: 'Ransomware',
      explanation:
          'البرمجية تقوم بتشفير الملفات وطلب فدية، وهذا هو سلوك Ransomware.',
      options: ['Virus', 'Trojan', 'Ransomware', 'Spyware'],
      points: 20,
    ));

    await _dbService.insertQuestion(QuestionModel(
      caseId: case3Id,
      question: 'كم عدد الملفات التي تم تشفيرها؟',
      correctAnswer: '150',
      explanation: 'السجل يوضح أن 150 ملف تم تشفيرها.',
      options: ['50', '100', '150', '200'],
      points: 10,
    ));

    await _dbService.insertQuestion(QuestionModel(
      caseId: case3Id,
      question: 'ما هو عنوان IP للخادم الذي يتصل به البرنامج؟',
      correctAnswer: '203.0.113.45',
      explanation: 'السجل يوضح اتصالين إلى 203.0.113.45 على المنفذ 443.',
      options: ['192.168.1.1', '203.0.113.45', '10.0.0.1', '172.16.0.1'],
      points: 15,
    ));

    // القضية 4: Trojan Horse
    final case4 = CaseModel(
      title: 'حصان طروادة في النظام',
      description:
          'تم اكتشاف برنامج مشبوه على خادم الشركة يخفي نفسه كتحديث نظام. يجب تحليل السلوك.',
      difficulty: AppConstants.difficultyMedium,
      category: AppConstants.categoryMalware,
      estimatedTime: 20,
      createdAt: DateTime.now(),
    );
    final case4Id = await addCaseIfNotExists(case4);
    if (case4Id == null) return;

    await _dbService.insertEvidence(EvidenceModel(
      caseId: case4Id,
      type: AppConstants.evidenceTypeLog,
      title: 'سجل نشاط حصان طروادة',
      description: 'سجل يوضح نشاط برنامج حصان طروادة',
      assetPath: 'assets/evidence/trojan_log.txt',
      content: '''
[2024-01-18 14:20:00] بدء العملية: system_update.exe
[2024-01-18 14:20:05] إنشاء اتصال شبكي: 198.51.100.42:8080
[2024-01-18 14:20:10] تعديل مفتاح التسجيل: HKEY_LOCAL_MACHINE\\Software
[2024-01-18 14:20:15] إنشاء ملف: C:\\Windows\\Temp\\backdoor.dll
[2024-01-18 14:20:20] إنشاء مهمة مجدولة: "System Maintenance"
[2024-01-18 14:20:25] بدء استخراج البيانات
      ''',
      orderIndex: 1,
    ));

    await _dbService.insertQuestion(QuestionModel(
      caseId: case4Id,
      question: 'ما هو نوع البرنامج الخبيث في هذه القضية؟',
      correctAnswer: 'Trojan Horse',
      explanation:
          'البرنامج يخفي نفسه كتحديث نظام لكنه يقوم بأنشطة خبيثة، وهذا سلوك Trojan Horse.',
      options: ['Trojan Horse', 'Virus', 'Worm', 'Rootkit'],
      points: 20,
    ));

    await _dbService.insertQuestion(QuestionModel(
      caseId: case4Id,
      question: 'ما هو اسم الملف الذي تم إنشاؤه في مجلد Temp؟',
      correctAnswer: 'backdoor.dll',
      explanation: 'السجل يوضح إنشاء ملف backdoor.dll في C:\\Windows\\Temp',
      options: ['backdoor.dll', 'system.dll', 'update.exe', 'maintenance.dll'],
      points: 15,
    ));

    await _dbService.insertQuestion(QuestionModel(
      caseId: case4Id,
      question: 'ما هو عنوان IP الذي يتصل به البرنامج؟',
      correctAnswer: '198.51.100.42',
      explanation: 'السجل يوضح إنشاء اتصال إلى 198.51.100.42 على المنفذ 8080.',
      options: ['198.51.100.42', '192.168.1.1', '10.0.0.1', '172.16.0.1'],
      points: 15,
    ));

    // القضية 5: Spyware
    final case5 = CaseModel(
      title: 'برمجية تجسس على الموظفين',
      description:
          'تم اكتشاف برمجية تجسس على أجهزة الموظفين. يجب تحليل الأدلة لتحديد ما تم تسريبه.',
      difficulty: AppConstants.difficultyMedium,
      category: AppConstants.categoryMalware,
      estimatedTime: 25,
      createdAt: DateTime.now(),
    );
    final case5Id = await addCaseIfNotExists(case5);
    if (case5Id == null) return;

    await _dbService.insertEvidence(EvidenceModel(
      caseId: case5Id,
      type: AppConstants.evidenceTypeLog,
      title: 'سجل نشاط برمجية التجسس',
      description: 'سجل يوضح نشاط برمجية التجسس',
      assetPath: 'assets/evidence/spyware_log.txt',
      content: '''
[2024-01-22 09:00:00] تفعيل مسجل لوحة المفاتيح
[2024-01-22 09:05:00] التقاط لقطة شاشة: user_desktop.png
[2024-01-22 09:10:00] الوصول إلى سجل المتصفح
[2024-01-22 09:15:00] التقاط بيانات اعتماد البريد الإلكتروني
[2024-01-22 09:20:00] إرسال البيانات إلى: 203.0.113.78:4444
[2024-01-22 09:25:00] التقاط بيانات الحافظة
      ''',
      orderIndex: 1,
    ));

    await _dbService.insertQuestion(QuestionModel(
      caseId: case5Id,
      question: 'ما هو نوع برمجية التجسس المستخدمة؟',
      correctAnswer: 'Spyware',
      explanation:
          'البرمجية تقوم بجمع معلومات حساسة (كلمات المرور، لقطات الشاشة)، وهذا سلوك Spyware.',
      options: ['Spyware', 'Adware', 'Ransomware', 'Trojan'],
      points: 20,
    ));

    await _dbService.insertQuestion(QuestionModel(
      caseId: case5Id,
      question: 'ما هي أنواع البيانات التي تم تسريبها؟',
      correctAnswer: 'جميع ما ذكر',
      explanation:
          'السجل يوضح تسريب كلمات المرور، لقطات الشاشة، سجل المتصفح، وبيانات الحافظة.',
      options: ['كلمات المرور فقط', 'لقطات الشاشة فقط', 'جميع ما ذكر', 'سجل المتصفح فقط'],
      points: 15,
    ));

    await _dbService.insertQuestion(QuestionModel(
      caseId: case5Id,
      question: 'ما هو عنوان IP الذي يتم إرسال البيانات إليه؟',
      correctAnswer: '203.0.113.78',
      explanation: 'السجل يوضح إرسال البيانات إلى 203.0.113.78 على المنفذ 4444.',
      options: ['203.0.113.78', '192.168.1.1', '10.0.0.1', '172.16.0.1'],
      points: 15,
    ));

    // القضية 6: Phishing Attack
    final case6 = CaseModel(
      title: 'هجوم التصيد الاحتيالي',
      description:
          'تم اكتشاف محاولة تصيد احتيالي على موظفي الشركة. يجب تحليل البريد الإلكتروني والروابط.',
      difficulty: AppConstants.difficultyEasy,
      category: AppConstants.categoryFraud,
      estimatedTime: 15,
      createdAt: DateTime.now(),
    );
    final case6Id = await addCaseIfNotExists(case6);
    if (case6Id == null) return;

    await _dbService.insertEvidence(EvidenceModel(
      caseId: case6Id,
      type: AppConstants.evidenceTypeText,
      title: 'البريد الإلكتروني المشبوه',
      description: 'بريد إلكتروني مشبوه تم استلامه',
      assetPath: 'assets/evidence/phishing_email.txt',
      content: '''
من: security@bank-example.com
إلى: employee@company.com
الموضوع: عاجل: تحقق من حسابك

عزيزي العميل،

لقد اكتشفنا نشاطاً مشبوهاً على حسابك.
يرجى التحقق من حسابك بالنقر على الرابط أدناه:

http://bank-example-security.xyz/verify

سينتهي صلاحية هذا الرابط خلال 24 ساعة.

مع أطيب التحيات،
فريق الأمان
      ''',
      orderIndex: 1,
    ));

    await _dbService.insertQuestion(QuestionModel(
      caseId: case6Id,
      question: 'ما هو نوع الهجوم في هذه القضية؟',
      correctAnswer: 'Phishing',
      explanation:
          'هذا هجوم تصيد احتيالي حيث يحاول المهاجم الحصول على بيانات حساسة عبر رابط مزيف.',
      options: ['Phishing', 'Malware', 'DDoS', 'SQL Injection'],
      points: 15,
    ));

    await _dbService.insertQuestion(QuestionModel(
      caseId: case6Id,
      question: 'ما هي العلامة التي تشير إلى أن هذا بريد تصيد؟',
      correctAnswer: 'الرابط مختلف عن اسم البنك',
      explanation:
          'الرابط bank-example-security.xyz مختلف عن اسم البنك الحقيقي، مما يشير إلى أنه موقع مزيف.',
      options: [
        'الرابط مختلف عن اسم البنك',
        'وجود كلمة "عاجل"',
        'طلب التحقق',
        'لا توجد علامات'
      ],
      points: 20,
    ));

    await _dbService.insertQuestion(QuestionModel(
      caseId: case6Id,
      question: 'ما هو اسم النطاق في الرابط المشبوه؟',
      correctAnswer: 'bank-example-security.xyz',
      explanation: 'الرابط يحتوي على النطاق bank-example-security.xyz وهو مختلف عن النطاق الحقيقي للبنك.',
      options: [
        'bank-example-security.xyz',
        'bank-example.com',
        'security-bank.com',
        'bank-verify.com'
      ],
      points: 15,
    ));

    // القضية 7: SQL Injection
    final case7 = CaseModel(
      title: 'هجوم SQL Injection',
      description:
          'تم اكتشاف محاولة اختراق قاعدة البيانات عبر هجوم SQL Injection. يجب تحليل الطلبات المشبوهة.',
      difficulty: AppConstants.difficultyHard,
      category: AppConstants.categoryHacking,
      estimatedTime: 30,
      createdAt: DateTime.now(),
    );
    final case7Id = await addCaseIfNotExists(case7);
    if (case7Id == null) return;

    await _dbService.insertEvidence(EvidenceModel(
      caseId: case7Id,
      type: AppConstants.evidenceTypeLog,
      title: 'سجل طلبات قاعدة البيانات',
      description: 'سجل يوضح طلبات SQL مشبوهة',
      assetPath: 'assets/evidence/sql_injection_log.txt',
      content: '''
[2024-01-28 11:30:00] GET /login?user=admin' OR '1'='1
[2024-01-28 11:30:05] استعلام SQL: SELECT * FROM users WHERE username='admin' OR '1'='1'
[2024-01-28 11:30:10] GET /search?q=test' UNION SELECT * FROM passwords--
[2024-01-28 11:30:15] استعلام SQL: SELECT * FROM products WHERE name='test' UNION SELECT * FROM passwords--
[2024-01-28 11:30:20] GET /admin?id=1; DROP TABLE users;--
      ''',
      orderIndex: 1,
    ));

    await _dbService.insertQuestion(QuestionModel(
      caseId: case7Id,
      question: 'ما هو نوع الهجوم المستخدم في هذه القضية؟',
      correctAnswer: 'SQL Injection',
      explanation:
          'المهاجم يحقن كود SQL خبيث في الطلبات لمحاولة الوصول غير المصرح به لقاعدة البيانات.',
      options: ['SQL Injection', 'XSS', 'CSRF', 'Brute Force'],
      points: 20,
    ));

    await _dbService.insertQuestion(QuestionModel(
      caseId: case7Id,
      question: 'ما هو الهدف من الطلب الثاني في السجل؟',
      correctAnswer: 'استخراج كلمات المرور',
      explanation:
          'الطلب يستخدم UNION SELECT لمحاولة استخراج بيانات من جدول passwords.',
      options: [
        'تسجيل الدخول',
        'استخراج كلمات المرور',
        'حذف الجداول',
        'تعديل البيانات'
      ],
      points: 25,
    ));

    await _dbService.insertQuestion(QuestionModel(
      caseId: case7Id,
      question: 'ما هو الكود الخبيث المستخدم في الطلب الأول؟',
      correctAnswer: "admin' OR '1'='1",
      explanation: 'الكود الخبيث admin\' OR \'1\'=\'1 يحاول تجاوز التحقق من الهوية.',
      options: [
        "admin' OR '1'='1",
        "admin' AND '1'='1",
        "admin' UNION SELECT",
        "admin' DROP TABLE"
      ],
      points: 20,
    ));

    // القضية 8: DDoS Attack
    final case8 = CaseModel(
      title: 'هجوم DDoS على الخادم',
      description:
          'تم اكتشاف هجوم DDoS على خادم الشركة. يجب تحليل حركة المرور لتحديد مصدر الهجوم.',
      difficulty: AppConstants.difficultyMedium,
      category: AppConstants.categoryNetwork,
      estimatedTime: 20,
      createdAt: DateTime.now(),
    );
    final case8Id = await addCaseIfNotExists(case8);
    if (case8Id == null) return;

    await _dbService.insertEvidence(EvidenceModel(
      caseId: case8Id,
      type: AppConstants.evidenceTypeLog,
      title: 'سجل حركة المرور',
      description: 'سجل يوضح حركة مرور غير طبيعية',
      assetPath: 'assets/evidence/ddos_log.txt',
      content: '''
[2024-02-01 10:00:00] اتصال من 192.168.1.50 - طبيعي
[2024-02-01 10:00:05] 1000 اتصال من 203.0.113.10
[2024-02-01 10:00:10] 2000 اتصال من 198.51.100.20
[2024-02-01 10:00:15] 5000 اتصال من 192.0.2.30
[2024-02-01 10:00:20] وقت استجابة الخادم: 5000ms (الطبيعي: 50ms)
[2024-02-01 10:00:25] الخادم غير متاح - خطأ 503
      ''',
      orderIndex: 1,
    ));

    await _dbService.insertQuestion(QuestionModel(
      caseId: case8Id,
      question: 'ما هو نوع الهجوم المستخدم في هذه القضية؟',
      correctAnswer: 'DDoS',
      explanation:
          'هجوم DDoS حيث يتم إرسال عدد كبير من الطلبات لإغراق الخادم وجعله غير متاح.',
      options: ['DDoS', 'Phishing', 'Malware', 'SQL Injection'],
      points: 15,
    ));

    await _dbService.insertQuestion(QuestionModel(
      caseId: case8Id,
      question: 'ما هو عدد الاتصالات الإجمالية من IP 192.0.2.30؟',
      correctAnswer: '5000',
      explanation: 'السجل يوضح 5000 اتصال من IP 192.0.2.30.',
      options: ['1000', '2000', '5000', '10000'],
      points: 10,
    ));

    await _dbService.insertQuestion(QuestionModel(
      caseId: case8Id,
      question: 'ما هو وقت استجابة الخادم أثناء الهجوم؟',
      correctAnswer: '5000ms',
      explanation: 'السجل يوضح أن وقت الاستجابة أصبح 5000ms بدلاً من 50ms الطبيعي.',
      options: ['50ms', '500ms', '5000ms', '50000ms'],
      points: 15,
    ));

    // القضية 9: Rootkit
    final case9 = CaseModel(
      title: 'Rootkit مخفي في النظام',
      description:
          'تم اكتشاف rootkit مخفي في النظام. يجب استخدام أدوات متقدمة للكشف عنه.',
      difficulty: AppConstants.difficultyHard,
      category: AppConstants.categoryMalware,
      estimatedTime: 35,
      createdAt: DateTime.now(),
    );
    final case9Id = await addCaseIfNotExists(case9);
    if (case9Id == null) return;

    await _dbService.insertEvidence(EvidenceModel(
      caseId: case9Id,
      type: AppConstants.evidenceTypeLog,
      title: 'تقرير فحص النظام',
      description: 'تقرير من أداة فحص Rootkit',
      assetPath: 'assets/evidence/rootkit_log.txt',
      content: '''
[2024-02-05 15:00:00] بدء فحص النظام
[2024-02-05 15:05:00] اكتشاف عملية مخفية: PID 1234
[2024-02-05 15:10:00] تعديل وحدة النواة: /lib/modules/kernel_hook.ko
[2024-02-05 15:15:00] اختطاف جدول استدعاءات النظام
[2024-02-05 15:20:00] ملف مخفي: /usr/bin/backdoor
[2024-02-05 15:25:00] باب خلفي شبكي نشط على المنفذ 31337
      ''',
      orderIndex: 1,
    ));

    await _dbService.insertQuestion(QuestionModel(
      caseId: case9Id,
      question: 'ما هو نوع البرمجية الخبيثة المخفية في هذه القضية؟',
      correctAnswer: 'Rootkit',
      explanation:
          'Rootkit هو برنامج خبيث يخفي نفسه في مستوى النظام الأساسي (kernel level).',
      options: ['Rootkit', 'Trojan', 'Virus', 'Worm'],
      points: 25,
    ));

    await _dbService.insertQuestion(QuestionModel(
      caseId: case9Id,
      question: 'ما هو المنفذ المستخدم للباب الخلفي؟',
      correctAnswer: '31337',
      explanation: 'السجل يوضح أن الباب الخلفي نشط على المنفذ 31337.',
      options: ['8080', '443', '31337', '22'],
      points: 15,
    ));

    await _dbService.insertQuestion(QuestionModel(
      caseId: case9Id,
      question: 'ما هو معرف العملية (PID) للعملية المخفية؟',
      correctAnswer: '1234',
      explanation: 'السجل يوضح اكتشاف عملية مخفية برقم PID 1234.',
      options: ['1234', '5678', '9999', '1000'],
      points: 15,
    ));

    // القضية 10: Worm Attack
    final case10 = CaseModel(
      title: 'دودة إلكترونية تنتشر في الشبكة',
      description:
          'تم اكتشاف دودة إلكترونية تنتشر تلقائياً في شبكة الشركة. يجب تحليل آلية الانتشار.',
      difficulty: AppConstants.difficultyHard,
      category: AppConstants.categoryMalware,
      estimatedTime: 30,
      createdAt: DateTime.now(),
    );
    final case10Id = await addCaseIfNotExists(case10);
    if (case10Id == null) return;

    await _dbService.insertEvidence(EvidenceModel(
      caseId: case10Id,
      type: AppConstants.evidenceTypeLog,
      title: 'سجل انتشار الدودة',
      description: 'سجل يوضح كيفية انتشار الدودة',
      assetPath: 'assets/evidence/worm_log.txt',
      content: '''
[2024-02-10 08:00:00] الإصابة الأولية: Server-01
[2024-02-10 08:05:00] فحص الشبكة للبحث عن الثغرات
[2024-02-10 08:10:00] إصابة: Server-02 (ثغرة SMB)
[2024-02-10 08:15:00] إصابة: Server-03 (ثغرة RDP)
[2024-02-10 08:20:00] إصابة: Workstation-01 (مرفق بريد إلكتروني)
[2024-02-10 08:25:00] إجمالي الأجهزة المصابة: 15 جهاز
      ''',
      orderIndex: 1,
    ));

    await _dbService.insertQuestion(QuestionModel(
      caseId: case10Id,
      question: 'ما هو نوع البرمجية الخبيثة التي تنتشر تلقائياً؟',
      correctAnswer: 'Worm',
      explanation:
          'الدودة (Worm) تنتشر تلقائياً عبر الشبكة دون الحاجة لتدخل المستخدم.',
      options: ['Worm', 'Virus', 'Trojan', 'Spyware'],
      points: 20,
    ));

    await _dbService.insertQuestion(QuestionModel(
      caseId: case10Id,
      question: 'كم عدد الأجهزة التي تم إصابتها بالدودة؟',
      correctAnswer: '15',
      explanation: 'السجل يوضح أن 15 جهاز تم إصابتها بالدودة.',
      options: ['5', '10', '15', '20'],
      points: 10,
    ));

    await _dbService.insertQuestion(QuestionModel(
      caseId: case10Id,
      question: 'ما هي الثغرة التي استغلها البرنامج لإصابة Server-02؟',
      correctAnswer: 'ثغرة SMB',
      explanation: 'السجل يوضح أن Server-02 تم إصابته عبر ثغرة SMB.',
      options: ['ثغرة SMB', 'ثغرة RDP', 'مرفق بريد إلكتروني', 'ثغرة HTTP'],
      points: 20,
    ));
  }
}
