import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class AiTranslationService {
  static const String _apiKey =
      'AIzaSyD8npJy3ZHM0NHpAW2nvjplZj3IOEObA8g'; // Replace with your actual API key
  late final GenerativeModel _model;
  final Map<String, Map<String, String>> _cache = {};

  // Language names for better context
  static const Map<String, String> languageNames = {
    'en': 'English',
    'hi': 'Hindi (हिंदी)',
    'ta': 'Tamil (தமிழ்)',
    'te': 'Telugu (తెలుగు)',
    'bn': 'Bengali (বাংলা)',
    'mr': 'Marathi (मराठी)',
    'gu': 'Gujarati (ગુજરાતી)',
    'kn': 'Kannada (ಕನ್ನಡ)',
    'ml': 'Malayalam (മലയാളം)',
    'pa': 'Punjabi (ਪੰਜਾਬੀ)',
    'ur': 'Urdu (اردو)',
  };

  AiTranslationService() {
    _model = GenerativeModel(
      model: 'gemini-2.0-flash',
      apiKey: _apiKey,
    );
    _loadCache();
  }

  Future<void> _loadCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cacheJson = prefs.getString('translation_cache');
      if (cacheJson != null) {
        final decoded = json.decode(cacheJson) as Map<String, dynamic>;
        decoded.forEach((key, value) {
          _cache[key] = Map<String, String>.from(value);
        });
      }
    } catch (e) {
      print('Error loading translation cache: $e');
    }
  }

  Future<void> _saveCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('translation_cache', json.encode(_cache));
    } catch (e) {
      print('Error saving translation cache: $e');
    }
  }

  String _getCacheKey(String text, String targetLang) {
    return '${text}_$targetLang';
  }

  /// Translate a single text string to target language
  Future<String> translate(String text, String targetLanguageCode) async {
    // Return original text if target is English
    if (targetLanguageCode == 'en') return text;

    // Check cache first
    final cacheKey = _getCacheKey(text, targetLanguageCode);
    if (_cache.containsKey(cacheKey)) {
      return _cache[cacheKey]!['translation'] ?? text;
    }

    try {
      final targetLanguage =
          languageNames[targetLanguageCode] ?? targetLanguageCode;

      final prompt = '''
Translate the following text to $targetLanguage. 
Context: This is a pregnancy and maternal health app.
Important rules:
1. Preserve emojis exactly as they are
2. Maintain technical terms (like "AI", "Gemini", etc.)
3. Use natural, native-speaker language
4. Keep formatting (like "..." or special characters)
5. Return ONLY the translated text, no explanations

Text to translate: "$text"

Translation:''';

      final content = [Content.text(prompt)];
      final response = await _model.generateContent(content);

      final translation = response.text?.trim() ?? text;

      // Cache the translation
      _cache[cacheKey] = {'translation': translation};
      await _saveCache();

      return translation;
    } catch (e) {
      print('Translation error: $e');
      return text; // Return original text on error
    }
  }

  /// Translate multiple texts in batch for better performance
  Future<Map<String, String>> translateBatch(
    List<String> texts,
    String targetLanguageCode,
  ) async {
    if (targetLanguageCode == 'en') {
      return {for (var text in texts) text: text};
    }

    final results = <String, String>{};
    final needsTranslation = <String>[];

    // Check cache for each text
    for (final text in texts) {
      final cacheKey = _getCacheKey(text, targetLanguageCode);
      if (_cache.containsKey(cacheKey)) {
        results[text] = _cache[cacheKey]!['translation'] ?? text;
      } else {
        needsTranslation.add(text);
      }
    }

    // Translate uncached texts in batch
    if (needsTranslation.isNotEmpty) {
      try {
        final targetLanguage =
            languageNames[targetLanguageCode] ?? targetLanguageCode;

        final prompt = '''
Translate the following texts to $targetLanguage.
Context: This is a pregnancy and maternal health app.
Important rules:
1. Preserve emojis exactly as they are
2. Maintain technical terms
3. Use natural, native-speaker language
4. Keep formatting
5. Return translations in the SAME ORDER, one per line

Texts to translate:
${needsTranslation.asMap().entries.map((e) => '${e.key + 1}. "${e.value}"').join('\n')}

Translations (one per line):''';

        final content = [Content.text(prompt)];
        final response = await _model.generateContent(content);

        final translations = response.text?.trim().split('\n') ?? [];

        for (int i = 0;
            i < needsTranslation.length && i < translations.length;
            i++) {
          final originalText = needsTranslation[i];
          var translation = translations[i].trim();

          // Remove numbering if present (e.g., "1. " or "1) ")
          translation = translation.replaceFirst(RegExp(r'^\d+[\.\)]\s*'), '');

          results[originalText] = translation;

          // Cache the translation
          final cacheKey = _getCacheKey(originalText, targetLanguageCode);
          _cache[cacheKey] = {'translation': translation};
        }

        await _saveCache();
      } catch (e) {
        print('Batch translation error: $e');
        // Return original texts on error
        for (final text in needsTranslation) {
          results[text] = text;
        }
      }
    }

    return results;
  }

  /// Clear translation cache
  Future<void> clearCache() async {
    _cache.clear();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('translation_cache');
  }

  /// Pre-translate common UI strings for better performance
  Future<void> preloadCommonStrings(String targetLanguageCode) async {
    final commonStrings = [
      'Loading...',
      'Please wait',
      'Welcome',
      'Home',
      'Profile',
      'Settings',
      'Logout',
      'Save',
      'Cancel',
      'Delete',
      'Edit',
      'Back',
      'Next',
      'Previous',
      'Submit',
      'Confirm',
      'Success',
      'Error',
      'Warning',
      'Info',
    ];

    await translateBatch(commonStrings, targetLanguageCode);
  }
}
