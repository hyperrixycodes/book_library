import 'package:shared_preferences/shared_preferences.dart';
import '../models/book_model.dart';

/// Repository class responsible for managing book data and persistence.
/// 
/// This class follows the Repository pattern, separating data access logic
/// from business logic. It handles:
/// - Book data storage (currently hardcoded, but can be extended to API/DB)
/// - Favorite books persistence using SharedPreferences
/// - Error handling for data operations
class BookRepository {
  /// SharedPreferences key for storing favorite book IDs
  static const String _kFavoritesKey = 'favorite_book_ids';
  
  /// SharedPreferences key for storing custom books
  static const String _kBooksKey = 'custom_books';

  /// Internal list of all books in the library
  /// In a production app, this would be loaded from an API or database
  // ignore: prefer_final_fields
  List<Book> _allBooks = [
    Book(
      id: '1',
      title: 'The Great Gatsby',
      author: 'F. Scott Fitzgerald',
      description: 'A classic novel about the American Dream, wealth, and love in the 1920s. '
          'Set in the Jazz Age, it follows Nick Carraway\'s observations of his mysterious neighbor, '
          'Jay Gatsby, and his obsession with Daisy Buchanan.',
      imageUrl: 'https://covers.openlibrary.org/b/id/8159161-L.jpg',
    ),
    Book(
      id: '2',
      title: '1984',
      author: 'George Orwell',
      description: 'A dystopian novel about totalitarianism, surveillance, and the loss of individuality. '
          'Winston Smith works for the Party and begins to question the system, leading to dangerous consequences.',
      imageUrl: 'https://covers.openlibrary.org/b/id/7222246-L.jpg',
    ),
    Book(
      id: '3',
      title: 'The Hobbit',
      author: 'J.R.R. Tolkien',
      description: 'An adventurous tale of Bilbo Baggins and his journey with dwarves to reclaim treasure '
          'from the dragon Smaug. A prequel to The Lord of the Rings trilogy.',
      imageUrl: 'https://covers.openlibrary.org/b/id/6979861-L.jpg',
    ),
    Book(
      id: '4',
      title: 'To Kill a Mockingbird',
      author: 'Harper Lee',
      description: 'A coming-of-age story set in the American South during the 1930s. '
          'Scout Finch narrates her experiences as her father, Atticus, defends a Black man accused of rape.',
      imageUrl: 'https://covers.openlibrary.org/b/id/8305127-L.jpg',
    ),
    Book(
      id: '5',
      title: 'Pride and Prejudice',
      author: 'Jane Austen',
      description: 'A romantic novel about Elizabeth Bennet and Mr. Darcy, exploring themes of love, '
          'class, and social expectations in 19th-century England.',
      imageUrl: 'https://covers.openlibrary.org/b/id/8305128-L.jpg',
    ),
    Book(
      id: '6',
      title: 'The Catcher in the Rye',
      author: 'J.D. Salinger',
      description: 'A controversial novel following Holden Caulfield, a teenager expelled from prep school, '
          'as he navigates New York City and grapples with adulthood and alienation.',
      imageUrl: 'https://covers.openlibrary.org/b/id/7222245-L.jpg',
    ),
  ];

  /// Retrieves all books from the repository.
  /// 
  /// Loads favorite status and custom books from SharedPreferences before returning.
  /// Returns a list of Book objects with their favorite status restored.
  /// 
  /// Throws an exception if data loading fails.
  Future<List<Book>> getBooks() async {
    try {
      await _loadCustomBooks();
      await _loadFavorites();
      return List<Book>.from(_allBooks); // Return a copy to prevent external modification
    } catch (e) {
      // Log error in production, return books without favorites loaded
      return List<Book>.from(_allBooks);
    }
  }
  
  /// Loads custom books from SharedPreferences and adds them to the book list.
  /// 
  /// Custom books are stored as JSON strings and merged with default books.
  /// Also loads modified default books if they exist.
  Future<void> _loadCustomBooks() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Load modified default books first (if any)
      final modifiedDefaultsJson = prefs.getStringList('modified_default_books') ?? [];
      for (var jsonString in modifiedDefaultsJson) {
        try {
          final parts = jsonString.split('|');
          if (parts.length >= 5) {
            final book = Book(
              id: parts[0],
              title: parts[1],
              author: parts[2],
              description: parts[3],
              imageUrl: parts[4],
            );
            // Replace default book if it exists
            final index = _allBooks.indexWhere((b) => b.id == book.id);
            if (index != -1) {
              _allBooks[index] = book;
            }
          }
        } catch (e) {
          continue;
        }
      }
      
