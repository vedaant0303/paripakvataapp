class WeeklyDevelopmentInfo {
  final int week;
  final String trimester;
  final String babySize;
  final String babyLength;
  final String babyWeight;
  final String fetalDevelopment;
  final String motherChanges;
  final List<String> tips;

  WeeklyDevelopmentInfo({
    required this.week,
    required this.trimester,
    required this.babySize,
    required this.babyLength,
    required this.babyWeight,
    required this.fetalDevelopment,
    required this.motherChanges,
    required this.tips,
  });

  static WeeklyDevelopmentInfo getInfoForWeek(int week) {
    if (week < 1) week = 1;
    if (week > 42) week = 42;

    return _weeklyData[week] ?? _weeklyData[1]!;
  }

  static final Map<int, WeeklyDevelopmentInfo> _weeklyData = {
    1: WeeklyDevelopmentInfo(
      week: 1,
      trimester: 'First Trimester (Weeks 1-13)',
      babySize: 'Poppy seed',
      babyLength: '< 1 mm',
      babyWeight: '< 1 gram',
      fetalDevelopment:
          'Conception hasn\'t occurred yet. This week marks the beginning of your menstrual period.',
      motherChanges:
          'Your body is preparing for ovulation. No pregnancy symptoms yet.',
      tips: [
        'Start taking prenatal vitamins with folic acid',
        'Avoid alcohol and smoking',
        'Track your menstrual cycle',
      ],
    ),
    4: WeeklyDevelopmentInfo(
      week: 4,
      trimester: 'First Trimester (Weeks 1-13)',
      babySize: 'Poppy seed',
      babyLength: '2 mm',
      babyWeight: '< 1 gram',
      fetalDevelopment:
          'The embryo consists of two layers. The amniotic sac and fluid are forming.',
      motherChanges:
          'You might miss your period. Early pregnancy symptoms may begin.',
      tips: [
        'Take a home pregnancy test',
        'Schedule your first prenatal visit',
        'Continue prenatal vitamins',
      ],
    ),
    8: WeeklyDevelopmentInfo(
      week: 8,
      trimester: 'First Trimester (Weeks 1-13)',
      babySize: 'Raspberry',
      babyLength: '1.6 cm (0.63 in)',
      babyWeight: '1 gram',
      fetalDevelopment:
          'Arms and legs are growing. Fingers and toes are forming. The heart is beating about 150 times per minute.',
      motherChanges:
          'Morning sickness may peak. Breasts are tender. You may feel more tired.',
      tips: [
        'Eat small, frequent meals',
        'Stay hydrated',
        'Rest when needed',
      ],
    ),
    12: WeeklyDevelopmentInfo(
      week: 12,
      trimester: 'First Trimester (Weeks 1-13)',
      babySize: 'Plum',
      babyLength: '5.4 cm (2.1 in)',
      babyWeight: '14 grams',
      fetalDevelopment:
          'Reflexes are developing. Fingers and toes have separated. Bones are beginning to harden.',
      motherChanges:
          'Morning sickness may start to ease. You might notice a small baby bump.',
      tips: [
        'Consider prenatal genetic testing',
        'Stay active with gentle exercise',
        'Wear a supportive bra',
      ],
    ),
    13: WeeklyDevelopmentInfo(
      week: 13,
      trimester: 'Second Trimester (Weeks 14-27)',
      babySize: 'Lemon',
      babyLength: '7.4 cm (2.9 in)',
      babyWeight: '23 grams',
      fetalDevelopment:
          'Vocal cords are forming. Baby can make sucking motions. Intestines are moving into place.',
      motherChanges:
          'Energy levels may increase. Morning sickness often improves.',
      tips: [
        'Start planning maternity wardrobe',
        'Maintain healthy diet and exercise',
        'Consider announcing pregnancy',
      ],
    ),
    16: WeeklyDevelopmentInfo(
      week: 16,
      trimester: 'Second Trimester (Weeks 14-27)',
      babySize: 'Avocado',
      babyLength: '11.6 cm (4.6 in)',
      babyWeight: '100 grams',
      fetalDevelopment:
          'Baby can hear sounds. Eyes can move. The circulatory system is functioning.',
      motherChanges:
          'You may feel the first movements (quickening). Baby bump is showing.',
      tips: [
        'Talk and sing to your baby',
        'Schedule anatomy scan (18-22 weeks)',
        'Monitor weight gain',
      ],
    ),
    20: WeeklyDevelopmentInfo(
      week: 20,
      trimester: 'Second Trimester (Weeks 14-27)',
      babySize: 'Banana',
      babyLength: '25.6 cm (10 in)',
      babyWeight: '300 grams',
      fetalDevelopment:
          'Baby is swallowing and producing meconium. Hair and nails are growing. Senses are developing.',
      motherChanges:
          'You\'re halfway through! Movement is more obvious. You may have vivid dreams.',
      tips: [
        'Anatomy scan this week',
        'Start thinking about baby names',
        'Begin pelvic floor exercises',
      ],
    ),
    24: WeeklyDevelopmentInfo(
      week: 24,
      trimester: 'Second Trimester (Weeks 14-27)',
      babySize: 'Ear of corn',
      babyLength: '30 cm (11.8 in)',
      babyWeight: '600 grams',
      fetalDevelopment:
          'Lungs are developing. Baby responds to sounds. Skin is wrinkled and translucent.',
      motherChanges:
          'Braxton Hicks contractions may start. Linea nigra may appear.',
      tips: [
        'Glucose screening test',
        'Stay active but avoid overheating',
        'Sleep on your left side',
      ],
    ),
    27: WeeklyDevelopmentInfo(
      week: 27,
      trimester: 'Third Trimester (Weeks 28-40)',
      babySize: 'Cauliflower',
      babyLength: '36.6 cm (14.4 in)',
      babyWeight: '875 grams',
      fetalDevelopment:
          'Baby can open and close eyes. Brain is very active. Lungs are maturing.',
      motherChanges:
          'You may feel more uncomfortable. Back pain and heartburn are common.',
      tips: [
        'Start childbirth classes',
        'Tour hospital/birthing center',
        'Practice relaxation techniques',
      ],
    ),
    28: WeeklyDevelopmentInfo(
      week: 28,
      trimester: 'Third Trimester (Weeks 28-40)',
      babySize: 'Eggplant',
      babyLength: '37.6 cm (14.8 in)',
      babyWeight: '1 kg (2.2 lbs)',
      fetalDevelopment:
          'Baby is dreaming! Eyelashes have formed. Baby is gaining weight rapidly.',
      motherChanges:
          'Shortness of breath may occur. You might feel baby hiccups.',
      tips: [
        'Monitor baby\'s movements',
        'Prepare nursery',
        'Discuss birth plan with doctor',
      ],
    ),
    32: WeeklyDevelopmentInfo(
      week: 32,
      trimester: 'Third Trimester (Weeks 28-40)',
      babySize: 'Squash',
      babyLength: '42.4 cm (16.7 in)',
      babyWeight: '1.7 kg (3.75 lbs)',
      fetalDevelopment:
          'Baby is practicing breathing. Bones are soft but body is hardening. Fingernails and toenails have grown.',
      motherChanges:
          'Braxton Hicks may increase. You may leak colostrum. Swelling is common.',
      tips: [
        'Start kick counts',
        'Prepare hospital bag',
        'Finalize baby name',
      ],
    ),
    36: WeeklyDevelopmentInfo(
      week: 36,
      trimester: 'Third Trimester (Weeks 28-40)',
      babySize: 'Romaine lettuce',
      babyLength: '47.4 cm (18.7 in)',
      babyWeight: '2.6 kg (5.8 lbs)',
      fetalDevelopment:
          'Baby is shedding lanugo. Skull bones are flexible for delivery. Digestive system is nearly ready.',
      motherChanges:
          'You may feel pelvic pressure as baby drops. Frequent urination increases.',
      tips: [
        'Weekly prenatal visits start',
        'Finish baby shopping',
        'Install car seat',
      ],
    ),
    40: WeeklyDevelopmentInfo(
      week: 40,
      trimester: 'Third Trimester (Weeks 28-40)',
      babySize: 'Small watermelon',
      babyLength: '51.2 cm (20.2 in)',
      babyWeight: '3.4 kg (7.5 lbs)',
      fetalDevelopment:
          'Baby is full term! All organs are developed. Baby is waiting for the signal to be born.',
      motherChanges:
          'You may feel anxious about labor. Watch for signs of labor.',
      tips: [
        'Watch for labor signs',
        'Stay active with walking',
        'Rest and conserve energy',
      ],
    ),
  };

  // Generate interpolated data for weeks not explicitly defined
  static Map<int, WeeklyDevelopmentInfo> getAllWeeks() {
    final Map<int, WeeklyDevelopmentInfo> allWeeks = {};

    for (int week = 1; week <= 42; week++) {
      if (_weeklyData.containsKey(week)) {
        allWeeks[week] = _weeklyData[week]!;
      } else {
        // Interpolate based on nearest defined week
        allWeeks[week] = _interpolateWeek(week);
      }
    }

    return allWeeks;
  }

  static WeeklyDevelopmentInfo _interpolateWeek(int week) {
    // Find the nearest defined weeks
    int? lowerWeek;
    int? upperWeek;

    for (int w in _weeklyData.keys) {
      if (w < week && (lowerWeek == null || w > lowerWeek)) {
        lowerWeek = w;
      }
      if (w > week && (upperWeek == null || w < upperWeek)) {
        upperWeek = w;
      }
    }

    // Use lower week data if available, otherwise upper
    final baseWeek = lowerWeek ?? upperWeek ?? 1;
    final baseInfo = _weeklyData[baseWeek]!;

    return WeeklyDevelopmentInfo(
      week: week,
      trimester: week <= 13
          ? 'First Trimester (Weeks 1-13)'
          : week <= 27
              ? 'Second Trimester (Weeks 14-27)'
              : 'Third Trimester (Weeks 28-40)',
      babySize: baseInfo.babySize,
      babyLength: baseInfo.babyLength,
      babyWeight: baseInfo.babyWeight,
      fetalDevelopment: baseInfo.fetalDevelopment,
      motherChanges: baseInfo.motherChanges,
      tips: baseInfo.tips,
    );
  }
}
