class FeedbackReply {
  final int? id;
  final int feedbackId;
  final String firebaseUid;
  final String replyText;
  final bool isOfficialResponse;
  final DateTime createdAt;
  final String? authorName;
  final String? authorType;

  FeedbackReply({
    this.id,
    required this.feedbackId,
    required this.firebaseUid,
    required this.replyText,
    this.isOfficialResponse = false,
    required this.createdAt,
    this.authorName,
    this.authorType,
  });

  factory FeedbackReply.fromJson(Map<String, dynamic> json) {
    return FeedbackReply(
      id: json['id'],
      feedbackId: json['feedback_id'],
      firebaseUid: json['firebase_uid'],
      replyText: json['reply_text'],
      isOfficialResponse: json['is_official_response'] ?? false,
      createdAt: DateTime.parse(json['created_at']),
      authorName: json['display_name'],
      authorType: json['user_type'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'reply_text': replyText,
      'is_official_response': isOfficialResponse,
    };
  }
}
