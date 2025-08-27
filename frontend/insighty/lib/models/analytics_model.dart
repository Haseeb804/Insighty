class AnalyticsData {
  final int totalFeedback;
  final List<RatingData> feedbackByRating;
  final List<CategoryData> feedbackByCategory;
  final List<TrendData> recentTrends;
  final double averageRating;
  final List<UserStatData> userStatistics;
  final List<ActiveUserData> mostActiveUsers;

  AnalyticsData({
    required this.totalFeedback,
    required this.feedbackByRating,
    required this.feedbackByCategory,
    required this.recentTrends,
    required this.averageRating,
    required this.userStatistics,
    required this.mostActiveUsers,
  });

  factory AnalyticsData.fromJson(Map<String, dynamic> json) {
    return AnalyticsData(
      totalFeedback: json['total_feedback'],
      feedbackByRating: (json['feedback_by_rating'] as List)
          .map((r) => RatingData.fromJson(r))
          .toList(),
      feedbackByCategory: (json['feedback_by_category'] as List)
          .map((c) => CategoryData.fromJson(c))
          .toList(),
      recentTrends: (json['recent_trends'] as List)
          .map((t) => TrendData.fromJson(t))
          .toList(),
      averageRating: json['average_rating'].toDouble(),
      userStatistics: (json['user_statistics'] as List)
          .map((u) => UserStatData.fromJson(u))
          .toList(),
      mostActiveUsers: (json['most_active_users'] as List)
          .map((u) => ActiveUserData.fromJson(u))
          .toList(),
    );
  }
}

class RatingData {
  final int rating;
  final int count;

  RatingData({required this.rating, required this.count});

  factory RatingData.fromJson(Map<String, dynamic> json) {
    return RatingData(rating: json['rating'], count: json['count']);
  }
}

class CategoryData {
  final String category;
  final int count;

  CategoryData({required this.category, required this.count});

  factory CategoryData.fromJson(Map<String, dynamic> json) {
    return CategoryData(category: json['category'], count: json['count']);
  }
}

class TrendData {
  final DateTime date;
  final int count;

  TrendData({required this.date, required this.count});

  factory TrendData.fromJson(Map<String, dynamic> json) {
    return TrendData(
      date: DateTime.parse(json['date']),
      count: json['count'],
    );
  }
}

class UserStatData {
  final String userType;
  final int count;

  UserStatData({required this.userType, required this.count});

  factory UserStatData.fromJson(Map<String, dynamic> json) {
    return UserStatData(userType: json['user_type'], count: json['count']);
  }
}

class ActiveUserData {
  final String name;
  final int count;

  ActiveUserData({required this.name, required this.count});

  factory ActiveUserData.fromJson(Map<String, dynamic> json) {
    return ActiveUserData(name: json['name'], count: json['count']);
  }
}