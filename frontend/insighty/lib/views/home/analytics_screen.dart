// views/analytics/analytics_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../controllers/analytics_controller.dart';
import '../../controllers/auth_controller.dart';
import '../../models/analytics_model.dart';
import '../../utils/app_theme.dart';

class AnalyticsScreen extends StatefulWidget {
  @override
  _AnalyticsScreenState createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  @override
  void initState() {
    super.initState();
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final analyticsController = context.read<AnalyticsController>();
      analyticsController.loadDashboardAnalytics();
      analyticsController.loadUserAnalytics();
    });
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        body: NestedScrollView(
          headerSliverBuilder: (context, innerBoxIsScrolled) {
            return [
              SliverAppBar(
                expandedHeight: 160,
                floating: false,
                pinned: true,
                snap: false,
                backgroundColor: Colors.transparent,
                surfaceTintColor: Colors.transparent,
                elevation: 0,
                flexibleSpace: FlexibleSpaceBar(
                  collapseMode: CollapseMode.pin,
                  titlePadding: EdgeInsets.zero,
                  title: null, // Remove default title to prevent shifting
                  background: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AppTheme.primaryPurple.withOpacity(0.1),
                          AppTheme.primaryTeal.withOpacity(0.1),
                        ],
                      ),
                    ),
                    child: SafeArea(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(20, 20, 20, 80), // Leave space for tabs
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: AppTheme.primaryPurple.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(
                                    Icons.analytics,
                                    color: AppTheme.primaryPurple,
                                    size: 24,
                                  ),
                                ),
                                SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Analytics',
                                        style: TextStyle(
                                          fontSize: 24,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                                      SizedBox(height: 4),
                                      Text(
                                        'Insights and trends',
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: AppTheme.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                bottom: PreferredSize(
                  preferredSize: Size.fromHeight(48),
                  child: Container(
                    color: Colors.transparent,
                    child: TabBar(
                      tabs: [
                        Tab(text: 'Overview'),
                        Tab(text: 'My Stats'),
                      ],
                      indicatorColor: AppTheme.primaryPurple,
                      labelColor: AppTheme.primaryPurple,
                      unselectedLabelColor: AppTheme.textSecondary,
                      labelStyle: TextStyle(fontWeight: FontWeight.w600),
                      unselectedLabelStyle: TextStyle(fontWeight: FontWeight.normal),
                      indicatorWeight: 3,
                    ),
                  ),
                ),
              ),
            ];
          },
          body: TabBarView(
            children: [
              _buildOverviewTab(),
              _buildUserStatsTab(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOverviewTab() {
    return Consumer<AnalyticsController>(
      builder: (context, controller, _) {
        if (controller.isLoading) {
          return _buildLoadingState();
        }

        if (controller.error != null) {
          return _buildErrorState(controller.error!);
        }

        final data = controller.dashboardData;
        if (data == null) {
          return _buildEmptyState();
        }

        return RefreshIndicator(
          onRefresh: () async {
            await controller.loadDashboardAnalytics();
          },
          child: SingleChildScrollView(
            physics: AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Key Metrics Cards
                _buildKeyMetrics(data),
                
                SizedBox(height: 24),
                
                // Rating Distribution Chart
                _buildRatingDistribution(data),
                
                SizedBox(height: 24),
                
                // Category Breakdown
                _buildCategoryBreakdown(data),
                
                SizedBox(height: 24),
                
                // Recent Trends
                _buildRecentTrends(data),
                
                SizedBox(height: 24),
                
                // User Statistics
                _buildUserStatistics(data),
                
                SizedBox(height: 24),
                
                // Most Active Users
                _buildMostActiveUsers(data),
                
                SizedBox(height: 100),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildUserStatsTab() {
    return Consumer<AnalyticsController>(
      builder: (context, controller, _) {
        if (controller.isLoading) {
          return _buildLoadingState();
        }

        if (controller.error != null) {
          return _buildErrorState(controller.error!);
        }

        final userStats = controller.userAnalytics;
        if (userStats == null) {
          return _buildEmptyState();
        }

        return RefreshIndicator(
          onRefresh: () async {
            await controller.loadUserAnalytics();
          },
          child: SingleChildScrollView(
            physics: AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Personal Overview
                _buildPersonalOverview(userStats),
                
                SizedBox(height: 24),
                
                // Personal Category Breakdown
                if (userStats['feedback_by_category'] != null)
                  _buildPersonalCategoryBreakdown(userStats),
                
                SizedBox(height: 24),
                
                // Achievement Section
                _buildAchievements(userStats),
                
                SizedBox(height: 100),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildKeyMetrics(AnalyticsData data) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Key Metrics',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppTheme.textPrimary,
          ),
        ),
        SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildMetricCard(
                'Total Feedback',
                data.totalFeedback.toString(),
                Icons.feedback,
                AppTheme.primaryPurple,
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: _buildMetricCard(
                'Average Rating',
                data.averageRating.toStringAsFixed(1),
                Icons.star,
                AppTheme.primaryTeal,
              ),
            ),
          ],
        ),
        SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildMetricCard(
                'Categories',
                data.feedbackByCategory.length.toString(),
                Icons.category,
                Colors.orange,
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: _buildMetricCard(
                'Active Users',
                data.userStatistics.fold(0, (sum, stat) => sum + stat.count).toString(),
                Icons.people,
                Colors.green,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMetricCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Icon(icon, size: 28, color: color),
          SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: AppTheme.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildRatingDistribution(AnalyticsData data) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Rating Distribution',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppTheme.textPrimary,
          ),
        ),
        SizedBox(height: 16),
        Container(
          height: 200,
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: BarChart(
            BarChartData(
              alignment: BarChartAlignment.spaceAround,
              maxY: data.feedbackByRating.isNotEmpty 
                  ? data.feedbackByRating.map((e) => e.count.toDouble()).reduce((a, b) => a > b ? a : b) * 1.2
                  : 10,
              barTouchData: BarTouchData(enabled: false),
              titlesData: FlTitlesData(
                show: true,
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    getTitlesWidget: (value, meta) {
                      return Text(
                        '${value.toInt()}★',
                        style: TextStyle(fontSize: 12),
                      );
                    },
                  ),
                ),
                leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
              ),
              borderData: FlBorderData(show: false),
              barGroups: data.feedbackByRating.map((rating) {
                return BarChartGroupData(
                  x: rating.rating,
                  barRods: [
                    BarChartRodData(
                      toY: rating.count.toDouble(),
                      color: _getRatingColor(rating.rating),
                      width: 20,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryBreakdown(AnalyticsData data) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Feedback by Category',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppTheme.textPrimary,
          ),
        ),
        SizedBox(height: 16),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: data.feedbackByCategory.map((category) {
              final percentage = data.totalFeedback > 0 
                  ? (category.count / data.totalFeedback * 100)
                  : 0.0;
              
              return Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: Colors.grey.shade200,
                      width: 1,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: _getCategoryColor(category.category),
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        category.category,
                        style: TextStyle(
                          fontWeight: FontWeight.w500,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ),
                    Text(
                      '${category.count}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    SizedBox(width: 8),
                    Text(
                      '(${percentage.toStringAsFixed(1)}%)',
                      style: TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildRecentTrends(AnalyticsData data) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Recent Trends (7 Days)',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppTheme.textPrimary,
          ),
        ),
        SizedBox(height: 16),
        Container(
          height: 200,
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: data.recentTrends.isEmpty
              ? Center(
                  child: Text(
                    'No recent data available',
                    style: TextStyle(color: AppTheme.textSecondary),
                  ),
                )
              : LineChart(
                  LineChartData(
                    gridData: FlGridData(show: false),
                    titlesData: FlTitlesData(
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (value, meta) {
                            if (value.toInt() >= 0 && value.toInt() < data.recentTrends.length) {
                              final date = data.recentTrends[value.toInt()].date;
                              return Text(
                                '${date.day}/${date.month}',
                                style: TextStyle(fontSize: 10),
                              );
                            }
                            return Text('');
                          },
                        ),
                      ),
                      leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    ),
                    borderData: FlBorderData(show: false),
                    lineBarsData: [
                      LineChartBarData(
                        spots: data.recentTrends.asMap().entries.map((entry) {
                          return FlSpot(entry.key.toDouble(), entry.value.count.toDouble());
                        }).toList(),
                        isCurved: true,
                        color: AppTheme.primaryPurple,
                        barWidth: 3,
                        belowBarData: BarAreaData(
                          show: true,
                          color: AppTheme.primaryPurple.withOpacity(0.1),
                        ),
                        dotData: FlDotData(show: true),
                      ),
                    ],
                  ),
                ),
        ),
      ],
    );
  }

  Widget _buildUserStatistics(AnalyticsData data) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'User Statistics',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppTheme.textPrimary,
          ),
        ),
        SizedBox(height: 16),
        Row(
          children: data.userStatistics.map((stat) {
            final color = stat.userType == 'student' ? AppTheme.primaryTeal : AppTheme.primaryPurple;
            return Expanded(
              child: Container(
                margin: EdgeInsets.only(right: stat != data.userStatistics.last ? 12 : 0),
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: color.withOpacity(0.2)),
                ),
                child: Column(
                  children: [
                    Icon(
                      stat.userType == 'student' ? Icons.school : Icons.business,
                      size: 24,
                      color: color,
                    ),
                    SizedBox(height: 8),
                    Text(
                      stat.count.toString(),
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                    ),
                    Text(
                      '${stat.userType.toUpperCase()}S',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildMostActiveUsers(AnalyticsData data) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Most Active Contributors',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppTheme.textPrimary,
          ),
        ),
        SizedBox(height: 16),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: data.mostActiveUsers.isEmpty
              ? Padding(
                  padding: EdgeInsets.all(32),
                  child: Center(
                    child: Text(
                      'No active users yet',
                      style: TextStyle(color: AppTheme.textSecondary),
                    ),
                  ),
                )
              : Column(
                  children: data.mostActiveUsers.asMap().entries.map((entry) {
                    final index = entry.key;
                    final user = entry.value;
                    return Container(
                      padding: EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: index < data.mostActiveUsers.length - 1 
                                ? Colors.grey.shade200 
                                : Colors.transparent,
                            width: 1,
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              color: _getRankColor(index),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Center(
                              child: Text(
                                '${index + 1}',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              user.name,
                              style: TextStyle(
                                fontWeight: FontWeight.w500,
                                color: AppTheme.textPrimary,
                              ),
                            ),
                          ),
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppTheme.primaryPurple.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '${user.count} reviews',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppTheme.primaryPurple,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
        ),
      ],
    );
  }

  Widget _buildPersonalOverview(Map<String, dynamic> userStats) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Your Contribution',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppTheme.textPrimary,
          ),
        ),
        SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildMetricCard(
                'Reviews Given',
                userStats['total_feedback_given']?.toString() ?? '0',
                Icons.rate_review,
                AppTheme.primaryPurple,
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: _buildMetricCard(
                'Avg Rating',
                userStats['average_rating_given']?.toStringAsFixed(1) ?? '0.0',
                Icons.star,
                AppTheme.primaryTeal,
              ),
            ),
          ],
        ),
        if (userStats['feedback_received'] != null) ...[
          SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildMetricCard(
                  'Reviews Received',
                  userStats['feedback_received']?.toString() ?? '0',
                  Icons.inbox,
                  Colors.green,
                ),
              ),
              Expanded(child: SizedBox()), // Empty space to balance
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildPersonalCategoryBreakdown(Map<String, dynamic> userStats) {
    final categories = userStats['feedback_by_category'] as List<dynamic>? ?? [];
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Your Feedback by Category',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppTheme.textPrimary,
          ),
        ),
        SizedBox(height: 16),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: categories.isEmpty
              ? Padding(
                  padding: EdgeInsets.all(32),
                  child: Center(
                    child: Text(
                      'No feedback given yet',
                      style: TextStyle(color: AppTheme.textSecondary),
                    ),
                  ),
                )
              : Column(
                  children: categories.map<Widget>((category) {
                    return Container(
                      padding: EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: category != categories.last 
                                ? Colors.grey.shade200 
                                : Colors.transparent,
                            width: 1,
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              color: _getCategoryColor(category['category']),
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              category['category'],
                              style: TextStyle(
                                fontWeight: FontWeight.w500,
                                color: AppTheme.textPrimary,
                              ),
                            ),
                          ),
                          Text(
                            '${category['count']}',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
        ),
      ],
    );
  }

  Widget _buildAchievements(Map<String, dynamic> userStats) {
    final feedbackGiven = userStats['total_feedback_given'] ?? 0;
    final avgRating = userStats['average_rating_given'] ?? 0.0;
    
    final achievements = <Map<String, dynamic>>[];
    
    if (feedbackGiven >= 1) {
      achievements.add({
        'title': 'First Reviewer',
        'description': 'Submitted your first feedback',
        'icon': Icons.star,
        'color': Colors.amber,
        'achieved': true,
      });
    }
    
    if (feedbackGiven >= 5) {
      achievements.add({
        'title': 'Active Contributor',
        'description': 'Submitted 5 or more reviews',
        'icon': Icons.trending_up,
        'color': Colors.green,
        'achieved': true,
      });
    }
    
    if (feedbackGiven >= 10) {
      achievements.add({
        'title': 'Super Reviewer',
        'description': 'Submitted 10 or more reviews',
        'icon': Icons.workspace_premium,
        'color': Colors.purple,
        'achieved': true,
      });
    }
    
    if (avgRating >= 4.0) {
      achievements.add({
        'title': 'Positive Reviewer',
        'description': 'Average rating of 4.0 or higher',
        'icon': Icons.thumb_up,
        'color': Colors.blue,
        'achieved': true,
      });
    }

    // Add some upcoming achievements
    if (feedbackGiven < 5) {
      achievements.add({
        'title': 'Active Contributor',
        'description': 'Submit 5 reviews (${5 - feedbackGiven} more needed)',
        'icon': Icons.trending_up,
        'color': Colors.grey,
        'achieved': false,
      });
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Achievements',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppTheme.textPrimary,
          ),
        ),
        SizedBox(height: 16),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: achievements.isEmpty
              ? Padding(
                  padding: EdgeInsets.all(32),
                  child: Center(
                    child: Text(
                      'Start reviewing to earn achievements!',
                      style: TextStyle(color: AppTheme.textSecondary),
                    ),
                  ),
                )
              : Column(
                  children: achievements.map((achievement) {
                    final achieved = achievement['achieved'] as bool;
                    return Container(
                      padding: EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: achievement != achievements.last 
                                ? Colors.grey.shade200 
                                : Colors.transparent,
                            width: 1,
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: achieved 
                                  ? achievement['color'].withOpacity(0.2)
                                  : Colors.grey.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              achievement['icon'],
                              color: achieved ? achievement['color'] : Colors.grey,
                              size: 20,
                            ),
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  achievement['title'],
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: achieved ? AppTheme.textPrimary : Colors.grey,
                                  ),
                                ),
                                Text(
                                  achievement['description'],
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: achieved ? AppTheme.textSecondary : Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (achieved)
                            Icon(
                              Icons.check_circle,
                              color: Colors.green,
                              size: 20,
                            ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
        ),
      ],
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryPurple),
          ),
          SizedBox(height: 16),
          Text(
            'Loading analytics...',
            style: TextStyle(color: AppTheme.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 64,
            color: Colors.red,
          ),
          SizedBox(height: 16),
          Text(
            'Failed to load analytics',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
          SizedBox(height: 8),
          Text(
            error,
            style: TextStyle(color: AppTheme.textSecondary),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: () {
              final controller = context.read<AnalyticsController>();
              controller.loadDashboardAnalytics();
              controller.loadUserAnalytics();
            },
            icon: Icon(Icons.refresh),
            label: Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.analytics_outlined,
            size: 64,
            color: AppTheme.textSecondary,
          ),
          SizedBox(height: 16),
          Text(
            'No data available',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppTheme.textSecondary,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Analytics will appear here once there is feedback data',
            style: TextStyle(color: AppTheme.textSecondary),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Color _getRatingColor(int rating) {
    switch (rating) {
      case 1:
        return Colors.red;
      case 2:
        return Colors.orange;
      case 3:
        return Colors.amber;
      case 4:
        return Colors.lightGreen;
      case 5:
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  Color _getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'interview experience':
        return Colors.blue;
      case 'work environment':
        return Colors.green;
      case 'management':
        return Colors.orange;
      case 'growth opportunities':
        return AppTheme.primaryTeal;
      case 'compensation':
        return Colors.purple;
      default:
        return AppTheme.primaryPurple;
    }
  }

  Color _getRankColor(int index) {
    switch (index) {
      case 0:
        return Colors.amber; // Gold
      case 1:
        return Colors.grey; // Silver
      case 2:
        return Colors.brown; // Bronze
      default:
        return AppTheme.primaryPurple;
    }
  }
}