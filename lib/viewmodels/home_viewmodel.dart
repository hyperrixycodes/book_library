import 'package:flutter/material.dart';
import '../models/book_model.dart';
import '../repositories/book_repository.dart';

/// ViewModel for the Home screen following MVVM architecture pattern.
/// 
/// This class manages the state and business logic for the home screen:
/// - Loading and displaying books
/// - Searching books by title
/// - Managing favorite books
/// - Error handling and state management
/// 
/// Uses ChangeNotifier to notify UI of state changes, following
/// the Observer pattern for reactive UI updates.
class HomeViewModel extends ChangeNotifier {
  /// Repository instance for data operations
  final BookRepository _repository = BookRepository();

  /// All books loaded from repository
  List<Book> _allBooks = [];
  
  /// Filtered books based on search query
  List<Book> _foundBooks = [];
  
  /// Loading state indicator
  bool _isLoading = true;
  
  /// Error message if any operation fails
  String? _errorMessage;
  
  /// Current search query
  String _searchQuery = '';
  
  /// Whether to show only favorite books
  bool _showFavoritesOnly = false;

  /// Getter for filtered books (read-only)
  List<Book> get foundBooks => List<Book>.from(_foundBooks);
  
  /// Getter for all books (read-only)
  List<Book> get allBooks => List<Book>.from(_allBooks);
  
  /// Getter for favorite books only (read-only)
  List<Book> get favoriteBooks => List<Book>.from(
    _allBooks.where((b) => b.isFavorite).toList(),
  );
  
  /// Getter for loading state
  bool get isLoading => _isLoading;
  
  /// Getter for error message
  String? get errorMessage => _errorMessage;
  
  /// Getter for current search query
  String get searchQuery => _searchQuery;
  
  /// Getter for favorite books count
  int get favoriteCount => _allBooks.where((b) => b.isFavorite).length;
  
  /// Getter for whether showing favorites only
  bool get showFavoritesOnly => _showFavoritesOnly;

  /// Constructor that initializes the ViewModel and loads books
  HomeViewModel() {
    loadBooks();
  }

  /// Loads all books from the repository.
  /// 
  /// Sets loading state, fetches books, and updates the UI.
  /// Handles errors gracefully by setting error message.
  Future<void> loadBooks() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    
    try {
      _allBooks = await _repository.getBooks();
      _applyFilters(); // Apply current filters after loading
      _errorMessage = null;
    } catch (e) {
      _errorMessage = 'Failed to load books: ${e.toString()}';
      _allBooks = [];
      _foundBooks = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Searches books by title using the provided query.
  /// 
  /// Updates the filtered books list based on the search query.
  /// Empty query shows all books. Search is case-insensitive.
  /// Respects the favorites filter if active.
  /// 
  /// [query] - The search string to filter books by title
  void searchBooks(String query) {
    _searchQuery = query;
    _applyFilters();
    notifyListeners();
  }

  /// Clears the current search query and shows all books.
  void clearSearch() {
    _searchQuery = '';
    _applyFilters();
    notifyListeners();
  }
  
  /// Toggles the favorites-only filter.
  /// 
  /// When enabled, only shows books marked as favorite.
  /// When disabled, shows all books (respecting search query).
  void toggleFavoritesFilter() {
    _showFavoritesOnly = !_showFavoritesOnly;
    _applyFilters();
    notifyListeners();
  }
  
  /// Sets the favorites filter state.
  /// 
  /// [showOnly] - Whether to show only favorites
  void setFavoritesFilter(bool showOnly) {
    _showFavoritesOnly = showOnly;
    _applyFilters();
    notifyListeners();
  }
  
  /// Applies all active filters (search and favorites) to the book list.
  /// 
  /// This method combines search query filtering with favorites filtering.
  void _applyFilters() {
    List<Book> filtered = List<Book>.from(_allBooks);
    
    // Apply favorites filter
    if (_showFavoritesOnly) {
      filtered = filtered.where((b) => b.isFavorite).toList();
    }
    
    // Apply search filter
    if (_searchQuery.trim().isNotEmpty) {
      filtered = filtered
          .where((book) => book.title
              .toLowerCase()
              .contains(_searchQuery.toLowerCase().trim()))
          .toList();
    }
    
    _foundBooks = filtered;
  }

  /// Toggles the favorite status of a book.
  /// 
  /// Updates both the repository and local state to keep UI in sync.
  /// Handles errors gracefully.
  /// 
  /// [book] - The book to toggle favorite status for
  Future<void> toggleFavorite(Book book) async {
    try {
      await _repository.toggleFavorite(book.id);
      
      // Update local lists to reflect the change
      final allIndex = _allBooks.indexWhere((b) => b.id == book.id);
      if (allIndex != -1) {
        _allBooks[allIndex].isFavorite = !_allBooks[allIndex].isFavorite;
      }
      
      final foundIndex = _foundBooks.indexWhere((b) => b.id == book.id);
      if (foundIndex != -1) {
        _foundBooks[foundIndex].isFavorite = !_foundBooks[foundIndex].isFavorite;
      }
      
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to update favorite: ${e.toString()}';
      notifyListeners();
    }
  }

  /// Gets a book by its ID from the current book lists.
  /// 
  /// Searches in foundBooks first, then allBooks.
  /// Returns null if not found.
  Book? getBookById(String id) {
    try {
      return _foundBooks.firstWhere((b) => b.id == id);
    } catch (e) {
      try {
        return _allBooks.firstWhere((b) => b.id == id);
      } catch (e) {
        return null;
      }
    }
  }
  
  /// Generates a unique book ID.
  /// 
  /// Delegates to the repository's ID generation method.
  String generateBookId() {
    return _repository.generateBookId();
  }
  
  /// Adds a new book to the library.
  /// 
  /// Saves the book to the repository and refreshes the book list.
  /// [book] - The book to add
  Future<void> addBook(Book book) async {
    try {
      await _repository.addBook(book);
      await loadBooks(); // Reload to include the new book
    } catch (e) {
      _errorMessage = 'Failed to add book: ${e.toString()}';
      notifyListeners();
      rethrow;
    }
  }
  
  /// Checks if a book is a default book.
  /// 
  /// [bookId] - The ID of the book to check
  /// Returns true if the book is a default book
  bool isDefaultBook(String bookId) {
    return _repository.isDefaultBook(bookId);
  }
  
  /// Deletes a book from the library.
  /// 
  /// All books can be deleted, including default books.
  /// [bookId] - The ID of the book to delete
  Future<void> deleteBook(String bookId) async {
    try {
      await _repository.deleteBook(bookId);
      await loadBooks(); // Reload to refresh the list
    } catch (e) {
      _errorMessage = 'Failed to delete book: ${e.toString()}';
      notifyListeners();
      rethrow;
    }
  }
  
  /// Updates an existing book in the library.
  /// 
  /// All books can be updated, including default books.
  /// [book] - The book with updated information
  Future<void> updateBook(Book book) async {
    try {
      await _repository.updateBook(book);
      await loadBooks(); // Reload to refresh the list
    } catch (e) {
      _errorMessage = 'Failed to update book: ${e.toString()}';
      notifyListeners();
      rethrow;
    }
  }
}