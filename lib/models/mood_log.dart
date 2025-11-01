class MoodLog {
  final String id;
  final String userId;
  final DateTime logDate;
  final String
      mood; // happy, sad, anxious, stressed, calm, angry, depressed, excited, overwhelmed
  final int? moodIntensity; // 1-10
  final String? energyLevel; // low, medium, high
  final String? sleepQuality; // poor, fair, good, excellent
  final int? stressLevel; // 1-10
  final String? notes;
  final List<String>? triggers;
  final DateTime createdAt;
  final DateTime updatedAt;

  MoodLog({
    required this.id,
    required this.userId,
    required this.logDate,
    required this.mood,
    this.moodIntensity,
    this.energyLevel,
    this.sleepQuality,
    this.stressLevel,
    this.notes,
    this.triggers,
    required this.createdAt,
    required this.updatedAt,
  });

  factory MoodLog.fromJson(Map<String, dynamic> json) {
    return MoodLog(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      logDate: DateTime.parse(json['log_date'] as String),
      mood: json['mood'] as String,
      moodIntensity: json['mood_intensity'] as int?,
      energyLevel: json['energy_level'] as String?,
      sleepQuality: json['sleep_quality'] as String?,
      stressLevel: json['stress_level'] as int?,
      notes: json['notes'] as String?,
      triggers: json['triggers'] != null
          ? List<String>.from(json['triggers'] as List)
          : null,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'log_date': logDate.toIso8601String().split('T')[0],
      'mood': mood,
      'mood_intensity': moodIntensity,
      'energy_level': energyLevel,
      'sleep_quality': sleepQuality,
      'stress_level': stressLevel,
      'notes': notes,
      'triggers': triggers,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  // Helper getters
  String get moodEmoji {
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

  String get moodDisplay {
    return mood[0].toUpperCase() + mood.substring(1);
  }

  String get energyDisplay {
    if (energyLevel == null) return 'Not recorded';
    return energyLevel![0].toUpperCase() + energyLevel!.substring(1);
  }

  String get sleepDisplay {
    if (sleepQuality == null) return 'Not recorded';
    return sleepQuality![0].toUpperCase() + sleepQuality!.substring(1);
  }

  String get triggersDisplay {
    if (triggers == null || triggers!.isEmpty) return 'None';
    return triggers!.join(', ');
  }

  // Color coding for mood
  String get moodColorHex {
    switch (mood) {
      case 'happy':
      case 'excited':
      case 'calm':
        return '#4CAF50'; // Green - positive
      case 'sad':
      case 'depressed':
        return '#2196F3'; // Blue - low energy
      case 'anxious':
      case 'stressed':
      case 'overwhelmed':
        return '#FF9800'; // Orange - high stress
      case 'angry':
        return '#F44336'; // Red - intense
      default:
        return '#9E9E9E'; // Gray - neutral
    }
  }
}
