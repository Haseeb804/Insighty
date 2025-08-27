class FeedbackCategory {
  final int id;
  final String categoryName;
  final String? description;
  final bool isActive;
  final DateTime createdAt;

  FeedbackCategory({
    required this.id,
    required this.categoryName,
    this.description,
    this.isActive = true,
    required this.createdAt,
  });

  factory FeedbackCategory.fromJson(Map<String, dynamic> json) {
    return FeedbackCategory(
      id: json['id'],
      categoryName: json['category_name'],
      description: json['description'],
      isActive: json['is_active'] ?? true,
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'category_name': categoryName,
      'description': description,
      'is_active': isActive,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
