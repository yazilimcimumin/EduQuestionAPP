import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../database/app_database.dart';
import '../../features/questions/data/local_question_repository.dart';
import '../../features/questions/domain/question_entity.dart';
import '../../features/questions/domain/question_repository.dart';

final questionRepositoryProvider = Provider<QuestionRepository>(
  (ref) => LocalQuestionRepository(AppDatabase.instance),
);

final questionsProvider = FutureProvider<List<QuestionEntity>>(
  (ref) => ref.watch(questionRepositoryProvider).getQuestions(),
);

final dueQuestionsProvider = FutureProvider<List<QuestionEntity>>(
  (ref) => ref.watch(questionRepositoryProvider).getDueQuestions(),
);

final questionRefreshProvider = Provider<void Function()>((ref) {
  return () {
    ref.invalidate(questionsProvider);
    ref.invalidate(dueQuestionsProvider);
  };
});
