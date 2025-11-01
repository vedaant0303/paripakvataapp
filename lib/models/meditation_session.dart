class MeditationSession {
  final String id;
  final String userId;
  final DateTime sessionDate;
  final String sessionType; // breathing, meditation, mindfulness
  final String? technique; // 4-7-8, box breathing, body scan, etc.
  final int durationMinutes;
  final String? moodBefore;
  final String? moodAfter;
  final String? notes;
  final DateTime createdAt;

  MeditationSession({
    required this.id,
    required this.userId,
    required this.sessionDate,
    required this.sessionType,
    this.technique,
    required this.durationMinutes,
    this.moodBefore,
    this.moodAfter,
    this.notes,
    required this.createdAt,
  });

  factory MeditationSession.fromJson(Map<String, dynamic> json) {
    return MeditationSession(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      sessionDate: DateTime.parse(json['session_date'] as String),
      sessionType: json['session_type'] as String,
      technique: json['technique'] as String?,
      durationMinutes: json['duration_minutes'] as int,
      moodBefore: json['mood_before'] as String?,
      moodAfter: json['mood_after'] as String?,
      notes: json['notes'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'session_date': sessionDate.toIso8601String().split('T')[0],
      'session_type': sessionType,
      'technique': technique,
      'duration_minutes': durationMinutes,
      'mood_before': moodBefore,
      'mood_after': moodAfter,
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
    };
  }

  // Helper getters
  String get sessionTypeDisplay {
    return sessionType[0].toUpperCase() + sessionType.substring(1);
  }

  String get techniqueDisplay {
    if (technique == null) return 'General';
    return technique![0].toUpperCase() + technique!.substring(1);
  }

  String get durationDisplay {
    if (durationMinutes < 60) {
      return '$durationMinutes min';
    } else {
      final hours = durationMinutes ~/ 60;
      final mins = durationMinutes % 60;
      return mins > 0 ? '$hours hr $mins min' : '$hours hr';
    }
  }

  bool get hasMoodImprovement {
    if (moodBefore == null || moodAfter == null) return false;

    const positiveMoods = ['happy', 'calm', 'excited'];
    const negativeMoods = [
      'sad',
      'anxious',
      'stressed',
      'angry',
      'depressed',
      'overwhelmed'
    ];

    final wasnegative = negativeMoods.contains(moodBefore);
    final isPositive = positiveMoods.contains(moodAfter);

    return wasnegative && isPositive;
  }

  String getMoodEmoji(String? mood) {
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
}
