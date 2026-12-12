import 'dart:convert';

import '../../questions/domain/question_entity.dart';

abstract interface class AiQuestionService {
  Future<String> generateSimilarQuestion(QuestionEntity sourceQuestion);
}

class MockAiQuestionService implements AiQuestionService {
  @override
  Future<String> generateSimilarQuestion(QuestionEntity sourceQuestion) async {
    return jsonEncode({
      'status': 'mock',
      'message': 'Benzer soru üretimi yakında.',
      'subject': sourceQuestion.subject,
      'topic': sourceQuestion.topic,
    });
  }
}
