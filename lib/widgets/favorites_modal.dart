import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/home_viewmodel.dart';
import '../screens/book_details_screen.dart';
import 'book_card.dart';
import 'empty_state_widget.dart';

/// Modal bottom sheet displaying all favorite books.
/// 
/// This widget provides a dedicated view for favorite books with:
/// - List of all favorited books
/// - Ability to remove favorites
/// - Navigation to book details
/// - Empty state when no favorites exist
class FavoritesModal extends StatelessWidget {
  const FavoritesModal({super.key});

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.9,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(20),
            ),
          ),
          child: Column(
            children: [
              // Handle bar
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              // Header
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(
                      Icons.favorite,
                      color: Colors.red,
                      size: 28,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Favorite Books',
                            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          Consumer<HomeViewModel>(
                            builder: (context, viewModel, child) {
                              return Text(
                                '${viewModel.favoriteCount} ${viewModel.favoriteCount == 1 ? 'book' : 'books'}',
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      color: Colors.grey[600],
                                    ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              // Favorites List
              Expanded(
                child: Consumer<HomeViewModel>(
                  builder: (context, viewModel, child) {
                    final favorites = viewModel.favoriteBooks;
                    
                    if (favorites.isEmpty) {
                      return const EmptyStateWidget(
                        title: 'No favorite books yet',
                        subtitle: 'Tap the heart icon on any book to add it to favorites',
                        icon: Icons.favorite_border,
                      );
                    }
                    
                    return ListView.builder(
                      controller: scrollController,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      itemCount: favorites.length,
                      itemBuilder: (context, index) {
                        final book = favorites[index];
                        return BookCard(
                          book: book,
                          onTap: () {
                            Navigator.of(context).pop();
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => BookDetailsScreen(book: book),
                              ),
                            );
                          },
                          onFavoriteToggle: () {
                            viewModel.toggleFavorite(book);
                          },
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
