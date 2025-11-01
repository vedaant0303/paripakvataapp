class JournalEntry {
  final String id;
  final String userId;
  final DateTime entryDate;
  final String? title;
  final String content;
  final String? mood;
  final List<String>? triggers;
  final bool isPrivate;
  final DateTime createdAt;
  final DateTime updatedAt;

  JournalEntry({
    required this.id,
    required this.userId,
    required this.entryDate,
    this.title,
    required this.content,
    this.mood,
    this.triggers,
    this.isPrivate = true,
    required this.createdAt,
    required this.updatedAt,
  });

  factory JournalEntry.fromJson(Map<String, dynamic> json) {
    return JournalEntry(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      entryDate: DateTime.parse(json['entry_date'] as String),
      title: json['title'] as String?,
      content: json['content'] as String,
      mood: json['mood'] as String?,
      triggers: json['triggers'] != null
          ? List<String>.from(json['triggers'] as List)
          : null,
      isPrivate: json['is_private'] as bool? ?? true,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'entry_date': entryDate.toIso8601String().split('T')[0],
      'title': title,
      'content': content,
      'mood': mood,
      'triggers': triggers,
      'is_private': isPrivate,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  // Helper getters
  String get moodEmoji {
    if (mood == null) return '';
    switch (mood) {
      case 'happy':
        return '😊';
      case 'sad':
        return '😔';
      case 'anxious':
        return '😰';
      case 'stressed':
        return '😤';
      case 'calm':
        return '😌';
      case 'angry':
        return '😠';
      case 'depressed':
        return '😢';
      case 'excited':
        return '🤗';
      case 'overwhelmed':
        return '😵';
      default:
        return '😐';
    }
  }

  String get wordCount {
    return content.split(' ').length.toString();
  }

  String get preview {
    if (content.length <= 100) return content;
    return '${content.substring(0, 100)}...';
  }

  String get triggersDisplay {
    if (triggers == null || triggers!.isEmpty) return 'No triggers';
    return triggers!.join(', ');
  }
}
