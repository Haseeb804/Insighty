import 'package:flutter/material.dart';
import '../../models/feedback_model.dart';
import '../../utils/app_theme.dart';
import 'feedback_detail_screen.dart';

class FeedbackCard extends StatelessWidget {
  final FeedbackModel feedback;
  final VoidCallback? onTap;

  const FeedbackCard({
    Key? key,
    required this.feedback,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap ?? () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => FeedbackDetailScreen(feedbackId: feedback.id!),
            ),
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Row
              Row(
                children: [
                  // Category Badge
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: _getCategoryColor().withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: _getCategoryColor().withOpacity(0.3)),
                    ),
                    child: Text(
                      feedback.categoryName ?? 'General',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: _getCategoryColor(),
                      ),
                    ),
                  ),
                  
                  Spacer(),
                  
                  // Rating
                  Row(
                    children: [
                      Icon(
                        Icons.star,
                        size: 16,
                        color: Colors.amber,
                      ),
                      SizedBox(width: 4),
                      Text(
                        feedback.rating.toString(),
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              
              SizedBox(height: 12),
              
              // Title
              Text(
                feedback.title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimary,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              
              SizedBox(height: 8),
              
              // Description Preview
              Text(
                feedback.description,
                style: TextStyle(
                  fontSize: 14,
                  color: AppTheme.textSecondary,
                  height: 1.4,
                ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              
              SizedBox(height: 12),
              
              // Tags
              if (feedback.tags != null && feedback.tags!.isNotEmpty)
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: feedback.tags!.take(3).map((tag) {
                    return Container(
                      padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppTheme.textSecondary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        '#$tag',
                        style: TextStyle(
                          fontSize: 11,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              
              if (feedback.tags != null && feedback.tags!.isNotEmpty)
                SizedBox(height: 12),
              
              // Footer
              Row(
                children: [
                  // Author
                  if (!feedback.isAnonymous && feedback.authorName != null)
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 12,
                          backgroundColor: AppTheme.primaryPurple.withOpacity(0.2),
                          child: Icon(
                            feedback.authorType == 'company' ? Icons.business : Icons.school,
                            size: 12,
                            color: AppTheme.primaryPurple,
                          ),
                        ),
                        SizedBox(width: 8),
                        Text(
                          feedback.authorName!,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                      ],
                    )
                  else
                    Row(
                      children: [
                        Icon(
                          Icons.person_outline,
                          size: 16,
                          color: AppTheme.textSecondary,
                        ),
                        SizedBox(width: 4),
                        Text(
                          'Anonymous',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppTheme.textSecondary,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    ),
                  
                  Spacer(),
                  
                  // Interactions
                  Row(
                    children: [
                      // Likes
                      if (feedback.likes != null)
                        _buildInteractionItem(
                          Icons.thumb_up_outlined,
                          feedback.likes!,
                          AppTheme.primaryTeal,
                        ),
                      
                      if (feedback.likes != null) SizedBox(width: 12),
                      
                      // Replies
                      if (feedback.replyCount != null)
                        _buildInteractionItem(
                          Icons.comment_outlined,
                          feedback.replyCount!,
                          AppTheme.textSecondary,
                        ),
                      
                      if (feedback.replyCount != null) SizedBox(width: 12),
                      
                      // Time
                      Text(
                        _formatTimeAgo(feedback.createdAt),
                        style: TextStyle(
                          fontSize: 12,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInteractionItem(IconData icon, int count, Color color) {
    return Row(
      children: [
        Icon(icon, size: 16, color: color),
        SizedBox(width: 4),
        Text(
          count.toString(),
          style: TextStyle(
            fontSize: 12,
            color: color,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Color _getCategoryColor() {
    switch (feedback.categoryName?.toLowerCase()) {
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

  String _formatTimeAgo(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'Now';
    }
  }
}