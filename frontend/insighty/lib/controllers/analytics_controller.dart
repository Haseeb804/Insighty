import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/analytics_model.dart';

class AnalyticsController extends ChangeNotifier {
  AnalyticsData? _dashboardData;
  Map<String, dynamic>? _userAnalytics;
  bool _isLoading = false;
  String? _error;

  AnalyticsData? get dashboardData => _dashboardData;
  Map<String, dynamic>? get userAnalytics => _userAnalytics;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadDashboardAnalytics() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _dashboardData = await ApiService.getDashboardAnalytics();
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadUserAnalytics() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _userAnalytics = await ApiService.getUserAnalytics();
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}