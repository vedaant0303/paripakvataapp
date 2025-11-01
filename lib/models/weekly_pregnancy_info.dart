class WeeklyPregnancyInfo {
  final String id;
  final int weekNumber;
  final String trimester;
  final String babySize;
  final String babyLength;
  final String babyWeight;
  final String fetalDevelopment;
  final String motherChanges;
  final List<String> tips;
  final DateTime createdAt;
  final DateTime updatedAt;

  WeeklyPregnancyInfo({
    required this.id,
    required this.weekNumber,
    required this.trimester,
    required this.babySize,
    required this.babyLength,
    required this.babyWeight,
    required this.fetalDevelopment,
    required this.motherChanges,
    required this.tips,
    required this.createdAt,
    required this.updatedAt,
  });

  factory WeeklyPregnancyInfo.fromJson(Map<String, dynamic> json) {
    return WeeklyPregnancyInfo(
      id: json['id'] as String,
      weekNumber: json['week_number'] as int,
      trimester: json['trimester'] as String,
      babySize: json['baby_size'] as String,
      babyLength: json['baby_length'] as String,
      babyWeight: json['baby_weight'] as String,
      fetalDevelopment: json['fetal_development'] as String,
      motherChanges: json['mother_changes'] as String,
      tips: List<String>.from(json['tips'] as List),
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'week_number': weekNumber,
      'trimester': trimester,
      'baby_size': babySize,
      'baby_length': babyLength,
      'baby_weight': babyWeight,
      'fetal_development': fetalDevelopment,
      'mother_changes': motherChanges,
      'tips': tips,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  // Helper getters
  String get trimesterNumber {
    if (trimester.contains('First')) return '1st';
    if (trimester.contains('Second')) return '2nd';
    if (trimester.contains('Third')) return '3rd';
    return trimester;
  }

  String get sizeEmoji {
    // Assign emojis based on size comparisons
    final size = babySize.toLowerCase();
    if (size.contains('seed') || size.contains('poppy')) return '🌱';
    if (size.contains('berry') ||
        size.contains('blue') ||
        size.contains('rasp')) return '🫐';
    if (size.contains('lemon')) return '🍋';
    if (size.contains('apple')) return '🍎';
    if (size.contains('avocado')) return '🥑';
    if (size.contains('banana')) return '🍌';
    if (size.contains('mango')) return '🥭';
    if (size.contains('grape')) return '🍇';
    if (size.contains('pear')) return '🍐';
    if (size.contains('peach')) return '🍑';
    if (size.contains('pepper')) return '🫑';
    if (size.contains('carrot')) return '🥕';
    if (size.contains('corn')) return '🌽';
    if (size.contains('cantaloupe')) return '🍈';
    if (size.contains('pineapple')) return '🍍';
    if (size.contains('coconut')) return '🥥';
    if (size.contains('watermelon')) return '🍉';
    if (size.contains('pumpkin')) return '🎃';
    if (size.contains('lettuce') || size.contains('cabbage')) return '🥬';
    if (size.contains('squash')) return '🫛';
    return '👶'; // Default baby emoji
  }

  String get weekDisplay => 'Week $weekNumber';

  String get fullWeekDisplay => '$weekDisplay - $trimester';

  bool get isFirstTrimester => trimester.contains('First');
  bool get isSecondTrimester => trimester.contains('Second');
  bool get isThirdTrimester => trimester.contains('Third');

  bool get isEarlyPregnancy => weekNumber <= 13;
  bool get isMidPregnancy => weekNumber > 13 && weekNumber <= 27;
  bool get isLatePregnancy => weekNumber > 27 && weekNumber <= 37;
  bool get isFullTerm => weekNumber >= 37;

  String get pregnancyStage {
    if (isEarlyPregnancy) return 'Early Pregnancy';
    if (isMidPregnancy) return 'Mid Pregnancy';
    if (isLatePregnancy) return 'Late Pregnancy';
    if (isFullTerm) return 'Full Term';
    return 'Pregnancy';
  }
}
