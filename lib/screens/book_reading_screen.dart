import 'package:flutter/material.dart';
import '../widgets/custom_app_bar.dart';
import 'book_reader_view.dart';

enum ReadingStatus { currentlyReading, wantToRead, completed }

class Book {
  final String id;
  final String title;
  final String author;
  final String category;
  final String description;
  final double rating;
  final int totalPages;
  final String? coverImage;
  int pagesRead;
  ReadingStatus status;
  bool isFavorite;
  String? notes;

  Book({
    required this.id,
    required this.title,
    required this.author,
    required this.category,
    required this.description,
    required this.rating,
    required this.totalPages,
    this.coverImage,
    this.pagesRead = 0,
    this.status = ReadingStatus.wantToRead,
    this.isFavorite = false,
    this.notes,
  });

  double get progress => totalPages > 0 ? (pagesRead / totalPages) : 0.0;
  int get pagesRemaining => totalPages - pagesRead;
}

class BooksData {
  static List<Book> getBooks() {
    return [
      // Women's Health
      Book(
        id: 'wh1',
        title: 'The Woman\'s Guide to Health',
        author: 'Dr. Sarah Johnson',
        category: 'Women\'s Health',
        description:
            'Comprehensive guide to women\'s health covering all life stages, from puberty to menopause. Includes nutrition, fitness, and preventive care.',
        rating: 4.8,
        totalPages: 350,
        pagesRead: 120,
        status: ReadingStatus.currentlyReading,
        coverImage:
            'https://images.unsplash.com/photo-1544947950-fa07a98d237f?w=400',
      ),
      Book(
        id: 'wh2',
        title: 'Hormonal Balance',
        author: 'Dr. Emily Watson',
        category: 'Women\'s Health',
        description:
            'Understanding and managing hormones naturally through diet, lifestyle, and holistic approaches.',
        rating: 4.6,
        totalPages: 280,
        coverImage:
            'https://images.unsplash.com/photo-1532012197267-da84d127e765?w=400',
      ),
      Book(
        id: 'wh3',
        title: 'Women\'s Wellness Encyclopedia',
        author: 'Dr. Maya Patel',
        category: 'Women\'s Health',
        description:
            'A complete reference for women\'s physical and emotional health, with evidence-based advice.',
        rating: 4.9,
        totalPages: 450,
        pagesRead: 450,
        status: ReadingStatus.completed,
        coverImage:
            'https://images.unsplash.com/photo-1505682634904-d7c8d95cdc50?w=400',
      ),

      // Mental Wellness
      Book(
        id: 'mw1',
        title: 'Mindful Living',
        author: 'Jennifer Lee',
        category: 'Mental Wellness',
        description:
            'Practical techniques for reducing stress, anxiety, and cultivating inner peace through mindfulness.',
        rating: 4.7,
        totalPages: 240,
        pagesRead: 80,
        status: ReadingStatus.currentlyReading,
        coverImage:
            'https://images.unsplash.com/photo-1499209974431-9dddcece7f88?w=400',
      ),
      Book(
        id: 'mw2',
        title: 'The Anxiety Toolkit',
        author: 'Dr. Robert Chen',
        category: 'Mental Wellness',
        description:
            'Evidence-based strategies to manage anxiety and build emotional resilience.',
        rating: 4.5,
        totalPages: 320,
        coverImage:
            'https://images.unsplash.com/photo-1506880018603-83d5b814b5a6?w=400',
      ),
      Book(
        id: 'mw3',
        title: 'Emotional Intelligence',
        author: 'Daniel Goldman',
        category: 'Mental Wellness',
        description:
            'Understanding and developing emotional intelligence for better relationships and mental health.',
        rating: 4.8,
        totalPages: 380,
        isFavorite: true,
        coverImage:
            'https://images.unsplash.com/photo-1512820790803-83ca734da794?w=400',
      ),

      // Self-Help
      Book(
        id: 'sh1',
        title: 'The Power Within',
        author: 'Lisa Anderson',
        category: 'Self-Help',
        description:
            'Discover your inner strength and transform your life through positive thinking and action.',
        rating: 4.4,
        totalPages: 290,
        coverImage:
            'https://images.unsplash.com/photo-1516979187457-637abb4f9353?w=400',
      ),
      Book(
        id: 'sh2',
        title: 'Habits for Success',
        author: 'James Clear',
        category: 'Self-Help',
        description:
            'Build better habits and break bad ones through proven psychological techniques.',
        rating: 4.9,
        totalPages: 310,
        pagesRead: 155,
        status: ReadingStatus.currentlyReading,
        isFavorite: true,
        coverImage:
            'https://images.unsplash.com/photo-1457369804613-52c61a468e7d?w=400',
      ),

      // Parenting
      Book(
        id: 'p1',
        title: 'Peaceful Parenting',
        author: 'Dr. Laura Markham',
        category: 'Parenting',
        description:
            'Raise confident, caring children through connection rather than control.',
        rating: 4.7,
        totalPages: 340,
        coverImage:
            'https://images.unsplash.com/photo-1476703993599-0035a21b17a9?w=400',
      ),
      Book(
        id: 'p2',
        title: 'The Whole-Brain Child',
        author: 'Dr. Daniel Siegel',
        category: 'Parenting',
        description:
            'Revolutionary strategies to nurture your child\'s developing mind.',
        rating: 4.8,
        totalPages: 220,
        pagesRead: 220,
        status: ReadingStatus.completed,
        coverImage:
            'https://images.unsplash.com/photo-1503454537195-1dcabb73ffb9?w=400',
      ),

      // Nutrition
      Book(
        id: 'n1',
        title: 'Nutrition Essentials',
        author: 'Dr. Michael Greger',
        category: 'Nutrition',
        description:
            'Evidence-based guide to optimal nutrition for health and longevity.',
        rating: 4.6,
        totalPages: 400,
        coverImage:
            'https://images.unsplash.com/photo-1490645935967-10de6ba17061?w=400',
      ),
      Book(
        id: 'n2',
        title: 'Healthy Eating for Women',
        author: 'Nutritionist Emma Davis',
        category: 'Nutrition',
        description:
            'Customized nutrition plans for women at different life stages.',
        rating: 4.5,
        totalPages: 260,
        coverImage:
            'https://images.unsplash.com/photo-1498837167922-ddd27525d352?w=400',
      ),
    ];
  }

