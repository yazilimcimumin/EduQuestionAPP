class QuestionEntity {
  const QuestionEntity({
    required this.id,
    required this.examType,
    required this.subject,
    required this.topic,
    required this.errorReason,
    required this.difficulty,
    required this.imagePath,
    required this.solutionNote,
    required this.createdAt,
    required this.nextReviewDate,
    required this.reviewStage,
    required this.isMastered,
    this.aiGeneratedVariantJson,
  });

  final String id;
  final String examType;
  final String subject;
  final String topic;
  final String errorReason;
  final int difficulty;
  final String? imagePath;
  final String solutionNote;
  final DateTime createdAt;
  final DateTime nextReviewDate;
  final int reviewStage;
  final bool isMastered;
  final String? aiGeneratedVariantJson;

  Map<String, Object?> toMap() => {
        'id': id,
        'exam_type': examType,
        'subject': subject,
        'topic': topic,
        'error_reason': errorReason,
        'difficulty': difficulty,
        'image_path': imagePath,
        'solution_note': solutionNote,
        'created_at': createdAt.toIso8601String(),
        'next_review_date': nextReviewDate.toIso8601String(),
        'review_stage': reviewStage,
        'is_mastered': isMastered ? 1 : 0,
        'ai_generated_variant_json': aiGeneratedVariantJson,
      };

  factory QuestionEntity.fromMap(Map<String, Object?> map) => QuestionEntity(
        id: map['id']! as String,
        examType: map['exam_type']! as String,
        subject: map['subject']! as String,
        topic: map['topic']! as String,
        errorReason: map['error_reason']! as String,
        difficulty: map['difficulty']! as int,
        imagePath: map['image_path'] as String?,
        solutionNote: map['solution_note']! as String,
        createdAt: DateTime.parse(map['created_at']! as String),
        nextReviewDate: DateTime.parse(map['next_review_date']! as String),
        reviewStage: map['review_stage']! as int,
        isMastered: (map['is_mastered']! as int) == 1,
        aiGeneratedVariantJson: map['ai_generated_variant_json'] as String?,
      );
}
