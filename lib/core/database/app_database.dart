import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

class AppDatabase {
  AppDatabase._();
  static final AppDatabase instance = AppDatabase._();
  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    final directory = await getApplicationDocumentsDirectory();
    _database = await openDatabase(
      p.join(directory.path, 'yks_hata_avcisi.db'),
      version: 1,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE questions (
            id TEXT PRIMARY KEY,
            exam_type TEXT NOT NULL CHECK(exam_type IN ('TYT', 'AYT')),
            subject TEXT NOT NULL,
            topic TEXT NOT NULL,
            error_reason TEXT NOT NULL,
            difficulty INTEGER NOT NULL CHECK(difficulty BETWEEN 1 AND 5),
            image_path TEXT,
            solution_note TEXT NOT NULL DEFAULT '',
            created_at TEXT NOT NULL,
            next_review_date TEXT NOT NULL,
            review_stage INTEGER NOT NULL DEFAULT 0 CHECK(review_stage BETWEEN 0 AND 4),
            is_mastered INTEGER NOT NULL DEFAULT 0 CHECK(is_mastered IN (0, 1)),
            ai_generated_variant_json TEXT
          )
        ''');
        await db.execute('''
          CREATE TABLE review_logs (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            question_id TEXT NOT NULL,
            reviewed_at TEXT NOT NULL,
            was_successful INTEGER NOT NULL CHECK(was_successful IN (0, 1)),
            stage_completed INTEGER NOT NULL,
            FOREIGN KEY(question_id) REFERENCES questions(id) ON DELETE CASCADE
          )
        ''');
        await db.execute(
          'CREATE INDEX questions_due_idx ON questions(is_mastered, next_review_date)',
        );
        await db.execute(
          'CREATE INDEX review_logs_reviewed_idx ON review_logs(reviewed_at)',
        );
      },
    );
    return _database!;
  }
}
