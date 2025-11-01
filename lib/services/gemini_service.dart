import 'dart:io';
import 'dart:convert';
import 'package:google_generative_ai/google_generative_ai.dart';

class GeminiService {
  static const String apiKey =
      'AIzaSyDnKmtpxMt5XAPj1P12WfbzD9-_05tWhlA'; // Replace with your actual API key
  final GenerativeModel _model;
  final GenerativeModel _chatModel;
  ChatSession? _chatSession;

  GeminiService()
      : _model = GenerativeModel(
          model: 'gemini-2.0-flash',
          apiKey: apiKey,
        ),
        _chatModel = GenerativeModel(
          model: 'gemini-2.0-flash',
          apiKey: apiKey,
        );

  Future<Map<String, String>> analyzeMedicalReport(File imageFile) async {
    try {
      // Read the image data
      final imageData = await imageFile.readAsBytes();

      // Create the image part for the model
      final imagePart = DataPart('image/jpeg', imageData);

      // Create the prompt - asking for both title and summary
      const prompt = 'Analyze this medical report and provide:\n'
          '1. A clear, concise TITLE (e.g., "Blood Test Report", "Ultrasound Report", "X-Ray Report") - just 2-5 words\n'
          '2. A detailed SUMMARY of key findings, diagnoses, recommendations, and critical values.\n\n'
          'Format your response EXACTLY as:\n'
          'TITLE: [Your title here]\n'
          'SUMMARY: [Your detailed summary here]';

      // Generate content
      final response = await _model.generateContent([
        Content.multi([
          TextPart(prompt),
          imagePart,
        ])
      ]);

      final responseText = response.text ?? 'No analysis generated';

      // Parse the response to extract title and summary
      String title = 'Medical Report';
      String summary = responseText;

      if (responseText.contains('TITLE:') &&
          responseText.contains('SUMMARY:')) {
        final titleMatch =
            RegExp(r'TITLE:\s*(.+?)(?:\n|$)', caseSensitive: false)
                .firstMatch(responseText);
        final summaryMatch =
            RegExp(r'SUMMARY:\s*(.+)', caseSensitive: false, dotAll: true)
                .firstMatch(responseText);

        if (titleMatch != null) {
          title = titleMatch.group(1)!.trim();
        }
        if (summaryMatch != null) {
          summary = summaryMatch.group(1)!.trim();
        }
      }

      return {
        'title': title,
        'summary': summary,
      };
    } catch (e) {
      throw Exception('Failed to analyze medical report: $e');
    }
  }

  // Initialize chat session
  void startChat() {
    _chatSession = _chatModel.startChat(history: [
      Content.text(
        'You are a helpful healthcare assistant. Provide accurate, empathetic, '
        'and easy-to-understand health information. Always remind users to consult '
        'healthcare professionals for serious concerns. Keep responses concise and friendly.',
      ),
      Content.model([
        TextPart(
          'Hello! I\'m your healthcare assistant. I\'m here to help answer your health-related '
          'questions and provide general medical information. However, please remember that I\'m '
          'not a substitute for professional medical advice. For serious concerns, always consult '
          'with a qualified healthcare provider. How can I assist you today?',
        ),
      ]),
    ]);
  }

  // Send message in chat
  Future<String> sendChatMessage(String message) async {
    try {
      if (_chatSession == null) {
        startChat();
      }

      final response = await _chatSession!.sendMessage(
        Content.text(message),
      );

      return response.text ?? 'Sorry, I couldn\'t generate a response.';
    } catch (e) {
      throw Exception('Failed to send chat message: $e');
    }
  }

  // Reset chat session
  void resetChat() {
    _chatSession = null;
  }

