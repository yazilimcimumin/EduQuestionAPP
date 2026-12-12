import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import '../../../core/providers/providers.dart';
import '../domain/question_entity.dart';

const questionSubjects = [
  'Matematik',
  'Geometri',
  'Fizik',
  'Kimya',
  'Biyoloji',
  'Türkçe',
  'Tarih',
  'Coğrafya',
  'Felsefe',
  'Din Kültürü',
];
const errorReasons = [
  'İşlem Hatası',
  'Soruyu Yanlış Okuma',
  'Formül / Bilgi Eksikliği',
  'Süre Yetmedi',
  'Dikkat Dağınıklığı',
];

class AddQuestionScreen extends ConsumerStatefulWidget {
  const AddQuestionScreen({super.key});

  @override
  ConsumerState<AddQuestionScreen> createState() => _AddQuestionScreenState();
}

class _AddQuestionScreenState extends ConsumerState<AddQuestionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _topic = TextEditingController();
  final _note = TextEditingController();
  final _picker = ImagePicker();
  String _examType = 'TYT';
  String _subject = questionSubjects.first;
  String _reason = errorReasons.first;
  int _difficulty = 3;
  String? _imagePath;
  bool _saving = false;

  @override
  void dispose() {
    _topic.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final selected = await _picker.pickImage(
        source: source,
        imageQuality: 82,
        maxWidth: 1800,
      );
      if (selected == null || !mounted) return;
      final savedPath = await _persistImage(selected.path);
      if (mounted) setState(() => _imagePath = savedPath);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Görsel alınamadı: $error')),
        );
      }
    }
  }

  Future<String> _persistImage(String sourcePath) async {
    final directory = await getApplicationDocumentsDirectory();
    final imagesDirectory =
        Directory(p.join(directory.path, 'question_images'));
    await imagesDirectory.create(recursive: true);
    final savedPath = p.join(
      imagesDirectory.path,
      '${DateTime.now().microsecondsSinceEpoch}${p.extension(sourcePath)}',
    );
    await File(sourcePath).copy(savedPath);
    return savedPath;
  }

  Future<void> _cropSelectedImage() async {
    final sourcePath = _imagePath;
    if (sourcePath == null) return;
    try {
      final colors = Theme.of(context).colorScheme;
      final cropped = await ImageCropper().cropImage(
        sourcePath: sourcePath,
        compressQuality: 82,
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: 'Soruyu kırp',
            toolbarColor: colors.surface,
            toolbarWidgetColor: colors.onSurface,
            lockAspectRatio: false,
          ),
          IOSUiSettings(title: 'Soruyu kırp'),
        ],
      );
      if (cropped == null || !mounted) return;
      final savedPath = await _persistImage(cropped.path);
      if (mounted) setState(() => _imagePath = savedPath);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Görsel kırpılamadı: $error')),
        );
      }
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _saving) return;
    setState(() => _saving = true);
    try {
      final now = DateTime.now();
      final question = QuestionEntity(
        id: '${now.microsecondsSinceEpoch}',
        examType: _examType,
        subject: _subject,
        topic: _topic.text.trim(),
        errorReason: _reason,
        difficulty: _difficulty,
        imagePath: _imagePath,
        solutionNote: _note.text.trim(),
        createdAt: now,
        nextReviewDate: DateTime(now.year, now.month, now.day)
            .add(const Duration(days: 3)),
        reviewStage: 1,
        isMastered: false,
      );
      await ref.read(questionRepositoryProvider).addQuestion(question);
      ref.read(questionRefreshProvider)();
      if (mounted) Navigator.of(context).pop();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Soru kaydedilemedi: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Hatalı soru ekle')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _ImagePickerCard(
              imagePath: _imagePath,
              onCamera: () => _pickImage(ImageSource.camera),
              onGallery: () => _pickImage(ImageSource.gallery),
              onCrop: _imagePath == null ? null : _cropSelectedImage,
            ),
            const SizedBox(height: 22),
            Text('Sınav türü', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 10),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'TYT', label: Text('TYT')),
                ButtonSegment(value: 'AYT', label: Text('AYT')),
              ],
              selected: {_examType},
              onSelectionChanged: (value) =>
                  setState(() => _examType = value.first),
            ),
            const SizedBox(height: 20),
            DropdownButtonFormField<String>(
              initialValue: _subject,
              decoration: const InputDecoration(labelText: 'Ders'),
              items: questionSubjects
                  .map((item) =>
                      DropdownMenuItem(value: item, child: Text(item)))
                  .toList(),
              onChanged: (value) => setState(() => _subject = value!),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _topic,
              decoration: const InputDecoration(
                labelText: 'Konu başlığı',
                hintText: 'Örn. Elektrik - Lamba Parlaklığı',
              ),
              validator: (value) =>
                  value == null || value.trim().isEmpty ? 'Konu gerekli' : null,
            ),
            const SizedBox(height: 20),
            Text('Hata sebebi', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: errorReasons.map((reason) {
                final selected = _reason == reason;
                return ChoiceChip(
                  label: Text(reason),
                  selected: selected,
                  selectedColor: colors.primaryContainer,
                  onSelected: (_) => setState(() => _reason = reason),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            Text('Zorluk: $_difficulty / 5'),
            Slider(
              value: _difficulty.toDouble(),
              min: 1,
              max: 5,
              divisions: 4,
              label: '$_difficulty',
              onChanged: (value) =>
                  setState(() => _difficulty = value.round()),
            ),
            TextFormField(
              controller: _note,
              minLines: 3,
              maxLines: 5,
              decoration: const InputDecoration(
                labelText: 'Çözüm notu / Nerede takıldım?',
                hintText: 'Tekrar çözerken hatırlamam gereken kritik ipucu',
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _saving ? null : _save,
              icon: _saving
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save_outlined),
              label: const Text('Kaydet · 3 gün sonra tekrar'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ImagePickerCard extends StatelessWidget {
  const _ImagePickerCard({
    required this.imagePath,
    required this.onCamera,
    required this.onGallery,
    required this.onCrop,
  });
  final String? imagePath;
  final VoidCallback onCamera;
  final VoidCallback onGallery;
  final VoidCallback? onCrop;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          if (imagePath != null)
            Image.file(
              File(imagePath!),
              height: 190,
              width: double.infinity,
              fit: BoxFit.cover,
            )
          else
            const SizedBox(
              height: 130,
              child: Center(
                child: Icon(Icons.add_photo_alternate_outlined, size: 42),
              ),
            ),
          Row(
            children: [
              Expanded(
                child: TextButton.icon(
                  onPressed: onCamera,
                  icon: const Icon(Icons.camera_alt_outlined),
                  label: const Text('Kamera'),
                ),
              ),
              Expanded(
                child: TextButton.icon(
                  onPressed: onGallery,
                  icon: const Icon(Icons.photo_library_outlined),
                  label: const Text('Galeri'),
                ),
              ),
              if (onCrop != null)
                Expanded(
                  child: TextButton.icon(
                    onPressed: onCrop,
                    icon: const Icon(Icons.crop_outlined),
                    label: const Text('Kırp'),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
