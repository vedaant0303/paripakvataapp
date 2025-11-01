import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/gemini_service.dart';

class BookContentService {
  final SupabaseClient _supabase = Supabase.instance.client;
  final GeminiService _geminiService = GeminiService();

  /// Get book content from database or generate with Gemini
  Future<List<String>> getBookContent({
    required String bookId,
    required String bookTitle,
    required String bookAuthor,
    required String bookDescription,
    String? contentUrl,
  }) async {
    try {
      // First, try to get content from database
      final response = await _supabase
          .from('book_contents')
          .select('page_number, content')
          .eq('book_id', bookId)
          .order('page_number');

      if (response.isNotEmpty) {
        return (response as List)
            .map((page) => page['content'] as String)
            .toList();
      }

      // If content URL is provided, fetch from web
      if (contentUrl != null && contentUrl.isNotEmpty) {
        return await _fetchFromUrl(contentUrl);
      }

      // Otherwise, generate content using Gemini AI
      return await _generateContentWithGemini(
        bookTitle,
        bookAuthor,
        bookDescription,
      );
    } catch (e) {
      print('Error getting book content: $e');
      // Return fallback sample content
      return _getFallbackContent(bookTitle);
    }
  }

  /// Fetch book content from a URL
  Future<List<String>> _fetchFromUrl(String url) async {
    // TODO: Implement web scraping or API call to fetch book content
    // For now, return fallback
    throw UnimplementedError('URL fetching not yet implemented');
  }

  /// Generate book content using Gemini AI
  Future<List<String>> _generateContentWithGemini(
    String title,
    String author,
    String description,
  ) async {
    try {
      final prompt = '''
Generate 8-10 pages of educational content for a health and wellness book.

Book Title: $title
Author: $author
Description: $description

Please create detailed, informative content divided into chapters/sections.
Each page should be around 300-400 words.
Focus on practical, evidence-based health advice.
Use clear headings and bullet points where appropriate.
Make it engaging and easy to understand.

Format each page clearly with proper spacing.
Separate pages with "---PAGE BREAK---"
''';

      final response = await _geminiService.generateHealthAdvice(prompt);

      // Split the response into pages
      final pages = response
          .split('---PAGE BREAK---')
          .where((page) => page.trim().isNotEmpty)
          .map((page) => page.trim())
          .toList();

      if (pages.isEmpty) {
        throw Exception('No content generated');
      }

      return pages;
    } catch (e) {
      print('Error generating content with Gemini: $e');
      rethrow;
    }
  }