      // Load custom books (non-default)
      final customBooksJson = prefs.getStringList(_kBooksKey) ?? [];
      for (var jsonString in customBooksJson) {
        try {
          // Parse JSON string to Book object
          // Format: "id|title|author|description|imageUrl"
          final parts = jsonString.split('|');
          if (parts.length >= 5) {
            final book = Book(
              id: parts[0],
              title: parts[1],
              author: parts[2],
              description: parts[3],
              imageUrl: parts[4],
            );
            // Only add if not already in list (by ID)
            if (!_allBooks.any((b) => b.id == book.id)) {
              _allBooks.add(book);
            }
          }
        } catch (e) {
          // Skip invalid entries
          continue;
        }
      }
    } catch (e) {
      // If loading fails, continue with default books
    }
  }
  
  /// Saves a custom book to SharedPreferences.
  /// 
  /// Adds the book to the internal list and persists it.
  /// [book] - The book to add
  Future<void> addBook(Book book) async {
    try {
      // Check if book with same ID already exists
      if (_allBooks.any((b) => b.id == book.id)) {
        throw Exception('Book with ID ${book.id} already exists');
      }
      
      _allBooks.add(book);
      await _saveCustomBooks();
    } catch (e) {
      rethrow;
    }
  }
  
  /// Updates an existing book in the library.
  /// 
  /// All books can be updated, including default books.
  /// [book] - The book with updated information
  /// Throws an exception if the book is not found
  Future<void> updateBook(Book book) async {
    try {
      final index = _allBooks.indexWhere((b) => b.id == book.id);
      if (index == -1) {
        throw Exception('Book with id ${book.id} not found');
      }
      
      _allBooks[index] = book;
      await _saveAllBooks(); // Save all books including modified defaults
    } catch (e) {
      rethrow;
    }
  }
  
  /// Saves all custom books to SharedPreferences.
  /// 
  /// Stores books that are not in the default list.
  Future<void> _saveCustomBooks() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      const defaultIds = ['1', '2', '3', '4', '5', '6']; // Default book IDs
      
      final customBooks = _allBooks
          .where((b) => !defaultIds.contains(b.id))
          .map((b) => '${b.id}|${b.title}|${b.author}|${b.description}|${b.imageUrl}')
          .toList();
      
      await prefs.setStringList(_kBooksKey, customBooks);
    } catch (e) {
      rethrow;
    }
  }
  
  /// Saves all books (including modified defaults) to SharedPreferences.
  /// 
  /// This allows default books to be edited and deleted.
  Future<void> _saveAllBooks() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      const defaultIds = ['1', '2', '3', '4', '5', '6'];
      
      // Save custom books (non-default)
      final customBooks = _allBooks
          .where((b) => !defaultIds.contains(b.id))
          .map((b) => '${b.id}|${b.title}|${b.author}|${b.description}|${b.imageUrl}')
          .toList();
      await prefs.setStringList(_kBooksKey, customBooks);
      
      // Save modified default books
      final modifiedDefaults = _allBooks
          .where((b) => defaultIds.contains(b.id))
          .map((b) => '${b.id}|${b.title}|${b.author}|${b.description}|${b.imageUrl}')
          .toList();
      await prefs.setStringList('modified_default_books', modifiedDefaults);
    } catch (e) {
      rethrow;
    }
  }
  
  /// Generates a unique ID for a new book.
  /// 
  /// Uses timestamp to ensure uniqueness.
  String generateBookId() {
    return DateTime.now().millisecondsSinceEpoch.toString();
  }
  
  /// Checks if a book is a default book.
  /// 
  /// [bookId] - The ID of the book to check
  /// Returns true if the book is a default book
  bool isDefaultBook(String bookId) {
    const defaultIds = ['1', '2', '3', '4', '5', '6'];
    return defaultIds.contains(bookId);
  }
  
  /// Deletes a book from the library.
  /// 
  /// All books can be deleted, including default books.
  /// [bookId] - The ID of the book to delete
  /// Throws an exception if the book is not found
  Future<void> deleteBook(String bookId) async {
    try {
      final index = _allBooks.indexWhere((b) => b.id == bookId);
      if (index == -1) {
        throw Exception('Book with id $bookId not found');
      }
      
      _allBooks.removeAt(index);
      await _saveAllBooks(); // Save all books including defaults
    } catch (e) {
      rethrow;
    }
  }

  /// Loads favorite book IDs from SharedPreferences and updates book objects.
  /// 
  /// This method reads persisted favorite IDs and updates the isFavorite
  /// property of corresponding books in the _allBooks list.
  Future<void> _loadFavorites() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final favIds = prefs.getStringList(_kFavoritesKey) ?? [];
      
      for (var book in _allBooks) {
        book.isFavorite = favIds.contains(book.id);
      }
    } catch (e) {
      // If loading fails, all books will have isFavorite = false (default)
      // This is acceptable behavior - favorites will be lost but app continues
    }
  }

  /// Saves the current favorite book IDs to SharedPreferences.
  /// 
  /// Persists the IDs of all books marked as favorite for future app sessions.
  /// 
  /// Throws an exception if saving fails.
  Future<void> saveFavorites() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final favIds = _allBooks
          .where((b) => b.isFavorite)
          .map((b) => b.id)
          .toList();
      await prefs.setStringList(_kFavoritesKey, favIds);
    } catch (e) {
      // Log error in production
      // Favorites won't be saved, but app continues to function
      rethrow;
    }
  }

  /// Toggles the favorite status of a book by its ID.
  /// 
  /// Finds the book with the given [bookId] and toggles its favorite status,
  /// then persists the change to SharedPreferences.
  /// 
  /// Throws an exception if book is not found or saving fails.
  Future<void> toggleFavorite(String bookId) async {
    try {
      final book = _allBooks.firstWhere(
        (b) => b.id == bookId,
        orElse: () => throw Exception('Book with id $bookId not found'),
      );
      book.isFavorite = !book.isFavorite;
      await saveFavorites();
    } catch (e) {
      rethrow;
    }
  }

  /// Searches books by title (case-insensitive).
  /// 
  /// Returns a list of books whose titles contain the [query] string.
  /// Returns all books if query is empty or null.
  List<Book> searchBooks(String? query) {
    if (query == null || query.trim().isEmpty) {
      return List<Book>.from(_allBooks);
    }
    
    final lowerQuery = query.toLowerCase().trim();
    return _allBooks
        .where((book) => book.title.toLowerCase().contains(lowerQuery))
        .toList();
  }
}