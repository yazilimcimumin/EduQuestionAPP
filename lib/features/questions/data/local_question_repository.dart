import 'package:sqflite/sqflite.dart';
import '../../../core/database/app_database.dart';
import '../domain/question_entity.dart';
import '../domain/question_repository.dart';

class LocalQuestionRepository implements QuestionRepository {
  LocalQuestionRepository(this._database);
  final AppDatabase _database;

  @override
  Future<void> addQuestion(QuestionEntity question) async {
    final db = await _database.database;
    await db.insert('questions', question.toMap(),
        conflictAlgorithm: ConflictAlgorithm.abort);
  }

  @override
  Future<List<QuestionEntity>> getQuestions() async {
    final db = await _database.database;
    final rows = await db.query('questions', orderBy: 'created_at DESC');
    return rows.map(QuestionEntity.fromMap).toList();
  }

  @override
  Future<List<QuestionEntity>> getDueQuestions() async {
    final db = await _database.database;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day, 23, 59, 59);
    final rows = await db.query(
      'questions',
      where: 'next_review_date <= ? AND is_mastered = 0',
      whereArgs: [today.toIso8601String()],
      orderBy: 'next_review_date ASC',
    );
    return rows.map(QuestionEntity.fromMap).toList();
  }

  @override
  Future<void> recordReview(
    QuestionEntity question, {
    required bool success,
  }) async {
    final db = await _database.database;
    final reviewedAt = DateTime.now();
    final stage = success
        ? question.reviewStage.clamp(1, 3) + 1
        : 1;
    final mastered = success && question.reviewStage >= 3;
    final daysUntilNext = switch (question.reviewStage) {
      1 => 7,
      2 => 21,
      _ => 3,
    };
    final nextDate = DateTime(
      reviewedAt.year,
      reviewedAt.month,
      reviewedAt.day,
    ).add(Duration(days: daysUntilNext));

    await db.transaction((txn) async {
      await txn.update(
        'questions',
        {
          'review_stage': mastered ? 4 : stage,
          'is_mastered': mastered ? 1 : 0,
          'next_review_date': nextDate.toIso8601String(),
        },
        where: 'id = ?',
        whereArgs: [question.id],
      );
      await txn.insert('review_logs', {
        'question_id': question.id,
        'reviewed_at': reviewedAt.toIso8601String(),
        'was_successful': success ? 1 : 0,
        'stage_completed': mastered ? 4 : stage,
      });
    });
  }
}