  static List<String> getCategories() {
    return [
      'All Books',
      'Women\'s Health',
      'Mental Wellness',
      'Self-Help',
      'Parenting',
      'Nutrition',
    ];
  }

  static Color getCategoryColor(String category) {
    switch (category) {
      case 'All Books':
        return const Color(0xFF4DB6AC);
      case 'Women\'s Health':
        return const Color(0xFFFF69B4);
      case 'Mental Wellness':
        return const Color(0xFFBA68C8);
      case 'Self-Help':
        return const Color(0xFF64B5F6);
      case 'Parenting':
        return const Color(0xFFFFB74D);
      case 'Nutrition':
        return const Color(0xFF81C784);
      default:
        return const Color(0xFF4DB6AC);
    }
  }
}

class BookReadingScreen extends StatefulWidget {
  const BookReadingScreen({super.key});

  @override
  State<BookReadingScreen> createState() => _BookReadingScreenState();
}

class _BookReadingScreenState extends State<BookReadingScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _selectedCategory = 'All Books';
  final List<Book> _books = BooksData.getBooks();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this, initialIndex: 0);
    // Add listener to rebuild when tab changes
    _tabController.addListener(() {
      if (_tabController.indexIsChanging) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<Book> get _filteredBooks {
    var books = _books;

    print('DEBUG: Total books: ${books.length}');
    print('DEBUG: Selected category: $_selectedCategory');
    print('DEBUG: Current tab index: ${_tabController.index}');

    // Filter by category
    if (_selectedCategory != 'All Books') {
      books =
          books.where((book) => book.category == _selectedCategory).toList();
      print('DEBUG: After category filter: ${books.length} books');
    }

    // Filter by tab
    final currentTab = _tabController.index;
    switch (currentTab) {
      case 1: // Currently Reading
        books = books
            .where((b) => b.status == ReadingStatus.currentlyReading)
            .toList();
        print('DEBUG: Currently Reading books: ${books.length}');
        break;
      case 2: // Want to Read
        books =
            books.where((b) => b.status == ReadingStatus.wantToRead).toList();
        print('DEBUG: Want to Read books: ${books.length}');
        break;
      case 3: // Completed
        books =
            books.where((b) => b.status == ReadingStatus.completed).toList();
        print('DEBUG: Completed books: ${books.length}');
        break;
      case 4: // Favorites
        books = books.where((b) => b.isFavorite).toList();
        print('DEBUG: Favorite books: ${books.length}');
        break;
      default: // All Books
        print('DEBUG: Showing all books: ${books.length}');
        break;
    }

    return books;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          const CustomAppBar(customTitle: 'Book Reading'),

          // Header Section
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFB2DFDB), Color(0xFF4DB6AC)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF4DB6AC).withValues(alpha: 0.3),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.menu_book,
                          color: Colors.white, size: 32),
                    ),
                    const SizedBox(width: 16),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Your Reading Library',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Track your reading journey',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _buildReadingStats(),
              ],
            ),
          ),

          // Category Filter
          Container(
            height: 50,
            margin: const EdgeInsets.symmetric(vertical: 12),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: BooksData.getCategories().length,
              itemBuilder: (context, index) {
                final category = BooksData.getCategories()[index];
                final isSelected = _selectedCategory == category;
                final categoryColor = BooksData.getCategoryColor(category);
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(category),
                    selected: isSelected,
                    onSelected: (bool value) {
                      setState(() => _selectedCategory = category);
                    },
                    selectedColor: categoryColor,
                    backgroundColor: Colors.grey.shade200,
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : Colors.black87,
                      fontWeight:
                          isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                );
              },
            ),
          ),

          // Tab Bar
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: TabBar(
              controller: _tabController,
              onTap: (_) => setState(() {}),
              indicator: BoxDecoration(
                color: const Color(0xFF4DB6AC),
                borderRadius: BorderRadius.circular(12),
              ),
              labelColor: Colors.white,
              unselectedLabelColor: Colors.black54,
              dividerColor: Colors.transparent,
              tabs: const [
                Tab(text: 'All'),
                Tab(text: 'Reading'),
                Tab(text: 'Want to Read'),
                Tab(text: 'Completed'),
                Tab(text: 'Favorites'),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Books List
          Expanded(
            child: _filteredBooks.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _filteredBooks.length,
                    itemBuilder: (context, index) {
                      return _buildBookCard(_filteredBooks[index]);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildReadingStats() {
    final currentlyReading =
        _books.where((b) => b.status == ReadingStatus.currentlyReading).length;
    final completed =
        _books.where((b) => b.status == ReadingStatus.completed).length;
    final wantToRead =
        _books.where((b) => b.status == ReadingStatus.wantToRead).length;
    final favorites = _books.where((b) => b.isFavorite).length;

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: _buildStatItem('Currently Reading',
                  currentlyReading.toString(), Icons.auto_stories),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildStatItem(
                  'Completed', completed.toString(), Icons.check_circle),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildStatItem(
                  'Want to Read', wantToRead.toString(), Icons.bookmark),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.favorite, color: Colors.red.shade200, size: 22),
              const SizedBox(width: 8),
              Text(
                'Favorites: $favorites',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: Colors.white, size: 22),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              color: Colors.white70,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildBookCard(Book book) {
    final categoryColor = BooksData.getCategoryColor(book.category);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: InkWell(
        onTap: () => _showBookDetails(book),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Book Cover
              Container(
                width: 80,
                height: 120,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(
                      color: categoryColor.withValues(alpha: 0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: book.coverImage != null
                      ? Image.network(
                          book.coverImage!,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    categoryColor.withValues(alpha: 0.7),
                                    categoryColor,
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                              ),
                              child: const Center(
                                child: Icon(Icons.menu_book,
                                    color: Colors.white, size: 40),
                              ),
                            );
                          },
                        )
                      : Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                categoryColor.withValues(alpha: 0.7),
                                categoryColor,
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                          ),
                          child: const Center(
                            child: Icon(Icons.menu_book,
                                color: Colors.white, size: 40),
                          ),
                        ),
                ),
              ),

              const SizedBox(width: 16),

              // Book Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            book.title,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        IconButton(
                          onPressed: () {
                            setState(() => book.isFavorite = !book.isFavorite);
                          },
                          icon: Icon(
                            book.isFavorite
                                ? Icons.favorite
                                : Icons.favorite_border,
                            color: book.isFavorite ? Colors.red : Colors.grey,
                            size: 20,
                          ),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      book.author,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: categoryColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                            color: categoryColor.withValues(alpha: 0.3)),
                      ),
                      child: Text(
                        book.category,
                        style: TextStyle(
                          fontSize: 11,
                          color: categoryColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(Icons.star, color: Colors.amber, size: 16),
                        const SizedBox(width: 4),
                        Text(
                          book.rating.toString(),
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Icon(Icons.book, color: Colors.grey.shade600, size: 16),
                        const SizedBox(width: 4),
                        Text(
                          '${book.totalPages} pages',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                    if (book.status == ReadingStatus.currentlyReading) ...[
                      const SizedBox(height: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '${(book.progress * 100).toInt()}% complete',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade700,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              Text(
                                '${book.pagesRead}/${book.totalPages}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: book.progress,
                              backgroundColor: Colors.grey.shade200,
                              valueColor: AlwaysStoppedAnimation(categoryColor),
                              minHeight: 6,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    final isFavoritesTab = _tabController.index == 4;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            isFavoritesTab ? Icons.favorite_border : Icons.book_outlined,
            size: 80,
            color: Colors.grey.shade300,
          ),
          const SizedBox(height: 16),
          Text(
            isFavoritesTab ? 'No favorite books yet' : 'No books found',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            isFavoritesTab
                ? 'Tap the heart icon on books to add them to favorites'
                : 'Try selecting a different category',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  void _showBookDetails(Book book) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (context, scrollController) {
          return Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: ListView(
              controller: scrollController,
              padding: const EdgeInsets.all(24),
              children: [
                // Handle Bar
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Book Cover Image
                if (book.coverImage != null)
                  Center(
                    child: Container(
                      width: 160,
                      height: 240,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.2),
                            blurRadius: 15,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                          book.coverImage!,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    BooksData.getCategoryColor(book.category)
                                        .withValues(alpha: 0.7),
                                    BooksData.getCategoryColor(book.category),
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                              ),
                              child: const Center(
                                child: Icon(Icons.menu_book,
                                    color: Colors.white, size: 60),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                if (book.coverImage != null) const SizedBox(height: 24),

                // Book Title
                Text(
                  book.title,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'by ${book.author}',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 16),

                // Rating and Pages
                Row(
                  children: [
                    Icon(Icons.star, color: Colors.amber, size: 20),
                    const SizedBox(width: 4),
                    Text(
                      book.rating.toString(),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Icon(Icons.book, color: Colors.grey.shade600, size: 20),
                    const SizedBox(width: 4),
                    Text(
                      '${book.totalPages} pages',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Description
                const Text(
                  'Description',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  book.description,
                  style: TextStyle(
                    fontSize: 15,
                    height: 1.6,
                    color: Colors.grey.shade700,
                  ),
                ),
                const SizedBox(height: 24),

                // Reading Progress (if currently reading)
                if (book.status == ReadingStatus.currentlyReading) ...[
                  const Text(
                    'Reading Progress',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildProgressUpdater(book),
                  const SizedBox(height: 24),
                ],

                // Status Buttons
                const Text(
                  'Reading Status',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _buildStatusChip(
                      book,
                      'Currently Reading',
                      ReadingStatus.currentlyReading,
                      Icons.auto_stories,
                    ),
                    _buildStatusChip(
                      book,
                      'Want to Read',
                      ReadingStatus.wantToRead,
                      Icons.bookmark,
                    ),
                    _buildStatusChip(
                      book,
                      'Completed',
                      ReadingStatus.completed,
                      Icons.check_circle,
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Start Reading Button
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      Navigator.pop(context); // Close modal
                      final updatedPage = await Navigator.push<int>(
                        context,
                        MaterialPageRoute(
                          builder: (context) => BookReaderView(
                            bookTitle: book.title,
                            bookAuthor: book.author,
                            currentPage:
                                book.pagesRead > 0 ? book.pagesRead : 1,
                            totalPages: book.totalPages,
                          ),
                        ),
                      );

                      // Update pages read if returned from reader
                      if (updatedPage != null) {
                        setState(() {
                          book.pagesRead = updatedPage;
                          if (updatedPage >= book.totalPages) {
                            book.status = ReadingStatus.completed;
                          } else if (updatedPage > 0) {
                            book.status = ReadingStatus.currentlyReading;
                          }
                        });
                      }
                    },
                    icon: Icon(
                      book.status == ReadingStatus.currentlyReading
                          ? Icons.menu_book
                          : Icons.play_arrow,
                      size: 24,
                    ),
                    label: Text(
                      book.status == ReadingStatus.currentlyReading
                          ? 'Continue Reading'
                          : 'Start Reading',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF4A90E2),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 2,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildProgressUpdater(Book book) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Pages Read:',
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.grey.shade700,
                ),
              ),
              Text(
                '${book.pagesRead} / ${book.totalPages}',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: book.progress,
              backgroundColor: Colors.grey.shade200,
              valueColor: AlwaysStoppedAnimation(
                  BooksData.getCategoryColor(book.category)),
              minHeight: 8,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ElevatedButton.icon(
                onPressed: book.pagesRead > 0
                    ? () {
                        setState(() {
                          book.pagesRead =
                              (book.pagesRead - 10).clamp(0, book.totalPages);
                          Navigator.pop(context);
                        });
                      }
                    : null,
                icon: const Icon(Icons.remove, size: 18),
                label: const Text('-10'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red.shade100,
                  foregroundColor: Colors.red.shade700,
                ),
              ),
              ElevatedButton.icon(
                onPressed: book.pagesRead < book.totalPages
                    ? () {
                        setState(() {
                          book.pagesRead =
                              (book.pagesRead + 10).clamp(0, book.totalPages);
                          if (book.pagesRead >= book.totalPages) {
                            book.status = ReadingStatus.completed;
                          }
                          Navigator.pop(context);
                        });
                      }
                    : null,
                icon: const Icon(Icons.add, size: 18),
                label: const Text('+10'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green.shade100,
                  foregroundColor: Colors.green.shade700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusChip(
      Book book, String label, ReadingStatus status, IconData icon) {
    final isSelected = book.status == status;
    final categoryColor = BooksData.getCategoryColor(book.category);

    return FilterChip(
      selected: isSelected,
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16),
          const SizedBox(width: 6),
          Text(label),
        ],
      ),
      onSelected: (selected) {
        setState(() {
          book.status = status;
          if (status == ReadingStatus.completed &&
              book.pagesRead < book.totalPages) {
            book.pagesRead = book.totalPages;
          } else if (status != ReadingStatus.currentlyReading &&
              book.pagesRead > 0 &&
              book.pagesRead < book.totalPages) {
            book.pagesRead = 0;
          }
          Navigator.pop(context);
        });
      },
      selectedColor: categoryColor.withValues(alpha: 0.2),
      checkmarkColor: categoryColor,
      backgroundColor: Colors.grey.shade100,
    );
  }
}
