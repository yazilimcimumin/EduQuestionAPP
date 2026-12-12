import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/providers.dart';
import '../../questions/domain/question_entity.dart';
import '../../questions/presentation/add_question_screen.dart';
import '../../questions/presentation/review_screen.dart';

class ArchiveScreen extends ConsumerStatefulWidget {
  const ArchiveScreen({super.key});

  @override
  ConsumerState<ArchiveScreen> createState() => _ArchiveScreenState();
}

class _ArchiveScreenState extends ConsumerState<ArchiveScreen> {
  final _search = TextEditingController();
  String _exam = 'Tümü';
  String _subject = 'Tüm dersler';
  String _reason = 'Tüm hata sebepleri';
  String _status = 'Tümü';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final result = ref.watch(questionsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Soru arşivi')),
      body: result.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Arşiv yüklenemedi: $error')),
        data: (questions) {
          final subjects = {
            'Tüm dersler',
            ...questions.map((question) => question.subject),
          }.toList();
          final reasons = {
            'Tüm hata sebepleri',
            ...questions.map((question) => question.errorReason),
          }.toList();
          final filtered = questions.where((question) {
            final query = _search.text.trim().toLowerCase();
            return (_exam == 'Tümü' || question.examType == _exam) &&
                (_subject == 'Tüm dersler' || question.subject == _subject) &&
                (_reason == 'Tüm hata sebepleri' ||
                    question.errorReason == _reason) &&
                (_status == 'Tümü' ||
                    (_status == 'Ustalaşılan'
                        ? question.isMastered
                        : !question.isMastered)) &&
                (query.isEmpty ||
                    question.topic.toLowerCase().contains(query) ||
                    question.subject.toLowerCase().contains(query));
          }).toList();
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Column(
                  children: [
                    TextField(
                      controller: _search,
                      onChanged: (_) => setState(() {}),
                      decoration: const InputDecoration(
                        hintText: 'Konu veya ders ara',
                        prefixIcon: Icon(Icons.search),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _FilterDropdown(
                            value: _exam,
                            values: const ['Tümü', 'TYT', 'AYT'],
                            onChanged: (value) => setState(() => _exam = value),
                          ),
                          const SizedBox(width: 8),
                          _FilterDropdown(
                            value: _subject,
                            values: subjects,
                            onChanged: (value) =>
                                setState(() => _subject = value),
                          ),
                          const SizedBox(width: 8),
                          _FilterDropdown(
                            value: _reason,
                            values: reasons,
                            onChanged: (value) => setState(() => _reason = value),
                          ),
                          const SizedBox(width: 8),
                          _FilterDropdown(
                            value: _status,
                            values: const [
                              'Tümü',
                              'Bekleyen',
                              'Ustalaşılan',
                            ],
                            onChanged: (value) => setState(() => _status = value),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 6),
                child: Row(
                  children: [
                    Text('${filtered.length} soru',
                        style: Theme.of(context).textTheme.labelLarge),
                    const Spacer(),
                    TextButton.icon(
                      onPressed: () async {
                        await Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const AddQuestionScreen(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('Ekle'),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: filtered.isEmpty
                    ? const Center(
                        child: Text('Bu filtrelerle eşleşen soru bulunamadı.'),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(14, 0, 14, 18),
                        itemCount: filtered.length,
                        itemBuilder: (context, index) =>
                            _ArchiveTile(question: filtered[index]),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _FilterDropdown extends StatelessWidget {
  const _FilterDropdown({
    required this.value,
    required this.values,
    required this.onChanged,
  });
  final String value;
  final List<String> values;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => DropdownButton<String>(
        value: values.contains(value) ? value : values.first,
        underline: const SizedBox.shrink(),
        borderRadius: BorderRadius.circular(14),
        items: values
            .map((item) => DropdownMenuItem(
                  value: item,
                  child: Text(item, overflow: TextOverflow.ellipsis),
                ))
            .toList(),
        onChanged: (value) {
          if (value != null) onChanged(value);
        },
      );
}

class _ArchiveTile extends StatelessWidget {
  const _ArchiveTile({required this.question});
  final QuestionEntity question;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 9),
      child: ListTile(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => ReviewScreen(question: question),
          ),
        ),
        leading: Icon(
          question.isMastered
              ? Icons.verified_rounded
              : Icons.menu_book_outlined,
          color: question.isMastered
              ? Theme.of(context).colorScheme.primary
              : null,
        ),
        title: Text(question.topic, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text(
          '${question.examType} · ${question.subject} · ${question.errorReason}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}
