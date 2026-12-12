import 'question_entity.dart';

abstract interface class QuestionRepository {
  Future<void> addQuestion(QuestionEntity question);
  Future<List<QuestionEntity>> getQuestions();
  Future<List<QuestionEntity>> getDueQuestions();
  Future<void> recordReview(QuestionEntity question, {required bool success});
}
