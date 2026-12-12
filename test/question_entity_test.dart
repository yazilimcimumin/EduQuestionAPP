import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:yks_hata_avcisi/features/ai_variant/domain/ai_question_service.dart';
import 'package:yks_hata_avcisi/features/questions/domain/question_entity.dart';

void main() {
  final question = QuestionEntity(
    id: 'question-1',
    examType: 'TYT',
    subject: 'Matematik',
    topic: 'Problemler',
    errorReason: 'İşlem Hatası',
    difficulty: 3,
    imagePath: null,
    solutionNote: 'İşaret kontrolü yap.',
    createdAt: DateTime.utc(2026, 12, 12),
    nextReviewDate: DateTime.utc(2026, 12, 15),
    reviewStage: 1,
    isMastered: false,
  );

  test('question fields survive SQLite map serialization', () {
    final restored = QuestionEntity.fromMap(question.toMap());

    expect(restored.toMap(), question.toMap());
  });

  test('mock similar-question response is valid JSON', () async {
    final response =
        await MockAiQuestionService().generateSimilarQuestion(question);
    final decoded = jsonDecode(response) as Map<String, dynamic>;

    expect(decoded['status'], 'mock');
    expect(decoded['subject'], question.subject);
    expect(decoded['topic'], question.topic);
  });
}
