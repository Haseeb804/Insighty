import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/feedback_controller.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/search_controller.dart';
import '../../models/feedback_category.dart';
import '../../utils/app_theme.dart';
import '../../views/feedback/feedback_card.dart';
import '../../views/search/feedback_search_delegate.dart';

class FeedbackListScreen extends StatefulWidget {
  @override
  _FeedbackListScreenState createState() => _FeedbackListScreenState();
}

class _FeedbackListScreenState extends State<FeedbackListScreen>
    with SingleTickerProviderStateMixin {
  final ScrollController _scrollController = ScrollController();
  FeedbackCategory? _selectedCategory;
  int? _selectedRating;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels == _scrollController.position.maxScrollExtent) {
      // Load more feedback when reaching bottom
      context.read<FeedbackController>().loadFeedback(
        categoryId: _selectedCategory?.id,
        rating: _selectedRating,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Feedback'),
        actions: [
          IconButton(
            onPressed: _showFilterDialog,
            icon: Icon(Icons.filter_list),
          ),
          IconButton(
            onPressed: () {
              showSearch(
                context: context,
                delegate: FeedbackSearchDelegate(),
              );
            },
            icon: Icon(Icons.search),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppTheme.primaryPurple,
          unselectedLabelColor: AppTheme.textSecondary,
          indicatorColor: AppTheme.primaryPurple,
          tabs: [
            Tab(text: 'All Feedback'),
            Tab(text: 'My Feedback'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildAllFeedbackTab(),
          _buildMyFeedbackTab(),
        ],
      ),
    );
  }

  Widget _buildAllFeedbackTab() {
    return Consumer<FeedbackController>(
      builder: (context, controller, _) {
        if (controller.isLoading && controller.feedbackList.isEmpty) {
          return Center(child: CircularProgressIndicator());
        }

        if (controller.feedbackList.isEmpty) {
          return _buildEmptyState();
        }

        return RefreshIndicator(
          onRefresh: () async {
            await controller.loadFeedback(
              refresh: true,
              categoryId: _selectedCategory?.id,
              rating: _selectedRating,
            );
          },
          child: ListView.builder(
            controller: _scrollController,
            padding: EdgeInsets.all(16),
            itemCount: controller.feedbackList.length + 1,
            itemBuilder: (context, index) {
              if (index == controller.feedbackList.length) {
                // Loading indicator at bottom
                return controller.hasMoreData
                    ? Padding(
                        padding: EdgeInsets.all(16),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    : SizedBox.shrink();
              }

              return FeedbackCard(feedback: controller.feedbackList[index]);
            },
          ),
        );
      },
    );
  }

  Widget _buildMyFeedbackTab() {
    return Consumer<FeedbackController>(
      builder: (context, controller, _) {
        // Filter user's own feedback
        final myFeedback = controller.feedbackList
            .where((f) => f.firebaseUid == context.read<AuthController>().currentUser?.firebaseUid)
            .toList();

        if (myFeedback.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.feedback_outlined,
                  size: 64,
                  color: AppTheme.textSecondary,
                ),
                SizedBox(height: 16),
                Text(
                  'No feedback created yet',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textSecondary,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Start sharing your experiences',
                  style: TextStyle(color: AppTheme.textSecondary),
                ),
                SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: () {
                    // Navigate to create feedback
                    DefaultTabController.of(context)?.animateTo(2);
                  },
                  icon: Icon(Icons.add),
                  label: Text('Create Feedback'),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: EdgeInsets.all(16),
          itemCount: myFeedback.length,
          itemBuilder: (context, index) {
            return FeedbackCard(feedback: myFeedback[index]);
          },
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.feedback_outlined,
            size: 64,
            color: AppTheme.textSecondary,
          ),
          SizedBox(height: 16),
          Text(
            'No feedback available',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppTheme.textSecondary,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Be the first to share feedback',
            style: TextStyle(color: AppTheme.textSecondary),
          ),
        ],
      ),
    );
  }

void _showFilterDialog() {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true, // Add this to allow custom height
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) {
      return DraggableScrollableSheet(
        initialChildSize: 0.6, // Start at 60% of screen height
        minChildSize: 0.3,     // Minimum 30% of screen height
        maxChildSize: 0.9,     // Maximum 90% of screen height
        expand: false,
        builder: (context, scrollController) {
          return StatefulBuilder(
            builder: (context, setModalState) {
              return SingleChildScrollView(
                controller: scrollController,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + MediaQuery.of(context).viewInsets.bottom),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Drag handle
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          margin: EdgeInsets.only(bottom: 20),
                          decoration: BoxDecoration(
                            color: Colors.grey[300],
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      
                      Text(
                        'Filter Feedback',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 20),
                      
                      // Category Filter
                      Text('Category', style: TextStyle(fontWeight: FontWeight.w600)),
                      SizedBox(height: 8),
                      Consumer<FeedbackController>(
                        builder: (context, controller, _) {
                          return Wrap(
                            spacing: 8,
                            runSpacing: 8, // Add vertical spacing between rows
                            children: [
                              ChoiceChip(
                                label: Text('All'),
                                selected: _selectedCategory == null,
                                onSelected: (selected) {
                                  setModalState(() {
                                    _selectedCategory = null;
                                  });
                                },
                              ),
                              ...controller.categories.map((category) {
                                return ChoiceChip(
                                  label: Text(category.categoryName),
                                  selected: _selectedCategory?.id == category.id,
                                  onSelected: (selected) {
                                    setModalState(() {
                                      _selectedCategory = selected ? category : null;
                                    });
                                  },
                                );
                              }).toList(),
                            ],
                          );
                        },
                      ),
                      
                      SizedBox(height: 20),
                      
                      // Rating Filter
                      Text('Rating', style: TextStyle(fontWeight: FontWeight.w600)),
                      SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8, // Add vertical spacing between rows
                        children: [
                          ChoiceChip(
                            label: Text('All'),
                            selected: _selectedRating == null,
                            onSelected: (selected) {
                              setModalState(() {
                                _selectedRating = null;
                              });
                            },
                          ),
                          ...List.generate(5, (index) {
                            final rating = index + 1;
                            return ChoiceChip(
                              label: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.star, size: 16),
                                  Text(' $rating'),
                                ],
                              ),
                              selected: _selectedRating == rating,
                              onSelected: (selected) {
                                setModalState(() {
                                  _selectedRating = selected ? rating : null;
                                });
                              },
                            );
                          }),
                        ],
                      ),
                      
                      SizedBox(height: 30),
                      
                      // Apply Filter Button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pop(context);
                            _applyFilters();
                          },
                          child: Text('Apply Filters'),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      );
    },
  );
}

  void _applyFilters() {
    context.read<FeedbackController>().loadFeedback(
      refresh: true,
      categoryId: _selectedCategory?.id,
      rating: _selectedRating,
    );
  }
}