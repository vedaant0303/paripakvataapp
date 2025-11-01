import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/language_provider.dart';
import '../services/ai_translation_service.dart';

/// A widget that automatically translates text using Gemini AI
class TranslatedText extends StatefulWidget {
  final String text;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;
  final bool softWrap;

  const TranslatedText(
    this.text, {
    super.key,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.softWrap = true,
  });

  @override
  State<TranslatedText> createState() => _TranslatedTextState();
}

class _TranslatedTextState extends State<TranslatedText> {
  static final _translationService = AiTranslationService();
  String? _translatedText;
  bool _isTranslating = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _translate();
  }

  @override
  void didUpdateWidget(TranslatedText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text) {
      _translate();
    }
  }

  Future<void> _translate() async {
    final languageProvider =
        Provider.of<LanguageProvider>(context, listen: false);
    final targetLanguage = languageProvider.locale.languageCode;

    // If English, no translation needed
    if (targetLanguage == 'en') {
      if (mounted) {
        setState(() {
          _translatedText = widget.text;
        });
      }
      return;
    }

    // Show original text while translating
    if (_translatedText == null && mounted) {
      setState(() {
        _translatedText = widget.text;
        _isTranslating = true;
      });
    }

    try {
      final translated = await _translationService.translate(
        widget.text,
        targetLanguage,
      );

      if (mounted) {
        setState(() {
          _translatedText = translated;
          _isTranslating = false;
        });
      }
    } catch (e) {
      print('Translation error: $e');
      if (mounted) {
        setState(() {
          _translatedText = widget.text;
          _isTranslating = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      _translatedText ?? widget.text,
      style: widget.style,
      textAlign: widget.textAlign,
      maxLines: widget.maxLines,
      overflow: widget.overflow,
      softWrap: widget.softWrap,
    );
  }
}

/// Extension to easily translate strings
extension TranslationExtension on String {
  /// Get translated version of this string
  Future<String> tr(BuildContext context) async {
    final languageProvider =
        Provider.of<LanguageProvider>(context, listen: false);
    final targetLanguage = languageProvider.locale.languageCode;

    if (targetLanguage == 'en') return this;

    final service = AiTranslationService();
    return await service.translate(this, targetLanguage);
  }
}

/// Helper function for translations in non-widget code
class Translator {
  static final _service = AiTranslationService();

  static Future<String> translate(String text, String languageCode) async {
    if (languageCode == 'en') return text;
    return await _service.translate(text, languageCode);
  }

  static Future<Map<String, String>> translateBatch(
    List<String> texts,
    String languageCode,
  ) async {
    return await _service.translateBatch(texts, languageCode);
  }
}