  // Generate personalized diet plan
  Future<Map<String, dynamic>> generateDietPlan({
    required String name,
    required int age,
    required double heightCm,
    required double weightKg,
    required double bmi,
    required String menstrualCycleStatus,
    required bool isPregnant,
    required bool isBreastfeeding,
    required List<String> hormonalDisorders,
    String dietType = 'vegetarian',
    String cuisinePreference = 'indian',
  }) async {
    try {
      final prompt = '''
You are a professional nutritionist and women's health expert. Generate a detailed 15-day diet plan for the following woman:

**Personal Information:**
- Name: $name
- Age: $age years
- Height: $heightCm cm
- Weight: $weightKg kg
- BMI: ${bmi.toStringAsFixed(1)}
- Menstrual Cycle: $menstrualCycleStatus
- Pregnant: ${isPregnant ? 'Yes' : 'No'}
- Breastfeeding: ${isBreastfeeding ? 'Yes' : 'No'}
${hormonalDisorders.isNotEmpty ? '- Hormonal Disorders: ${hormonalDisorders.join(', ')}' : ''}

**Dietary Preferences:**
- Diet Type: ${dietType.toUpperCase()} (STRICTLY follow this - ${dietType == 'vegetarian' ? 'NO meat, fish, or eggs' : dietType == 'vegan' ? 'NO animal products at all' : dietType == 'eggetarian' ? 'Vegetarian + Eggs allowed' : 'All foods allowed'})
- Cuisine Preference: ${cuisinePreference.toUpperCase()} (Focus on ${cuisinePreference} cuisine style and ingredients)

**Requirements:**
1. Create a balanced 15-day meal plan specifically for women's health
2. **STRICTLY adhere to ${dietType.toUpperCase()} diet - do not include any prohibited foods**
3. **Focus on ${cuisinePreference.toUpperCase()} cuisine** with authentic dishes and ingredients
4. Consider hormonal balance, iron needs, calcium requirements
${isPregnant ? '5. Include pregnancy-specific nutrients (folic acid, iron, calcium, DHA)' : ''}
${isBreastfeeding ? '5. Include breastfeeding-specific nutrients (extra calories, protein, hydration)' : ''}
${hormonalDisorders.isNotEmpty ? '5. Consider dietary modifications for ${hormonalDisorders.join(', ')}' : ''}
6. Each day should have: Breakfast, Mid-Morning Snack, Lunch, Evening Snack, Dinner
7. Use ${cuisinePreference} cooking methods and spices
8. Provide calories and macros for each meal

**Output Format (JSON):**
{
  "plan_name": "15-Day ${cuisinePreference.toUpperCase()} ${dietType.toUpperCase()} Women's Health Diet Plan",
  "description": "Brief overview emphasizing ${dietType} and ${cuisinePreference} cuisine",
  "total_daily_calories": <number>,
  "daily_protein_g": <number>,
  "daily_carbs_g": <number>,
  "daily_fats_g": <number>,
  "special_nutrients": {
    "iron_mg": <number if needed>,
    "calcium_mg": <number>,
    "folic_acid_mcg": <number if pregnant>
  },
  "days": {
    "day_1": {
      "breakfast": [
        {"food": "${cuisinePreference} Food name (${dietType})", "quantity": "Amount", "calories": <number>, "protein": <number>, "carbs": <number>, "fats": <number>}
      ],
      "mid_morning": [...],
      "lunch": [...],
      "evening_snack": [...],
      "dinner": [...]
    },
    ... (repeat for all 15 days with variety)
  }
}

**IMPORTANT:** 
- Every meal MUST be ${dietType} compliant
- Every meal MUST reflect ${cuisinePreference} cuisine
- Provide variety across 15 days
- Focus on women's health, hormonal balance, and nutritional needs
Return ONLY the JSON, no additional text.
''';

      final response = await _model.generateContent([Content.text(prompt)]);
      final responseText = response.text ?? '';

      // Extract JSON from response
      final jsonStart = responseText.indexOf('{');
      final jsonEnd = responseText.lastIndexOf('}') + 1;

      if (jsonStart == -1 || jsonEnd == 0) {
        throw Exception('Failed to extract JSON from response');
      }

      final jsonString = responseText.substring(jsonStart, jsonEnd);
      final Map<String, dynamic> dietPlan = json.decode(jsonString);

      return dietPlan;
    } catch (e) {
      throw Exception('Failed to generate diet plan: $e');
    }
  }

  // Generate health advice or book content
  Future<String> generateHealthAdvice(String prompt) async {
    try {
      final response = await _model.generateContent([Content.text(prompt)]);
      return response.text ?? 'No response generated';
    } catch (e) {
      throw Exception('Failed to generate health advice: $e');
    }
  }
}
