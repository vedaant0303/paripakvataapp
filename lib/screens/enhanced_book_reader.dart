import 'package:flutter/material.dart';
import '../services/book_content_service.dart';
import 'book_reading_screen.dart';

class EnhancedBookReader extends StatefulWidget {
  final Book book;
  final int currentPage;

  const EnhancedBookReader({
    super.key,
    required this.book,
    this.currentPage = 1,
  });

  @override
  State<EnhancedBookReader> createState() => _EnhancedBookReaderState();
}

class _EnhancedBookReaderState extends State<EnhancedBookReader> {
  late int _currentPage;
  late PageController _pageController;
  double _fontSize = 16;
  Color _backgroundColor = const Color(0xFFFFF9E6);
  bool _showControls = true;

  final BookContentService _bookContentService = BookContentService();
  List<String>? _bookPages;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadBookContent();
  }

  Future<void> _loadBookContent() async {
    try {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });

      // Load content from service
      final pages = await _bookContentService.getBookContent(
        bookId: widget.book.id,
        bookTitle: widget.book.title,
        bookAuthor: widget.book.author,
        bookDescription: widget.book.description,
        contentUrl: null, // You can add URL field to Book model
      );

      setState(() {
        _bookPages = pages;
        _isLoading = false;

        // Initialize page controller with clamped value
        _currentPage = widget.currentPage.clamp(1, pages.length);
        _pageController = PageController(initialPage: _currentPage - 1);
      });

      // Save content to database for offline access
      await _bookContentService.saveBookContent(widget.book.id, pages);
    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to load book content: $e';
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_bookPages != null && _currentPage < _bookPages!.length) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _previousPage() {
    if (_currentPage > 1) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _showSettings() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          return Container(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Reading Settings',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),

                // Font size
                const Text('Font Size', style: TextStyle(fontSize: 16)),
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.remove),
                      onPressed: _fontSize > 12
                          ? () {
                              setState(() => _fontSize -= 1);
                              setModalState(() {});
                            }
                          : null,
                    ),
                    Text('${_fontSize.toInt()}',
                        style: const TextStyle(fontSize: 18)),
                    IconButton(
                      icon: const Icon(Icons.add),
                      onPressed: _fontSize < 24
                          ? () {
                              setState(() => _fontSize += 1);
                              setModalState(() {});
                            }
                          : null,
                    ),
                  ],
                ),

                const SizedBox(height: 20),
                const Text('Background Color', style: TextStyle(fontSize: 16)),
                const SizedBox(height: 10),

                // Background color options
                Wrap(
                  spacing: 10,
                  children: [
                    _buildColorOption(
                        'Warm', const Color(0xFFFFF9E6), setModalState),
                    _buildColorOption('White', Colors.white, setModalState),
                    _buildColorOption(
                        'Beige', const Color(0xFFF5F5DC), setModalState),
                    _buildColorOption(
                        'Dark', const Color(0xFF2B2B2B), setModalState),
                  ],
                ),

                const SizedBox(height: 20),

                // Regenerate button
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    _regenerateContent();
                  },
                  icon: const Icon(Icons.refresh),
                  label: const Text('Regenerate with AI'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4A90E2),
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 48),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildColorOption(
      String label, Color color, StateSetter setModalState) {
    final isSelected = _backgroundColor == color;
    return GestureDetector(
      onTap: () {
        setState(() => _backgroundColor = color);
        setModalState(() {});
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: color,
          border: Border.all(
            color: isSelected ? const Color(0xFF4A90E2) : Colors.grey,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: color.computeLuminance() > 0.5 ? Colors.black : Colors.white,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Future<void> _regenerateContent() async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: Card(
          margin: EdgeInsets.all(20),
          child: Padding(
            padding: EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text(
                  'Generating fresh content with AI...\nThis may take a moment.',
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );

    try {
      // Force regeneration by temporarily clearing database
      final newPages = await _bookContentService.getBookContent(
        bookId: widget.book.id,
        bookTitle: widget.book.title,
        bookAuthor: widget.book.author,
        bookDescription: widget.book.description,
      );

      if (mounted) {
        Navigator.pop(context); // Close loading dialog

        setState(() {
          _bookPages = newPages;
          _currentPage = 1;
          _pageController.jumpToPage(0);
        });

        // Save new content
        await _bookContentService.saveBookContent(widget.book.id, newPages);

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✨ Content regenerated successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to regenerate: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: _backgroundColor,
        appBar: AppBar(
          title: Text(widget.book.title),
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
        body: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Loading book content...'),
              SizedBox(height: 8),
              Text(
                'Using Gemini AI to generate content',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
        ),
      );
    }

    if (_errorMessage != null) {
      return Scaffold(
        backgroundColor: _backgroundColor,
        appBar: AppBar(
          title: Text(widget.book.title),
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 64, color: Colors.red),
                const SizedBox(height: 16),
                Text(
                  _errorMessage!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: _loadBookContent,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final bookPages = _bookPages!;
    final textColor = _backgroundColor.computeLuminance() > 0.5
        ? Colors.black87
        : Colors.white;

    return Scaffold(
      backgroundColor: _backgroundColor,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.book.title,
              style: TextStyle(fontSize: 18, color: textColor),
            ),
            Text(
              'Page $_currentPage of ${bookPages.length}',
              style: TextStyle(fontSize: 12, color: textColor.withOpacity(0.7)),
            ),
          ],
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: textColor),
        actions: [
          IconButton(
            icon: const Icon(Icons.bookmark_border),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Bookmark added!')),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: _showSettings,
          ),
        ],
      ),
      body: GestureDetector(
        onTap: () {
          setState(() {
            _showControls = !_showControls;
          });
        },
        child: Stack(
          children: [
            // Page content
            PageView.builder(
              controller: _pageController,
              itemCount: bookPages.length,
              onPageChanged: (index) {
                setState(() {
                  _currentPage = index + 1;
                });
              },
              itemBuilder: (context, index) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 80),
                  child: Text(
                    bookPages[index],
                    style: TextStyle(
                      fontSize: _fontSize,
                      height: 1.8,
                      color: textColor,
                    ),
                    textAlign: TextAlign.justify,
                  ),
                );
              },
            ),

            // Controls overlay
            if (_showControls) ...[
              // Navigation buttons
              Positioned(
                left: 0,
                top: 0,
                bottom: 80,
                child: Container(
                  width: 60,
                  color: Colors.transparent,
                  child: Center(
                    child: IconButton(
                      icon: Icon(
                        Icons.arrow_back_ios,
                        color: textColor.withOpacity(0.5),
                      ),
                      onPressed: _currentPage > 1 ? _previousPage : null,
                    ),
                  ),
                ),
              ),
              Positioned(
                right: 0,
                top: 0,
                bottom: 80,
                child: Container(
                  width: 60,
                  color: Colors.transparent,
                  child: Center(
                    child: IconButton(
                      icon: Icon(
                        Icons.arrow_forward_ios,
                        color: textColor.withOpacity(0.5),
                      ),
                      onPressed:
                          _currentPage < bookPages.length ? _nextPage : null,
                    ),
                  ),
                ),
              ),

              // Bottom slider
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  decoration: BoxDecoration(
                    color: _backgroundColor.withOpacity(0.95),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, -2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Text(
                        '1',
                        style: TextStyle(color: textColor.withOpacity(0.7)),
                      ),
                      Expanded(
                        child: Slider(
                          value: _currentPage
                              .toDouble()
                              .clamp(1.0, bookPages.length.toDouble()),
                          min: 1,
                          max: bookPages.length.toDouble(),
                          divisions: bookPages.length - 1,
                          label: 'Page $_currentPage',
                          onChanged: (value) {
                            final page = value.toInt();
                            setState(() {
                              _currentPage = page;
                            });
                            _pageController.jumpToPage(page - 1);
                          },
                        ),
                      ),
                      Text(
                        '${bookPages.length}',
                        style: TextStyle(color: textColor.withOpacity(0.7)),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
