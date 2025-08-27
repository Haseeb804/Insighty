import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/feedback_controller.dart';
import '../../controllers/auth_controller.dart';
import '../../models/feedback_model.dart';
import '../../models/feedback_reply.dart';
import '../../utils/app_theme.dart';

class FeedbackDetailScreen extends StatefulWidget {
  final int feedbackId;

  const FeedbackDetailScreen({Key? key, required this.feedbackId}) : super(key: key);

  @override
  _FeedbackDetailScreenState createState() => _FeedbackDetailScreenState();
}

class _FeedbackDetailScreenState extends State<FeedbackDetailScreen> {
  final TextEditingController _replyController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FeedbackController>().loadFeedbackDetail(widget.feedbackId);
    });
  }

  @override
  void dispose() {
    _replyController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Feedback Details'),
        actions: [
          PopupMenuButton<String>(
            onSelected: _onMenuSelected,
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'report',
                child: ListTile(
                  leading: Icon(Icons.flag_outlined),
                  title: Text('Report'),
                  dense: true,
                ),
              ),
              PopupMenuItem(
                value: 'share',
                child: ListTile(
                  leading: Icon(Icons.share_outlined),
                  title: Text('Share'),
                  dense: true,
                ),
              ),
            ],
          ),
        ],
      ),
      body: Consumer<FeedbackController>(
        builder: (context, controller, _) {
          if (controller.isLoading) {
            return Center(child: CircularProgressIndicator());
          }

          if (controller.selectedFeedback == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 64, color: Colors.red),
                  SizedBox(height: 16),
                  Text(
                    'Feedback not found',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                  SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text('Go Back'),
                  ),
                ],
              ),
            );
          }

          return _buildFeedbackDetail(controller.selectedFeedback!);
        },
      ),
    );
  }

  Widget _buildFeedbackDetail(FeedbackModel feedback) {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            controller: _scrollController,
            padding: EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                _buildHeader(feedback),
                SizedBox(height: 20),
                
                // Content
                _buildContent(feedback),
                SizedBox(height: 20),
                
                // Tags
                if (feedback.tags != null && feedback.tags!.isNotEmpty)
                  _buildTags(feedback.tags!),
                
                SizedBox(height: 30),
                
                // Reactions
                _buildReactions(feedback),
                SizedBox(height: 30),
                
                // Replies Section
                _buildRepliesSection(feedback),
              ],
            ),
          ),
        ),
        
        // Reply Input
        _buildReplyInput(),
      ],
    );
  }

  Widget _buildHeader(FeedbackModel feedback) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Category and Rating
        Row(
          children: [
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppTheme.primaryPurple.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppTheme.primaryPurple.withOpacity(0.3)),
              ),
              child: Text(
                feedback.categoryName ?? 'General',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.primaryPurple,
                ),
              ),
            ),
            
            Spacer(),
            
            // Rating Stars
            Row(
              children: List.generate(5, (index) {
                return Icon(
                  index < feedback.rating ? Icons.star : Icons.star_outline,
                  color: Colors.amber,
                  size: 20,
                );
              }),
            ),
            SizedBox(width: 8),
            Text(
              '(${feedback.rating}/5)',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
            ),
          ],
        ),
        
        SizedBox(height: 16),
        
        // Title
        Text(
          feedback.title,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: AppTheme.textPrimary,
            height: 1.3,
          ),
        ),
        
        SizedBox(height: 12),
        
        // Author and Date
        Row(
          children: [
            if (!feedback.isAnonymous && feedback.authorName != null) ...[
              CircleAvatar(
                radius: 16,
                backgroundColor: AppTheme.primaryPurple.withOpacity(0.2),
                child: Icon(
                  feedback.authorType == 'company' ? Icons.business : Icons.school,
                  size: 16,
                  color: AppTheme.primaryPurple,
                ),
              ),
              SizedBox(width: 12),
              Text(
                feedback.authorName!,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimary,
                ),
              ),
            ] else ...[
              Icon(Icons.person_outline, color: AppTheme.textSecondary),
              SizedBox(width: 8),
              Text(
                'Anonymous',
                style: TextStyle(
                  fontSize: 16,
                  color: AppTheme.textSecondary,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
            
            Spacer(),
            
            Text(
              _formatDate(feedback.createdAt),
              style: TextStyle(
                color: AppTheme.textSecondary,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildContent(FeedbackModel feedback) {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Text(
        feedback.description,
        style: TextStyle(
          fontSize: 16,
          height: 1.6,
          color: AppTheme.textPrimary,
        ),
      ),
    );
  }

  Widget _buildTags(List<String> tags) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Tags',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppTheme.textPrimary,
          ),
        ),
        SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: tags.map((tag) {
            return Container(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppTheme.primaryTeal.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppTheme.primaryTeal.withOpacity(0.3)),
              ),
              child: Text(
                '#$tag',
                style: TextStyle(
                  fontSize: 14,
                  color: AppTheme.primaryTeal,
                  fontWeight: FontWeight.w500,
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildReactions(FeedbackModel feedback) {
    return Row(
      children: [
        _buildReactionButton(
          Icons.thumb_up_outlined,
          Icons.thumb_up,
          feedback.likes ?? 0,
          'like',
          AppTheme.primaryTeal,
        ),
        SizedBox(width: 20),
        _buildReactionButton(
          Icons.thumb_down_outlined,
          Icons.thumb_down,
          feedback.dislikes ?? 0,
          'dislike',
          Colors.red.shade400,
        ),
      ],
    );
  }

  Widget _buildReactionButton(
    IconData outlinedIcon,
    IconData filledIcon,
    int count,
    String type,
    Color color,
  ) {
    return InkWell(
      onTap: () {
        context.read<FeedbackController>().reactToFeedback(
          widget.feedbackId,
          type,
        );
      },
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(outlinedIcon, size: 18, color: color),
            SizedBox(width: 8),
            Text(
              count.toString(),
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRepliesSection(FeedbackModel feedback) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Replies (${feedback.replies?.length ?? 0})',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppTheme.textPrimary,
          ),
        ),
        SizedBox(height: 16),
        
        if (feedback.replies == null || feedback.replies!.isEmpty)
          Container(
            padding: EdgeInsets.all(40),
            child: Column(
              children: [
                Icon(
                  Icons.comment_outlined,
                  size: 48,
                  color: AppTheme.textSecondary,
                ),
                SizedBox(height: 12),
                Text(
                  'No replies yet',
                  style: TextStyle(
                    fontSize: 16,
                    color: AppTheme.textSecondary,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Be the first to reply',
                  style: TextStyle(
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          )
        else
          ...feedback.replies!.map((reply) => _buildReplyItem(reply)).toList(),
      ],
    );
  }

  Widget _buildReplyItem(FeedbackReply reply) {
    // Get appropriate text color based on theme
    final isDarkTheme = Theme.of(context).brightness == Brightness.dark;
    final replyTextColor = isDarkTheme ? Colors.white : AppTheme.textPrimary;
    final replyBgColor = reply.isOfficialResponse
        ? AppTheme.primaryPurple.withOpacity(0.05)
        : (isDarkTheme ? Colors.grey.shade800 : Colors.white);
    final borderColor = reply.isOfficialResponse
        ? AppTheme.primaryPurple.withOpacity(0.2)
        : (isDarkTheme ? Colors.grey.shade700 : Colors.grey.shade200);

    return Container(
      margin: EdgeInsets.only(bottom: 16),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: replyBgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 14,
                backgroundColor: reply.isOfficialResponse
                    ? AppTheme.primaryPurple
                    : AppTheme.textSecondary.withOpacity(0.2),
                child: Icon(
                  reply.isOfficialResponse
                      ? Icons.verified
                      : (reply.authorType == 'company' ? Icons.business : Icons.school),
                  size: 16,
                  color: reply.isOfficialResponse
                      ? Colors.white
                      : AppTheme.textSecondary,
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          reply.authorName ?? 'Anonymous',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: replyTextColor,
                          ),
                        ),
                        if (reply.isOfficialResponse) ...[
                          SizedBox(width: 4),
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppTheme.primaryPurple,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              'OFFICIAL',
                              style: TextStyle(
                                fontSize: 10,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    Text(
                      _formatDate(reply.createdAt),
                      style: TextStyle(
                        fontSize: 12,
                        color: isDarkTheme ? Colors.grey.shade400 : AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          Text(
            reply.replyText,
            style: TextStyle(
              fontSize: 14,
              height: 1.5,
              color: replyTextColor, // Fixed: Now uses proper text color
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReplyInput() {
    final authController = context.watch<AuthController>();
    final isDarkTheme = Theme.of(context).brightness == Brightness.dark;
    
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        border: Border(
          top: BorderSide(color: isDarkTheme ? Colors.grey.shade700 : Colors.grey.shade200),
        ),
      ),
      child: SafeArea(
        child: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: AppTheme.primaryPurple.withOpacity(0.2),
              backgroundImage: authController.currentUser?.profileImageUrl != null
                  ? NetworkImage(authController.currentUser!.profileImageUrl!)
                  : null,
              child: authController.currentUser?.profileImageUrl == null
                  ? Icon(Icons.person, size: 18, color: AppTheme.primaryPurple)
                  : null,
            ),
            SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: _replyController,
                decoration: InputDecoration(
                  hintText: 'Write a reply...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: isDarkTheme ? Colors.grey.shade800 : Colors.grey.shade100, // Fixed: Proper fill color
                  contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                ),
                maxLines: null,
                textCapitalization: TextCapitalization.sentences,
                style: TextStyle(
                  color: isDarkTheme ? Colors.white : Colors.black, // Fixed: Proper text color
                ),
              ),
            ),
            SizedBox(width: 8),
            Container(
              decoration: BoxDecoration(
                color: AppTheme.primaryPurple,
                borderRadius: BorderRadius.circular(20),
              ),
              child: IconButton(
                onPressed: _submitReply,
                icon: Icon(Icons.send, color: Colors.white),
                iconSize: 20,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _submitReply() async {
    if (_replyController.text.trim().isEmpty) return;

    final reply = FeedbackReply(
      feedbackId: widget.feedbackId,
      firebaseUid: context.read<AuthController>().currentUser!.firebaseUid,
      replyText: _replyController.text.trim(),
      createdAt: DateTime.now(),
    );

    final success = await context.read<FeedbackController>().replyToFeedback(
      widget.feedbackId,
      reply,
    );

    if (success) {
      _replyController.clear();
      FocusScope.of(context).unfocus();
      
      // Scroll to bottom to show new reply
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      });
    }
  }

  void _onMenuSelected(String value) {
    switch (value) {
      case 'report':
        _showReportDialog();
        break;
      case 'share':
        _shareFeedback();
        break;
    }
  }

  void _showReportDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Report Feedback'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Why are you reporting this feedback?'),
            // Add report reason options
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              // Handle report submission
              Navigator.pop(context);
            },
            child: Text('Report'),
          ),
        ],
      ),
    );
  }

  void _shareFeedback() {
    // Implement sharing functionality
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Share functionality coming soon!')),
    );
  }

  String _formatDate(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays > 0) {
      return '${difference.inDays} day${difference.inDays > 1 ? 's' : ''} ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} hour${difference.inHours > 1 ? 's' : ''} ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} minute${difference.inMinutes > 1 ? 's' : ''} ago';
    } else {
      return 'Just now';
    }
  }
}