import 'package:flutter/material.dart';

/// Widget displayed when there are no books to show.
/// 
/// Provides user-friendly feedback for empty states:
/// - When search returns no results
/// - When books list is empty
/// - Clear messaging and visual icon
class EmptyStateWidget extends StatelessWidget {
  /// Title text for the empty state
  final String title;
  
  /// Subtitle/description text
  final String? subtitle;
  
  /// Icon to display
  final IconData icon;
  
  /// Whether this is a search result (affects styling)
  final bool isSearchResult;

  const EmptyStateWidget({
    super.key,
    this.title = 'No books found',
    this.subtitle,
    this.icon = Icons.book_outlined,
    this.isSearchResult = false,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 80,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: Colors.grey[700],
                    fontWeight: FontWeight.w600,
                  ),
              textAlign: TextAlign.center,
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 8),
              Text(
                subtitle!,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.grey[600],
                    ),
                textAlign: TextAlign.center,
              ),
            ],
            if (isSearchResult) ...[
              const SizedBox(height: 24),
              TextButton.icon(
                onPressed: null, // Handled by parent through viewModel.clearSearch()
                icon: const Icon(Icons.clear),
                label: const Text('Clear search'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
