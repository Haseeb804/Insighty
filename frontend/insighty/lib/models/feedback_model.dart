import 'dart:convert';
import 'feedback_reply.dart';

class FeedbackModel {
  final int? id;
  final String firebaseUid;
  final String feedbackType;
  final int? targetUserId;
  final int categoryId;
  final String title;
  final String description;
  final int rating;
  final bool isAnonymous;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isFlagged;
  final String? flagReason;
  final String? categoryName;
  final String? authorName;
  final String? authorType;
  final int? likes;
  final int? dislikes;
  final int? replyCount;
  final List<String>? tags;
  final List<FeedbackReply>? replies;

  FeedbackModel({
    this.id,
    required this.firebaseUid,
    required this.feedbackType,
    this.targetUserId,
    required this.categoryId,
    required this.title,
    required this.description,
    required this.rating,
    this.isAnonymous = false,
    this.status = 'pending',
    required this.createdAt,
    required this.updatedAt,
    this.isFlagged = false,
    this.flagReason,
    this.categoryName,
    this.authorName,
    this.authorType,
    this.likes,
    this.dislikes,
    this.replyCount,
    this.tags,
    this.replies,
  });

  factory FeedbackModel.fromJson(Map<String, dynamic> json) {
    return FeedbackModel(
      id: json['id'],
      firebaseUid: json['firebase_uid'],
      feedbackType: json['feedback_type'],
      targetUserId: json['target_user_id'],
      categoryId: json['category_id'],
      title: json['title'],
      description: json['description'],
      rating: json['rating'],
      isAnonymous: json['is_anonymous'] ?? false,
      status: json['status'] ?? 'pending',
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      isFlagged: json['is_flagged'] ?? false,
      flagReason: json['flag_reason'],
      categoryName: json['category_name'],
      authorName: json['display_name'],
      authorType: json['user_type'],
      likes: json['likes'],
      dislikes: json['dislikes'],
      replyCount: json['reply_count'],
      tags: json['tags'] != null ? List<String>.from(json['tags']) : null,
      replies: json['replies'] != null 
          ? (json['replies'] as List).map((r) => FeedbackReply.fromJson(r)).toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'feedback_type': feedbackType,
      'target_user_id': targetUserId,
      'category_id': categoryId,
      'title': title,
      'description': description,
      'rating': rating,
      'is_anonymous': isAnonymous,
      'tags': tags,
    };
  }
}