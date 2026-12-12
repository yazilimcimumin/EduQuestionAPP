import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:yks_hata_avcisi/app.dart';
import 'package:yks_hata_avcisi/core/providers/providers.dart';
import 'package:yks_hata_avcisi/features/questions/domain/question_entity.dart';
import 'package:yks_hata_avcisi/features/questions/domain/question_repository.dart';

class _MemoryQuestionRepository implements QuestionRepository {
  @override
  Future<void> addQuestion(QuestionEntity question) async {}

  @override
  Future<List<QuestionEntity>> getQuestions() async => [];

  @override
  Future<List<QuestionEntity>> getDueQuestions() async => [];

  @override
  Future<void> recordReview(
    QuestionEntity question, {
    required bool success,
  }) async {}
}

void main() {
  testWidgets('application home renders with an empty local repository',
      (tester) async {
    await initializeDateFormatting('tr_TR');
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          questionRepositoryProvider
              .overrideWithValue(_MemoryQuestionRepository()),
        ],
        child: const YksHataAvcisiApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('YKS Hata Avcısı'), findsOneWidget);
    expect(find.text('Bugünlük tekrarın tamam!'), findsOneWidget);
  });
}
