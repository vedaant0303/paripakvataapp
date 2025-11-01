import 'package:flutter/material.dart';

class BookReaderView extends StatefulWidget {
  final String bookTitle;
  final String bookAuthor;
  final int currentPage;
  final int totalPages;

  const BookReaderView({
    super.key,
    required this.bookTitle,
    required this.bookAuthor,
    required this.currentPage,
    required this.totalPages,
  });

  @override
  State<BookReaderView> createState() => _BookReaderViewState();
}

class _BookReaderViewState extends State<BookReaderView> {
  late int _currentPage;
  late PageController _pageController;
  double _fontSize = 16.0;
  Color _backgroundColor = const Color(
      0xFFFFF5E6); // Lighter warm reading background for better contrast
  bool _showControls = true;

  @override
  void initState() {
    super.initState();
    // Ensure current page is within bounds of actual book content
    final bookPages = _getBookContent();
    _currentPage = widget.currentPage.clamp(1, bookPages.length);
    _pageController = PageController(initialPage: _currentPage - 1);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  // Sample book content - In real app, this would come from a database or API
  List<String> _getBookContent() {
    // Generate content based on book title
    // This creates a realistic number of pages matching the book's totalPages
    final pagesNeeded = widget.totalPages;
    final List<String> pages = [];

    // Add introduction page
    pages.add('''${widget.bookTitle}

by ${widget.bookAuthor}

Introduction

Welcome to this comprehensive guide. This book is designed to provide you with valuable insights and practical knowledge about the topic.

Throughout the following pages, you'll discover evidence-based information, helpful tips, and actionable advice to support your journey.

Let's begin!''');

    // Generate content pages
    for (int i = 1; i < pagesNeeded; i++) {
      final chapterNum = (i ~/ 30) + 1; // New chapter every 30 pages
      final pageInChapter = (i % 30) + 1;

      pages.add(
          '''Chapter $chapterNum: ${_getChapterTitle(chapterNum, widget.bookTitle)}

${_getPageContent(i, chapterNum, pageInChapter, widget.bookTitle)}

Understanding these concepts is essential for your well-being and personal growth. Each section builds upon previous knowledge to provide a comprehensive understanding.

Key Insights:
• Practice these principles daily for best results
• Listen to your body and adjust as needed
• Consistency is more important than perfection
• Seek professional guidance when necessary

Take time to reflect on how this information applies to your life. Make notes of any questions or thoughts that arise as you read.

Remember: Your health journey is unique to you.

---
Page ${i + 1} of $pagesNeeded''');
    }

    return pages;
  }

  String _getChapterTitle(int chapterNum, String bookTitle) {
    // Generate contextual chapter titles based on book subject
    if (bookTitle.toLowerCase().contains('pregnancy') ||
        bookTitle.toLowerCase().contains('prenatal') ||
        bookTitle.toLowerCase().contains('postpartum')) {
      final titles = [
        'Understanding Your Body Changes',
        'Nutrition and Wellness',
        'Exercise and Movement',
        'Mental and Emotional Health',
        'Preparing for Birth',
        'Postpartum Recovery',
        'Baby Care Basics',
        'Building Your Support System',
        'Common Concerns and Solutions',
        'Long-term Health and Wellness',
      ];
      return titles[(chapterNum - 1) % titles.length];
    } else if (bookTitle.toLowerCase().contains('health') ||
        bookTitle.toLowerCase().contains('woman')) {
      final titles = [
        'Understanding Women\'s Health',
        'Preventive Care Essentials',
        'Hormonal Health',
        'Nutrition and Diet',
        'Fitness and Exercise',
        'Mental Wellness',
        'Reproductive Health',
        'Managing Stress',
        'Sleep and Recovery',
        'Building Healthy Habits',
      ];
      return titles[(chapterNum - 1) % titles.length];
    } else {
      final titles = [
        'Getting Started',
        'Essential Knowledge',
        'Practical Applications',
        'Daily Practices',
        'Common Challenges',
        'Advanced Concepts',
        'Building Consistency',
        'Long-term Success',
        'Additional Resources',
        'Your Journey Forward',
      ];
      return titles[(chapterNum - 1) % titles.length];
    }
  }

  String _getPageContent(
      int pageNum, int chapterNum, int pageInChapter, String bookTitle) {
    // Generate varied content based on page position
    final contentVariations = [
      '''This section explores important aspects that will help you understand the fundamentals. Research shows that knowledge empowers us to make better decisions about our well-being.

Taking a holistic approach means considering all aspects of your health - physical, mental, and emotional. Each element connects and influences the others.''',
      '''Expert recommendations suggest focusing on sustainable practices rather than quick fixes. Small, consistent changes often lead to the most lasting results.

Pay attention to how your body responds and adjust accordingly. Everyone's journey is unique, and what works for one person may need modification for another.''',
      '''Scientific evidence supports the importance of this approach. Studies have shown positive outcomes when these principles are applied consistently over time.

Remember to be patient with yourself. Change takes time, and progress isn't always linear. Celebrate small victories along the way.''',
      '''Practical tips for implementation: Start with manageable steps, track your progress, and don't hesitate to seek support when needed.

Building awareness is the first step toward positive change. Notice patterns, identify triggers, and develop strategies that work for your lifestyle.''',
      '''Many women have found success by incorporating these practices into their daily routine. The key is finding an approach that fits your individual needs and circumstances.

Listen to your intuition while also considering expert advice. Balance traditional wisdom with modern scientific understanding.''',
    ];

    return contentVariations[(pageNum - 1) % contentVariations.length];
  }

  void _showSettingsSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Reading Settings',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),

            // Font Size
            Row(
              children: [
                const Text('Font Size'),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.remove),
                  onPressed: () {
                    setState(() {
                      if (_fontSize > 12) _fontSize--;
                    });
                  },
                ),
                Text('${_fontSize.toInt()}'),
                IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: () {
                    setState(() {
                      if (_fontSize < 24) _fontSize++;
                    });
                  },
                ),
              ],
            ),

            // Background Color
            const SizedBox(height: 16),
            const Text('Background'),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _colorOption(const Color(0xFFFFF9E6), 'Warm'),
                _colorOption(Colors.white, 'White'),
                _colorOption(const Color(0xFFF5F5DC), 'Beige'),
                _colorOption(const Color(0xFF2C2C2C), 'Dark'),
              ],
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _colorOption(Color color, String label) {
    final isSelected = _backgroundColor == color;
    return GestureDetector(
      onTap: () {
        setState(() {
          _backgroundColor = color;
        });
        Navigator.pop(context);
      },
      child: Column(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: Border.all(
                color: isSelected ? Colors.blue : Colors.grey,
                width: isSelected ? 3 : 1,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bookPages = _getBookContent();
    final isDarkBackground = _backgroundColor.computeLuminance() < 0.5;
    // Force dark text on light backgrounds, white text on dark backgrounds
    final textColor = isDarkBackground ? Colors.white : const Color(0xFF1A1A1A);

    return Scaffold(
      backgroundColor: _backgroundColor,
      appBar: _showControls
          ? AppBar(
              backgroundColor: _backgroundColor,
              elevation: 0,
              leading: IconButton(
                icon: Icon(Icons.arrow_back, color: textColor),
                onPressed: () {
                  Navigator.pop(context, _currentPage);
                },
              ),
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.bookTitle,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                  Text(
                    'Page $_currentPage of ${bookPages.length}',
                    style: TextStyle(
                      fontSize: 12,
                      color: textColor.withOpacity(0.7),
                    ),
                  ),
                ],
              ),
              actions: [
                IconButton(
                  icon: Icon(Icons.bookmark_outline, color: textColor),
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Bookmark added'),
                        duration: Duration(seconds: 1),
                      ),
                    );
                  },
                ),
                IconButton(
                  icon: Icon(Icons.settings, color: textColor),
                  onPressed: _showSettingsSheet,
                ),
              ],
            )
          : null,
      body: Stack(
        children: [
          // Main content - PageView
          GestureDetector(
            onTap: () {
              setState(() {
                _showControls = !_showControls;
              });
            },
            child: PageView.builder(
              controller: _pageController,
              onPageChanged: (index) {
                setState(() {
                  _currentPage = index + 1;
                });
              },
              itemCount: bookPages.length,
              itemBuilder: (context, index) {
                return Container(
                  width: double.infinity,
                  height: double.infinity,
                  color: _backgroundColor,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 40, 24, 120),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Actual content
                        Text(
                          bookPages[index],
                          style: TextStyle(
                            fontSize: _fontSize,
                            height: 1.8,
                            color: textColor,
                            letterSpacing: 0.3,
                            fontWeight: FontWeight.w400,
                          ),
                          textAlign: TextAlign.justify,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // Bottom controls overlay
          if (_showControls)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                color: _backgroundColor,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: SafeArea(
                  child: Row(
                    children: [
                      IconButton(
                        icon: Icon(
                          Icons.arrow_back_ios,
                          color: _currentPage > 1
                              ? textColor
                              : textColor.withOpacity(0.3),
                        ),
                        onPressed: _currentPage > 1
                            ? () {
                                _pageController.previousPage(
                                  duration: const Duration(milliseconds: 300),
                                  curve: Curves.easeInOut,
                                );
                              }
                            : null,
                      ),
                      Expanded(
                        child: SliderTheme(
                          data: SliderThemeData(
                            activeTrackColor: const Color(0xFF4A90E2),
                            inactiveTrackColor: textColor.withOpacity(0.2),
                            thumbColor: const Color(0xFF4A90E2),
                          ),
                          child: Slider(
                            value: _currentPage
                                .toDouble()
                                .clamp(1.0, bookPages.length.toDouble()),
                            min: 1,
                            max: bookPages.length.toDouble(),
                            divisions: bookPages.length - 1,
                            onChanged: (value) {
                              _pageController.jumpToPage(value.toInt() - 1);
                            },
                          ),
                        ),
                      ),
                      IconButton(
                        icon: Icon(
                          Icons.arrow_forward_ios,
                          color: _currentPage < bookPages.length
                              ? textColor
                              : textColor.withOpacity(0.3),
                        ),
                        onPressed: _currentPage < bookPages.length
                            ? () {
                                _pageController.nextPage(
                                  duration: const Duration(milliseconds: 300),
                                  curve: Curves.easeInOut,
                                );
                              }
                            : null,
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
