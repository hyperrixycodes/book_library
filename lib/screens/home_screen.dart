import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/book_model.dart';
import '../viewmodels/home_viewmodel.dart';
import '../widgets/book_card.dart';
import '../widgets/search_bar_widget.dart';
import '../widgets/empty_state_widget.dart';
import '../widgets/loading_widget.dart';
import '../widgets/favorites_modal.dart';
import 'book_details_screen.dart';
import 'add_book_screen.dart';

/// Home screen displaying the book library with search functionality.
/// 
/// This screen implements the main features:
/// - Display list of books with covers
/// - Search books by title
/// - Toggle favorite status
/// - Navigate to book details
/// 
/// Uses MVVM pattern with Provider for state management.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("E'tibor's Library"),
        actions: [
          // Favorites filter toggle button
          Consumer<HomeViewModel>(
            builder: (context, viewModel, child) {
              return IconButton(
                icon: Icon(
                  viewModel.showFavoritesOnly
                      ? Icons.favorite
                      : Icons.favorite_border,
                  color: viewModel.showFavoritesOnly
                      ? Colors.red
                      : Colors.white,
                ),
                tooltip: viewModel.showFavoritesOnly
                    ? 'Show all books'
                    : 'Show favorites only',
                onPressed: () => viewModel.toggleFavoritesFilter(),
              );
            },
          ),
          // Favorites modal button
          Consumer<HomeViewModel>(
            builder: (context, viewModel, child) {
              if (viewModel.favoriteCount > 0) {
                return IconButton(
                  icon: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      const Icon(Icons.favorite),
                      Positioned(
                        right: -4,
                        top: -4,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                          ),
                          constraints: const BoxConstraints(
                            minWidth: 18,
                            minHeight: 18,
                          ),
                          child: Text(
                            '${viewModel.favoriteCount}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    ],
                  ),
                  tooltip: 'View favorites',
                  onPressed: () => _showFavoritesModal(context),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
      body: Consumer<HomeViewModel>(
        builder: (context, viewModel, child) {
          // Show error message if any
          if (viewModel.errorMessage != null && !viewModel.isLoading) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(viewModel.errorMessage!),
                  backgroundColor: Colors.red,
                  action: SnackBarAction(
                    label: 'Retry',
                    textColor: Colors.white,
                    onPressed: () => viewModel.loadBooks(),
                  ),
                ),
              );
            });
          }

          return Column(
            children: [
              // Filter indicator
              if (viewModel.showFavoritesOnly)
                Container(
                  width: double.infinity,
                  color: Colors.red[50],
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.favorite,
                        color: Colors.red,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Showing favorites only',
                        style: TextStyle(
                          color: Colors.red[700],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const Spacer(),
                      TextButton(
                        onPressed: () => viewModel.setFavoritesFilter(false),
                        child: const Text('Show all'),
                      ),
                    ],
                  ),
                ),
              // Search Bar
              SearchBarWidget(
                onChanged: (query) => viewModel.searchBooks(query),
                hintText: viewModel.showFavoritesOnly
                    ? 'Search favorites...'
                    : 'Search by title...',
                initialValue: viewModel.searchQuery,
              ),
              // Book List or Loading/Empty States
              Expanded(
                child: _buildBookList(context, viewModel),
              ),
            ],
          );
        },
      ),
      // Floating Action Button to add new book
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _navigateToAddBook(context),
        icon: const Icon(Icons.add),
        label: const Text('Add Book'),
        tooltip: 'Add a new book to the library',
      ),
    );
  }

  /// Builds the book list or appropriate empty/loading state
  Widget _buildBookList(BuildContext context, HomeViewModel viewModel) {
    if (viewModel.isLoading) {
      return const LoadingWidget(message: 'Loading books...');
    }

    if (viewModel.foundBooks.isEmpty) {
      String title;
      String? subtitle;
      IconData icon;
      
      if (viewModel.showFavoritesOnly) {
        if (viewModel.searchQuery.isNotEmpty) {
          title = 'No favorites found';
          subtitle = 'Try a different search term';
          icon = Icons.search_off;
        } else {
          title = 'No favorite books yet';
          subtitle = 'Tap the heart icon on any book to add it to favorites';
          icon = Icons.favorite_border;
        }
      } else {
        title = viewModel.searchQuery.isNotEmpty
            ? 'No books found'
            : 'No books available';
        subtitle = viewModel.searchQuery.isNotEmpty
            ? 'Try a different search term'
            : 'Check back later for new books';
        icon = viewModel.searchQuery.isNotEmpty
            ? Icons.search_off
            : Icons.book_outlined;
      }
      
      return EmptyStateWidget(
        title: title,
        subtitle: subtitle,
        icon: icon,
        isSearchResult: viewModel.searchQuery.isNotEmpty,
      );
    }

    return RefreshIndicator(
      onRefresh: () => viewModel.loadBooks(),
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: viewModel.foundBooks.length,
        itemBuilder: (context, index) {
          final book = viewModel.foundBooks[index];
          
          return Dismissible(
            key: Key(book.id),
            direction: DismissDirection.endToStart,
            background: Container(
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 20),
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(
                Icons.delete,
                color: Colors.white,
                size: 32,
              ),
            ),
            confirmDismiss: (direction) async {
              final confirmed = await _showDeleteConfirmation(context, viewModel, book);
              if (confirmed == true) {
                try {
                  await viewModel.deleteBook(book.id);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Book deleted successfully'),
                        backgroundColor: Colors.green,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Failed to delete book: ${e.toString()}'),
                        backgroundColor: Colors.red,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  }
                  return false; // Prevent dismiss on error
                }
              }
              return confirmed;
            },
            child: BookCard(
              book: book,
              onTap: () => _navigateToDetails(context, book, viewModel),
              onFavoriteToggle: () => _toggleFavorite(context, viewModel, book),
            ),
          );
        },
      ),
    );
  }

  /// Navigates to book details screen
  void _navigateToDetails(
    BuildContext context,
    Book book,
    HomeViewModel viewModel,
  ) {
    // Get the latest book state from viewModel
    final currentBook = viewModel.getBookById(book.id) ?? book;
    
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => BookDetailsScreen(book: currentBook),
      ),
    ).then((_) {
      // Refresh the list when returning from details screen
      // to ensure favorite status is up to date
      viewModel.loadBooks();
    });
  }

  /// Toggles favorite status with visual feedback
  void _toggleFavorite(
    BuildContext context,
    HomeViewModel viewModel,
    Book book,
  ) {
    final wasFavorite = book.isFavorite;
    viewModel.toggleFavorite(book);
    
    // Show snackbar feedback
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          wasFavorite
              ? 'Removed from favorites'
              : 'Added to favorites',
        ),
        duration: const Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  /// Shows the favorites modal bottom sheet
  void _showFavoritesModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const FavoritesModal(),
    );
  }
  
  /// Navigates to the add book screen
  void _navigateToAddBook(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const AddBookScreen(),
      ),
    );
  }
  
  /// Shows a confirmation dialog before deleting a book
  Future<bool> _showDeleteConfirmation(
    BuildContext context,
    HomeViewModel viewModel,
    Book book,
  ) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Book'),
        content: Text(
          'Are you sure you want to delete "${book.title}" by ${book.author}? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    return result ?? false;
  }
}
