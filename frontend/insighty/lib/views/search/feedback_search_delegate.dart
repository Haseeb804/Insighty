import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/search_controller.dart' as app_search;
import '../../models/feedback_model.dart';
import '../feedback/feedback_card.dart';
import '../feedback/feedback_detail_screen.dart';
import '../../utils/app_theme.dart';

class FeedbackSearchDelegate extends SearchDelegate {
  @override
  String get searchFieldLabel => 'Search feedback...';

  @override
  List<Widget> buildActions(BuildContext context) {
    return [
      if (query.isNotEmpty)
        IconButton(
          icon: Icon(Icons.clear),
          onPressed: () {
            query = '';
            showSuggestions(context);
          },
        ),
    ];
  }

  @override
  Widget buildLeading(BuildContext context) {
    return IconButton(
      icon: Icon(Icons.arrow_back),
      onPressed: () {
        close(context, null);
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    if (query.isEmpty) {
      return _buildEmptyState('Enter search terms to find feedback');
    }

    final searchController = context.read<app_search.SearchController>();
    
    // Trigger search when results are built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      searchController.searchFeedback(query);
    });

    return Consumer<app_search.SearchController>(
      builder: (context, controller, _) {
        if (controller.isLoading) {
          return Center(child: CircularProgressIndicator());
        }

        if (controller.error != null) {
          return Center(
            child: Text(
              'Error: ${controller.error}',
              style: TextStyle(color: Colors.red),
            ),
          );
        }

        if (controller.searchResults.isEmpty) {
          return _buildEmptyState('No results found for "$query"');
        }

        return ListView.builder(
          padding: EdgeInsets.all(16),
          itemCount: controller.searchResults.length,
          itemBuilder: (context, index) {
            final feedback = controller.searchResults[index];
            return GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => FeedbackDetailScreen(feedbackId: feedback.id!),
                  ),
                );
              },
              child: FeedbackCard(feedback: feedback),
            );
          },
        );
      },
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    final searchController = context.read<app_search.SearchController>();
    final searchHistory = searchController.searchHistory;

    if (searchHistory.isEmpty && query.isEmpty) {
      return _buildEmptyState('Search for feedback by title, content, or tags');
    }

    final suggestions = query.isEmpty
        ? searchHistory
        : searchHistory.where((term) => term.toLowerCase().contains(query.toLowerCase())).toList();

    return ListView.builder(
      padding: EdgeInsets.all(16),
      itemCount: suggestions.length,
      itemBuilder: (context, index) {
        final suggestion = suggestions[index];
        return ListTile(
          leading: Icon(Icons.history, color: AppTheme.textSecondary),
          title: Text(suggestion),
          onTap: () {
            query = suggestion;
            showResults(context);
          },
          trailing: IconButton(
            icon: Icon(Icons.clear, size: 16),
            onPressed: () async {
              await searchController.clearSearchHistory();
              showSuggestions(context);
            },
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search,
            size: 64,
            color: AppTheme.textSecondary,
          ),
          SizedBox(height: 16),
          Text(
            message,
            style: TextStyle(
              fontSize: 16,
              color: AppTheme.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  @override
  void showResults(BuildContext context) {
    super.showResults(context);
    // Clear previous results when starting a new search
    if (query.isNotEmpty) {
      context.read<app_search.SearchController>().clearResults();
    }
  }
}
