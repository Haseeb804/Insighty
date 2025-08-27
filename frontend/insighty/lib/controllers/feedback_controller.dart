import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/feedback_model.dart';
import '../models/feedback_category.dart';
import '../models/feedback_reply.dart';

class FeedbackController extends ChangeNotifier {
  List<FeedbackModel> _feedbackList = [];
  List<FeedbackCategory> _categories = [];
  List<String> _tags = [];
  bool _isLoading = false;
  String? _error;
  int _currentPage = 0;
  bool _hasMoreData = true;
  FeedbackModel? _selectedFeedback;

  // Getters
  List<FeedbackModel> get feedbackList => _feedbackList;
  List<FeedbackCategory> get categories => _categories;
  List<String> get tags => _tags;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get hasMoreData => _hasMoreData;
  FeedbackModel? get selectedFeedback => _selectedFeedback;

  // Load initial data
  Future<void> initialize() async {
    await Future.wait([
      loadCategories(),
      loadTags(),
      loadFeedback(refresh: true),
    ]);
  }

  // Load feedback categories
  Future<void> loadCategories() async {
    try {
      _categories = await ApiService.getFeedbackCategories();
      notifyListeners();
    } catch (e) {
      print('Error loading categories: $e');
    }
  }

  // Load feedback tags
  Future<void> loadTags() async {
    try {
      _tags = await ApiService.getFeedbackTags();
      notifyListeners();
    } catch (e) {
      print('Error loading tags: $e');
    }
  }

  // Load feedback list
  Future<void> loadFeedback({bool refresh = false, int? categoryId, int? rating}) async {
    if (refresh) {
      _currentPage = 0;
      _hasMoreData = true;
      _feedbackList.clear();
    }

    if (_isLoading || !_hasMoreData) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final feedback = await ApiService.getFeedback(
        limit: 10,
        offset: _currentPage * 10,
        categoryId: categoryId,
        rating: rating,
      );

      if (feedback.isEmpty) {
        _hasMoreData = false;
      } else {
        _feedbackList.addAll(feedback);
        _currentPage++;
      }
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  // Load specific feedback with details
  Future<void> loadFeedbackDetail(int feedbackId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _selectedFeedback = await ApiService.getFeedbackDetail(feedbackId);
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  // Create new feedback
  Future<bool> createFeedback(FeedbackModel feedback) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await ApiService.createFeedback(feedback);
      await loadFeedback(refresh: true); // Refresh the list
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Reply to feedback
  Future<bool> replyToFeedback(int feedbackId, FeedbackReply reply) async {
    try {
      await ApiService.createFeedbackReply(feedbackId, reply);
      
      // Refresh the selected feedback to show new reply
      if (_selectedFeedback?.id == feedbackId) {
        await loadFeedbackDetail(feedbackId);
      }
      
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  // React to feedback
  Future<void> reactToFeedback(int feedbackId, String reactionType) async {
    try {
      await ApiService.reactToFeedback(feedbackId, reactionType);
      
      // Update local data
      final feedbackIndex = _feedbackList.indexWhere((f) => f.id == feedbackId);
      if (feedbackIndex != -1) {
        // Refresh this specific feedback item
        await loadFeedbackDetail(feedbackId);
        _feedbackList[feedbackIndex] = _selectedFeedback!;
        notifyListeners();
      }
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  // Search feedback
  Future<List<FeedbackModel>> searchFeedback(String query) async {
    try {
      return await ApiService.searchFeedback(query);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return [];
    }
  }

  // Report feedback
  Future<bool> reportFeedback(int feedbackId, String reason, String? description) async {
    try {
      await ApiService.reportFeedback(feedbackId, reason, description);
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  void clearSelectedFeedback() {
    _selectedFeedback = null;
    notifyListeners();
  }
}