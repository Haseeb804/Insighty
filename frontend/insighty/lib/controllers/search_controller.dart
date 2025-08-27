import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';
import '../models/feedback_model.dart';

class SearchController extends ChangeNotifier {
  List<FeedbackModel> _searchResults = [];
  List<Map<String, dynamic>> _userSearchResults = [];
  List<String> _searchHistory = [];
  bool _isLoading = false;
  String? _error;
  String _currentQuery = '';

  List<FeedbackModel> get searchResults => _searchResults;
  List<Map<String, dynamic>> get userSearchResults => _userSearchResults;
  List<String> get searchHistory => _searchHistory;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get currentQuery => _currentQuery;

  SearchController() {
    _loadSearchHistory();
  }

  void _loadSearchHistory() {
    _searchHistory = StorageService.getSearchHistory();
    notifyListeners();
  }

  Future<void> searchFeedback(String query) async {
    if (query.trim().isEmpty) return;

    _currentQuery = query;
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _searchResults = await ApiService.searchFeedback(query);
      await StorageService.addSearchHistory(query);
      _loadSearchHistory();
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> searchUsers(String query, {String? userType}) async {
    if (query.trim().isEmpty) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _userSearchResults = await ApiService.searchUsers(query, userType: userType);
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> clearSearchHistory() async {
    await StorageService.clearSearchHistory();
    _loadSearchHistory();
  }

  void clearResults() {
    _searchResults.clear();
    _userSearchResults.clear();
    _currentQuery = '';
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}