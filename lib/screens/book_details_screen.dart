import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/book_model.dart';
import '../viewmodels/home_viewmodel.dart';
import 'edit_book_screen.dart';

/// Book details screen showing comprehensive information about a book.
/// 
/// Displays:
/// - Large book cover with hero animation
/// - Title and author
/// - Full description
/// - Favorite toggle button
/// 
/// Uses Consumer to reactively update favorite status.
class BookDetailsScreen extends StatelessWidget {
  /// The book to display details for
  final Book book;

  const BookDetailsScreen({
    super.key,
    required this.book,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Book Details"),
        elevation: 0,
      ),
      body: Consumer<HomeViewModel>(
        builder: (context, viewModel, child) {
          // Get the latest book state to ensure favorite status is current
          final currentBook = viewModel.getBookById(book.id) ?? book;
          
          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Book Cover Section
                _buildCoverSection(context, currentBook),
                // Book Information Section
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title
                      Text(
                        currentBook.title,
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.grey[900],
                              height: 1.2,
                            ),
                      ),
                      const SizedBox(height: 12),
                      // Author
                      Row(
                        children: [
                          Icon(
                            Icons.person_outline,
                            size: 20,
                            color: Colors.grey[600],
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              currentBook.author,
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                    color: Colors.grey[700],
                                    fontStyle: FontStyle.italic,
                                  ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      // Divider
                      Divider(color: Colors.grey[300]),
                      const SizedBox(height: 24),
                      // Description Section
                      Text(
                        'Description',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.grey[900],
                            ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        currentBook.description,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              color: Colors.grey[700],
                              height: 1.6,
                              letterSpacing: 0.3,
                            ),
                      ),
                      const SizedBox(height: 32),
                      // Favorite Button
                      _buildFavoriteButton(context, viewModel, currentBook),
                      // Edit and Delete Buttons
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _buildEditButton(context, viewModel, currentBook),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildDeleteButton(context, viewModel, currentBook),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// Builds the book cover section with hero animation
  Widget _buildCoverSection(BuildContext context, Book book) {
    final isNetworkImage = book.imageUrl.toLowerCase().startsWith('http');
    
    return Container(
      width: double.infinity,
      height: 350,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Theme.of(context).primaryColor.withValues(alpha: 0.1),
            Colors.transparent,
          ],
        ),
      ),
      child: Center(
        child: Hero(
          tag: 'book_cover_${book.id}',
          child: Container(
            width: 220,
            height: 300,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: isNetworkImage
                  ? Image.network(
                      book.imageUrl,
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Container(
                          color: Colors.grey[200],
                          child: Center(
                            child: CircularProgressIndicator(
                              value: loadingProgress.expectedTotalBytes != null
                                  ? loadingProgress.cumulativeBytesLoaded /
                                      loadingProgress.expectedTotalBytes!
                                  : null,
                            ),
                          ),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: Colors.grey[200],
                          child: const Icon(
                            Icons.broken_image,
                            size: 100,
                            color: Colors.grey,
                          ),
                        );
                      },
                    )
                  : Container(
                      color: Colors.grey[200],
                      child: const Icon(
                        Icons.book,
                        size: 100,
                        color: Colors.grey,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }

  /// Builds the favorite toggle button
  Widget _buildFavoriteButton(
    BuildContext context,
    HomeViewModel viewModel,
    Book book,
  ) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: () {
          viewModel.toggleFavorite(book);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                book.isFavorite
                    ? 'Removed from favorites'
                    : 'Added to favorites',
              ),
              duration: const Duration(seconds: 1),
              behavior: SnackBarBehavior.floating,
            ),
          );
        },
        icon: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: Icon(
            book.isFavorite ? Icons.favorite : Icons.favorite_border,
            key: ValueKey(book.isFavorite),
            color: Colors.white,
          ),
        ),
        label: Text(
          book.isFavorite ? 'Remove from Favorites' : 'Add to Favorites',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: book.isFavorite ? Colors.red : Colors.grey[700],
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 4,
        ),
      ),
    );
  }
  
  /// Builds the edit button
  Widget _buildEditButton(
    BuildContext context,
    HomeViewModel viewModel,
    Book book,
  ) {
    return OutlinedButton.icon(
      onPressed: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => EditBookScreen(book: book),
          ),
        );
      },
      icon: const Icon(Icons.edit),
      label: const Text(
        'Edit',
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
      style: OutlinedButton.styleFrom(
        foregroundColor: Colors.blue,
        side: const BorderSide(color: Colors.blue),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
  
  /// Builds the delete button
  Widget _buildDeleteButton(
    BuildContext context,
    HomeViewModel viewModel,
    Book book,
  ) {
    return OutlinedButton.icon(
      onPressed: () => _showDeleteConfirmation(context, viewModel, book),
      icon: const Icon(Icons.delete_outline),
      label: const Text(
        'Delete',
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
      style: OutlinedButton.styleFrom(
        foregroundColor: Colors.red,
        side: const BorderSide(color: Colors.red),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
  
  /// Shows a confirmation dialog before deleting a book
  void _showDeleteConfirmation(
    BuildContext context,
    HomeViewModel viewModel,
    Book book,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Book'),
        content: Text(
          'Are you sure you want to delete "${book.title}" by ${book.author}? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop(); // Close dialog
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
                  Navigator.of(context).pop(); // Go back to home screen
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
              }
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
