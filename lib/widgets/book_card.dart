import 'package:flutter/material.dart';
import '../models/book_model.dart';

/// Reusable widget for displaying a book in a card format.
/// 
/// This widget encapsulates the book card UI, including:
/// - Book cover image with hero animation
/// - Book title and author
/// - Description preview
/// - Favorite button
/// - Tap navigation to details
/// 
/// Follows the Single Responsibility Principle by focusing solely
/// on book card presentation.
class BookCard extends StatelessWidget {
  /// The book to display
  final Book book;
  
  /// Callback when the card is tapped
  final VoidCallback? onTap;
  
  /// Callback when favorite button is pressed
  final VoidCallback? onFavoriteToggle;

  const BookCard({
    super.key,
    required this.book,
    this.onTap,
    this.onFavoriteToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Book Cover with Hero Animation
              Hero(
                tag: 'book_cover_${book.id}',
                child: _buildBookCover(context),
              ),
              const SizedBox(width: 16),
              // Book Information
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      book.title,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Colors.grey[900],
                          ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'by ${book.author}',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.grey[700],
                            fontStyle: FontStyle.italic,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      book.description,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.grey[600],
                            height: 1.4,
                          ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // Favorite Button
              _buildFavoriteButton(context),
            ],
          ),
        ),
      ),
    );
  }

  /// Builds the book cover image widget
  Widget _buildBookCover(BuildContext context) {
    final isNetworkImage = book.imageUrl.toLowerCase().startsWith('http');
    
    return Container(
      width: 70,
      height: 100,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 4,
            offset: const Offset(2, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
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
                        strokeWidth: 2,
                      ),
                    ),
                  );
                },
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: Colors.grey[200],
                    child: const Icon(
                      Icons.broken_image,
                      size: 40,
                      color: Colors.grey,
                    ),
                  );
                },
              )
            : Container(
                color: Colors.grey[200],
                child: const Icon(
                  Icons.book,
                  size: 40,
                  color: Colors.grey,
                ),
              ),
      ),
    );
  }

  /// Builds the favorite button widget
  Widget _buildFavoriteButton(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onFavoriteToggle,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(8),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: Icon(
              book.isFavorite ? Icons.favorite : Icons.favorite_border,
              key: ValueKey(book.isFavorite),
              color: book.isFavorite ? Colors.red : Colors.grey[600],
              size: 28,
            ),
          ),
        ),
      ),
    );
  }
}
