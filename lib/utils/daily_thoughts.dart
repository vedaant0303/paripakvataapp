import 'dart:math';

class DailyThought {
  final String thought;
  final String emoji;

  DailyThought({required this.thought, required this.emoji});
}

class DailyThoughts {
  static final List<DailyThought> _thoughts = [
    DailyThought(
      thought: "Every day is a fresh start, embrace it with love 💕",
      emoji: "🌅",
    ),
    DailyThought(
      thought: "Your health is your wealth, nurture it today 🌸",
      emoji: "💪",
    ),
    DailyThought(
      thought: "Small steps lead to big changes ✨",
      emoji: "🦋",
    ),
    DailyThought(
      thought: "You are stronger than you think 💪",
      emoji: "🌟",
    ),
    DailyThought(
      thought: "Self-care isn't selfish, it's essential 🌺",
      emoji: "💆‍♀️",
    ),
    DailyThought(
      thought: "Breathe deeply, you're doing amazing 🌬️",
      emoji: "😌",
    ),
    DailyThought(
      thought: "Your journey is beautiful and unique 🌈",
      emoji: "🎨",
    ),
    DailyThought(
      thought: "Rest when you need, you deserve peace 🌙",
      emoji: "😴",
    ),
    DailyThought(
      thought: "Progress, not perfection is the goal 🎯",
      emoji: "📈",
    ),
    DailyThought(
      thought: "You are worthy of all the good things 💝",
      emoji: "👑",
    ),
    DailyThought(
      thought: "Celebrate your wins, no matter how small 🎉",
      emoji: "🥳",
    ),
    DailyThought(
      thought: "Your well-being matters more than anything 💗",
      emoji: "🌸",
    ),
    DailyThought(
      thought: "Be kind to yourself today and always 🤗",
      emoji: "💕",
    ),
    DailyThought(
      thought: "You are capable of wonderful things ✨",
      emoji: "🌠",
    ),
    DailyThought(
      thought: "Choose joy, choose peace, choose you 🌻",
      emoji: "😊",
    ),
    DailyThought(
      thought: "Your mind and body deserve gentle care 🧘‍♀️",
      emoji: "🌿",
    ),
    DailyThought(
      thought: "Today is full of endless possibilities 🌈",
      emoji: "🎪",
    ),
    DailyThought(
      thought: "You are blooming beautifully 🌺",
      emoji: "🌹",
    ),
    DailyThought(
      thought: "Trust the process, you're growing 🌱",
      emoji: "🌳",
    ),
    DailyThought(
      thought: "Your happiness is a priority, always 😊",
      emoji: "☀️",
    ),
    DailyThought(
      thought: "Be patient with yourself, healing takes time 🕊️",
      emoji: "⏳",
    ),
    DailyThought(
      thought: "You shine brighter than you know ✨",
      emoji: "💫",
    ),
    DailyThought(
      thought: "Every moment is a chance to start fresh 🌸",
      emoji: "🔄",
    ),
    DailyThought(
      thought: "Your strength inspires everyone around you 💪",
      emoji: "🦸‍♀️",
    ),
    DailyThought(
      thought: "Take time to nourish your soul today 🍃",
      emoji: "🧘",
    ),
    DailyThought(
      thought: "You deserve all the love you give others 💗",
      emoji: "💝",
    ),
    DailyThought(
      thought: "Believe in yourself, miracles happen 🌟",
      emoji: "🎆",
    ),
    DailyThought(
      thought: "Your peace of mind is priceless 🧘‍♀️",
      emoji: "☮️",
    ),
    DailyThought(
      thought: "You are enough, just as you are 💕",
      emoji: "✨",
    ),
    DailyThought(
      thought: "Choose to see the beauty in today 🌸",
      emoji: "👁️",
    ),
    DailyThought(
      thought: "Your wellness journey is inspiring 🌈",
      emoji: "🚀",
    ),
  ];

  /// Get thought for today based on current date
  /// Same thought will be shown for the entire day
  static DailyThought getThoughtOfTheDay() {
    final now = DateTime.now();
    // Use year + day of year to create a seed that changes daily
    final dayOfYear = now.difference(DateTime(now.year, 1, 1)).inDays;
    final seed = now.year + dayOfYear;

    // Use seed to get consistent random thought for the day
    final index = seed % _thoughts.length;
    return _thoughts[index];
  }

  /// Get a random thought (for testing or variety)
  static DailyThought getRandomThought() {
    final random = Random();
    return _thoughts[random.nextInt(_thoughts.length)];
  }

  /// Get all thoughts
  static List<DailyThought> getAllThoughts() {
    return List.from(_thoughts);
  }
}
