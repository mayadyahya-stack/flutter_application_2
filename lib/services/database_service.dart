import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/user_model.dart';
import '../models/case_model.dart';
import '../models/evidence_model.dart';
import '../models/question_model.dart';
import '../models/progress_model.dart';
import '../models/decision_model.dart';

/// خدمة قاعدة البيانات المحلية
/// Local Database Service using Sqflite
class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'forensics_trainer.db');
    return await openDatabase(
      path,
      version: 2,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // جدول المستخدمين
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT UNIQUE NOT NULL,
        password_hash TEXT NOT NULL,
        profile_image_path TEXT,
        created_at TEXT NOT NULL
      )
    ''');

    // جدول القضايا
    await db.execute('''
      CREATE TABLE cases (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        difficulty TEXT NOT NULL,
        category TEXT NOT NULL,
        estimated_time INTEGER NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    // جدول الأدلة
    await db.execute('''
      CREATE TABLE evidence (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        case_id INTEGER NOT NULL,
        type TEXT NOT NULL,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        asset_path TEXT NOT NULL,
        content TEXT,
        order_index INTEGER NOT NULL,
        FOREIGN KEY (case_id) REFERENCES cases (id) ON DELETE CASCADE
      )
    ''');

    // جدول الأسئلة
    await db.execute('''
      CREATE TABLE questions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        case_id INTEGER NOT NULL,
        question TEXT NOT NULL,
        correct_answer TEXT NOT NULL,
        explanation TEXT NOT NULL,
        options TEXT NOT NULL,
        points INTEGER NOT NULL,
        FOREIGN KEY (case_id) REFERENCES cases (id) ON DELETE CASCADE
      )
    ''');

    // جدول التقدم
    await db.execute('''
      CREATE TABLE progress (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        case_id INTEGER NOT NULL,
        is_completed INTEGER NOT NULL DEFAULT 0,
        score INTEGER NOT NULL DEFAULT 0,
        total_score INTEGER NOT NULL DEFAULT 0,
        started_at TEXT,
        completed_at TEXT,
        answers TEXT NOT NULL DEFAULT '{}',
        FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE,
        FOREIGN KEY (case_id) REFERENCES cases (id) ON DELETE CASCADE,
        UNIQUE(user_id, case_id)
      )
    ''');

    // جدول القرارات
    await db.execute('''
      CREATE TABLE decisions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        case_id INTEGER NOT NULL,
        question_id INTEGER NOT NULL,
        user_answer TEXT NOT NULL,
        is_correct INTEGER NOT NULL,
        answered_at TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE,
        FOREIGN KEY (case_id) REFERENCES cases (id) ON DELETE CASCADE,
        FOREIGN KEY (question_id) REFERENCES questions (id) ON DELETE CASCADE
      )
    ''');

    // إنشاء فهارس لتحسين الأداء
    await db.execute('CREATE INDEX idx_evidence_case_id ON evidence(case_id)');
    await db.execute('CREATE INDEX idx_questions_case_id ON questions(case_id)');
    await db.execute('CREATE INDEX idx_progress_user_id ON progress(user_id)');
    await db.execute('CREATE INDEX idx_progress_case_id ON progress(case_id)');
    await db.execute('CREATE INDEX idx_decisions_user_id ON decisions(user_id)');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // إضافة حقل profile_image_path للجدول users
      await db.execute('''
        ALTER TABLE users ADD COLUMN profile_image_path TEXT
      ''');
    }
  }

  // ========== User Operations ==========
  Future<int> insertUser(UserModel user) async {
    final db = await database;
    return await db.insert('users', user.toMap());
  }

  Future<UserModel?> getUserByUsername(String username) async {
    final db = await database;
    final maps = await db.query(
      'users',
      where: 'username = ?',
      whereArgs: [username],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return UserModel.fromMap(maps.first);
  }

  Future<UserModel?> getUserById(int id) async {
    final db = await database;
    final maps = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return UserModel.fromMap(maps.first);
  }

  Future<int> updateUser(UserModel user) async {
    final db = await database;
    return await db.update(
      'users',
      user.toMap(),
      where: 'id = ?',
      whereArgs: [user.id],
    );
  }

  // ========== Case Operations ==========
  Future<int> insertCase(CaseModel caseModel) async {
    final db = await database;
    return await db.insert('cases', caseModel.toMap());
  }

  Future<List<CaseModel>> getAllCases() async {
    final db = await database;
    final maps = await db.query('cases', orderBy: 'created_at DESC');
    return maps.map((map) => CaseModel.fromMap(map)).toList();
  }

  Future<CaseModel?> getCaseById(int id) async {
    final db = await database;
    final maps = await db.query(
      'cases',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return CaseModel.fromMap(maps.first);
  }

  // ========== Evidence Operations ==========
  Future<int> insertEvidence(EvidenceModel evidence) async {
    final db = await database;
    return await db.insert('evidence', evidence.toMap());
  }

  Future<List<EvidenceModel>> getEvidenceByCaseId(int caseId) async {
    final db = await database;
    final maps = await db.query(
      'evidence',
      where: 'case_id = ?',
      whereArgs: [caseId],
      orderBy: 'order_index ASC',
    );
    return maps.map((map) => EvidenceModel.fromMap(map)).toList();
  }

  // ========== Question Operations ==========
  Future<int> insertQuestion(QuestionModel question) async {
    final db = await database;
    return await db.insert('questions', question.toMap());
  }

  Future<List<QuestionModel>> getQuestionsByCaseId(int caseId) async {
    final db = await database;
    final maps = await db.query(
      'questions',
      where: 'case_id = ?',
      whereArgs: [caseId],
    );
    return maps.map((map) => QuestionModel.fromMap(map)).toList();
  }

  // ========== Progress Operations ==========
  Future<int> insertProgress(ProgressModel progress) async {
    final db = await database;
    return await db.insert('progress', progress.toMap());
  }

  Future<ProgressModel?> getProgress(int userId, int caseId) async {
    final db = await database;
    final maps = await db.query(
      'progress',
      where: 'user_id = ? AND case_id = ?',
      whereArgs: [userId, caseId],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return ProgressModel.fromMap(maps.first);
  }

  Future<int> updateProgress(ProgressModel progress) async {
    final db = await database;
    return await db.update(
      'progress',
      progress.toMap(),
      where: 'id = ?',
      whereArgs: [progress.id],
    );
  }

  Future<List<ProgressModel>> getUserProgress(int userId) async {
    final db = await database;
    final maps = await db.query(
      'progress',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'completed_at DESC, started_at DESC',
    );
    return maps.map((map) => ProgressModel.fromMap(map)).toList();
  }

  // ========== Decision Operations ==========
  Future<int> insertDecision(DecisionModel decision) async {
    final db = await database;
    return await db.insert('decisions', decision.toMap());
  }

  Future<List<DecisionModel>> getDecisionsByProgress(int userId, int caseId) async {
    final db = await database;
    final maps = await db.query(
      'decisions',
      where: 'user_id = ? AND case_id = ?',
      whereArgs: [userId, caseId],
      orderBy: 'answered_at ASC',
    );
    return maps.map((map) => DecisionModel.fromMap(map)).toList();
  }

  // ========== Statistics ==========
  Future<Map<String, dynamic>> getUserStatistics(int userId) async {
    final db = await database;
    
    // إجمالي القضايا المكتملة
    final completed = await db.rawQuery('''
      SELECT COUNT(*) as count FROM progress 
      WHERE user_id = ? AND is_completed = 1
    ''', [userId]);
    
    // إجمالي النقاط
    final totalScore = await db.rawQuery('''
      SELECT SUM(score) as total FROM progress 
      WHERE user_id = ?
    ''', [userId]);
    
    // متوسط النقاط
    final avgScore = await db.rawQuery('''
      SELECT AVG(score * 100.0 / total_score) as avg FROM progress 
      WHERE user_id = ? AND total_score > 0
    ''', [userId]);

    return {
      'completed_cases': completed.first['count'] as int? ?? 0,
      'total_score': totalScore.first['total'] as int? ?? 0,
      'average_percentage': avgScore.first['avg'] as double? ?? 0.0,
    };
  }

  // إغلاق قاعدة البيانات
  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}