  /// Fallback content when everything else fails
  List<String> _getFallbackContent(String bookTitle) {
    return [
      '''$bookTitle

Welcome to this health and wellness guide.

This book provides comprehensive information about women's health, covering various aspects of physical, mental, and emotional well-being.

In this guide, you will learn about:

• Understanding your body and health
• Nutrition and healthy eating
• Exercise and fitness
• Mental wellness strategies
• Preventive healthcare
• And much more

Each chapter is designed to provide practical, evidence-based advice that you can apply in your daily life.

Let's begin your health journey!''',
      '''Chapter 1: Introduction to Women's Health

Women's health encompasses a wide range of topics that are unique to women or affect women differently than men.

Key Areas of Focus:

1. Reproductive Health
Understanding menstrual cycles, fertility, pregnancy, and menopause.

2. Hormonal Balance
How hormones affect mood, energy, weight, and overall health.

3. Mental Wellness
Managing stress, anxiety, and maintaining emotional balance.

4. Nutrition
Meeting specific nutritional needs throughout different life stages.

5. Physical Fitness
Safe and effective exercise practices.

Each of these areas plays a vital role in your overall well-being and quality of life.''',
      '''Chapter 2: Nutrition Basics

Proper nutrition is the foundation of good health. What you eat directly impacts your energy levels, immune function, and disease risk.

Essential Nutrients for Women:

• Protein: Build and repair tissues
• Healthy Fats: Support hormone production
• Complex Carbohydrates: Provide sustained energy
• Fiber: Aid digestion and gut health
• Vitamins & Minerals: Support all body functions

Daily Guidelines:

- Eat 5-9 servings of fruits and vegetables
- Choose whole grains over refined
- Include lean proteins at each meal
- Stay hydrated with 8-10 glasses of water
- Limit processed foods and added sugars

Making small, sustainable changes to your diet can have profound effects on your health.''',
      '''Chapter 3: Physical Activity

Regular exercise is one of the most important things you can do for your health.

Benefits of Exercise:

✓ Improved cardiovascular health
✓ Stronger bones and muscles
✓ Better mood and reduced anxiety
✓ Enhanced sleep quality
✓ Weight management
✓ Reduced chronic disease risk

Recommended Guidelines:

Aerobic Activity:
150 minutes of moderate-intensity exercise per week (brisk walking, cycling, swimming)

Strength Training:
2-3 sessions per week targeting all major muscle groups

Flexibility:
Daily stretching or yoga to maintain mobility

Remember: Any movement is better than none. Start where you are and gradually increase.''',
      '''Chapter 4: Mental Wellness

Your mental health is just as important as your physical health.

Signs of Good Mental Health:

• Feeling positive about yourself
• Ability to cope with daily stress
• Healthy relationships
• Sense of purpose and meaning
• Emotional balance

Self-Care Practices:

1. Mindfulness & Meditation
Practice being present in the moment. Even 5-10 minutes daily can make a difference.

2. Quality Sleep
Aim for 7-9 hours per night. Create a consistent bedtime routine.

3. Social Connections
Maintain relationships with friends and family. Social support is crucial.

4. Set Boundaries
Learn to say no and prioritize your needs.

5. Seek Help When Needed
There's no shame in talking to a therapist or counselor.''',
      '''Chapter 5: Preventive Healthcare

Prevention is always better than cure. Regular health screenings can detect problems early.

Essential Health Screenings:

Annual Check-ups:
• Blood pressure
• Cholesterol levels
• Blood sugar
• Body mass index (BMI)

Reproductive Health:
• Pelvic exam (annually)
• Pap smear (every 3 years, ages 21-65)
• Mammogram (annually, starting at age 40)

Other Important Screenings:
• Bone density (age 65+)
• Skin cancer screening (annually)
• Dental check-ups (every 6 months)

Stay Up to Date:
Keep track of your vaccinations and recommended boosters.

Talk to your healthcare provider about which screenings are right for you based on your age and health history.''',
      '''Chapter 6: Stress Management

Chronic stress can negatively impact every aspect of your health.

Common Signs of Stress:
• Headaches or muscle tension
• Fatigue or low energy
• Sleep problems
• Digestive issues
• Irritability or anxiety
• Difficulty concentrating

Effective Stress Management:

Deep Breathing:
Practice 4-7-8 breathing: Inhale for 4, hold for 7, exhale for 8 counts.

Physical Activity:
Exercise releases endorphins and reduces stress hormones.

Time Management:
Prioritize tasks and avoid overcommitting.

Relaxation Techniques:
Try progressive muscle relaxation, meditation, or yoga.

Connect with Others:
Share your feelings with trusted friends or family.

Professional Help:
If stress becomes overwhelming, consult a mental health professional.''',
      '''Conclusion: Your Health Journey

Taking charge of your health is empowering and essential for a fulfilling life.

Key Takeaways:

• Listen to your body and trust your instincts
• Prioritize preventive care
• Nourish your body with wholesome foods
• Move your body regularly
• Manage stress and prioritize mental health
• Build strong support systems
• Stay informed and advocate for yourself

Remember: Health is a journey, not a destination. Be patient with yourself, celebrate small victories, and focus on progress, not perfection.

Your health is your most valuable asset. Invest in it wisely.

---

Thank you for reading!

Continue your wellness journey with the resources and support available in our app.

For more information and community support, explore our health library and connect with others on similar paths.

Stay healthy, stay happy! 💕''',
    ];
  }

  /// Save book content to database
  Future<void> saveBookContent(
    String bookId,
    List<String> pages,
  ) async {
    try {
      // Delete existing content
      await _supabase.from('book_contents').delete().eq('book_id', bookId);

      // Insert new content
      final data = pages.asMap().entries.map((entry) {
        return {
          'book_id': bookId,
          'page_number': entry.key + 1,
          'content': entry.value,
        };
      }).toList();

      await _supabase.from('book_contents').insert(data);
    } catch (e) {
      print('Error saving book content: $e');
    }
  }
}
