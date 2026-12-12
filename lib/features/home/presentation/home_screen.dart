import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/notifications/reminder_service.dart';
import '../../../core/providers/providers.dart';
import '../../../core/providers/theme_provider.dart';
import '../../questions/domain/question_entity.dart';
import '../../questions/presentation/review_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final due = ref.watch(dueQuestionsProvider);
    final all = ref.watch(questionsProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('YKS Hata Avcısı'),
        actions: [
          IconButton(
            tooltip: 'Günlük tekrar hatırlatıcısı',
            onPressed: () async {
              try {
                await ReminderService.scheduleDailyReminder();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Her gün 20.00 için hatırlatıcı kuruldu.')),
                  );
                }
              } catch (error) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Hatırlatıcı kurulamadı: $error')),
                  );
                }
              }
            },
            icon: const Icon(Icons.notifications_active_outlined),
          ),
          IconButton(
            tooltip: 'Açık/koyu tema',
            onPressed: () {
              final brightness = Theme.of(context).brightness;
              ref.read(themeModeProvider.notifier).state =
                  brightness == Brightness.dark ? ThemeMode.light : ThemeMode.dark;
            },
            icon: const Icon(Icons.brightness_6_outlined),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(dueQuestionsProvider);
          ref.invalidate(questionsProvider);
          await ref.read(dueQuestionsProvider.future);
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 100),
          children: [
            Text(
              'Netlerini yükselten küçük tekrarlar.',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 18),
            all.when(
              data: (questions) {
                final mastered = questions.where((item) => item.isMastered).length;
                return due.when(
                  data: (items) => Row(
                    children: [
                      Expanded(
                        child: _SummaryCard(
                          label: 'Bugün tekrar',
                          value: '${items.length}',
                          icon: Icons.replay_rounded,
                          color: const Color(0xFF53D2AF),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _SummaryCard(
                          label: 'Hata kaydı',
                          value: '${questions.length}',
                          icon: Icons.track_changes_rounded,
                          color: const Color(0xFFFFB45C),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _SummaryCard(
                          label: 'Ustalaşılan',
                          value: '$mastered',
                          icon: Icons.workspace_premium_outlined,
                          color: const Color(0xFF7C9CFF),
                        ),
                      ),
                    ],
                  ),
                  loading: () => const Center(child: LinearProgressIndicator()),
                  error: (error, _) => _LoadError(message: '$error'),
                );
              },
              loading: () => const Center(child: LinearProgressIndicator()),
              error: (error, _) => _LoadError(message: '$error'),
            ),
            const SizedBox(height: 28),
            Row(
              children: [
                Expanded(
                  child: Text('Bugün tekrar zamanı gelenler',
                      style: Theme.of(context).textTheme.titleLarge),
                ),
                due.maybeWhen(
                  data: (items) => _DueCounter(count: items.length),
                  orElse: () => const SizedBox.shrink(),
                ),
              ],
            ),
            const SizedBox(height: 12),
            due.when(
              data: (items) => items.isEmpty
                  ? const _EmptyDueCard()
                  : Column(
                      children: items
                          .map((question) => _QuestionTile(question: question))
                          .toList(),
                    ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => _LoadError(message: '$error'),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 12),
            Text(value, style: Theme.of(context).textTheme.headlineSmall),
            Text(label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelSmall),
          ],
        ),
      ),
    );
  }
}

class _QuestionTile extends StatelessWidget {
  const _QuestionTile({required this.question});
  final QuestionEntity question;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => ReviewScreen(question: question),
          ),
        ),
        leading: CircleAvatar(
          backgroundColor: Theme.of(context).colorScheme.primaryContainer,
          child: Text('${question.reviewStage}'),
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

class _DueCounter extends StatelessWidget {
  const _DueCounter({required this.count});
  final int count;

  @override
  Widget build(BuildContext context) => Chip(
        visualDensity: VisualDensity.compact,
        label: Text('$count'),
        avatar: const Icon(Icons.today_outlined, size: 16),
      );
}

class _EmptyDueCard extends StatelessWidget {
  const _EmptyDueCard();

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Icon(Icons.celebration_outlined, size: 34),
              const SizedBox(height: 8),
              Text('Bugünlük tekrarın tamam!',
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 4),
              const Text('Yeni hata kaydı ekleyerek öğrenmeye devam et.'),
            ],
          ),
        ),
      );
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text('Veriler yüklenemedi: $message'),
        ),
      );
}
