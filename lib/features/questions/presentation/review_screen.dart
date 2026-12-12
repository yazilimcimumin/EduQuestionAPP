import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/providers.dart';
import '../../ai_variant/domain/ai_question_service.dart';
import '../domain/question_entity.dart';

class ReviewScreen extends ConsumerStatefulWidget {
  const ReviewScreen({required this.question, super.key});
  final QuestionEntity question;

  @override
  ConsumerState<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends ConsumerState<ReviewScreen> {
  bool _showNote = false;
  bool _saving = false;

  Future<void> _record(bool success) async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      await ref.read(questionRepositoryProvider).recordReview(
            widget.question,
            success: success,
          );
      ref.read(questionRefreshProvider)();
      if (mounted) Navigator.of(context).pop();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Tekrar kaydedilemedi: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final question = widget.question;
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text('${question.subject} · ${question.examType}')),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Text(question.topic,
                      style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: 8),
                  Text('${question.errorReason}  ·  Zorluk ${question.difficulty}/5'),
                  const SizedBox(height: 16),
                  Container(
                    height: 360,
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: question.imagePath != null &&
                            File(question.imagePath!).existsSync()
                        ? InteractiveViewer(
                            minScale: 0.8,
                            maxScale: 5,
                            child: Center(
                              child: Image.file(
                                File(question.imagePath!),
                                fit: BoxFit.contain,
                              ),
                            ),
                          )
                        : const Center(
                            child: Icon(Icons.image_not_supported_outlined,
                                size: 52),
                          ),
                  ),
                  const SizedBox(height: 18),
                  if (!_showNote)
                    OutlinedButton.icon(
                      onPressed: () => setState(() => _showNote = true),
                      icon: const Icon(Icons.visibility_outlined),
                      label: const Text('Çözüm notumu göster'),
                    )
                  else
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          question.solutionNote.isEmpty
                              ? 'Bu soru için çözüm notu eklenmemiş.'
                              : question.solutionNote,
                        ),
                      ),
                    ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final result = await MockAiQuestionService()
                          .generateSimilarQuestion(question);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Yakında · $result')),
                        );
                      }
                    },
                    icon: const Icon(Icons.auto_awesome_outlined),
                    label: const Text('AI benzer soru üret · Yakında'),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _saving ? null : () => _record(false),
                      child: const Text('Yine takıldım'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: _saving ? null : () => _record(true),
                      child: _saving
                          ? const SizedBox.square(
                              dimension: 18,
                              child:
                                  CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Doğru çözdüm'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
