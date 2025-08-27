import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/user_model.dart';
import '../models/company_profile.dart';
import '../models/student_profile.dart';

class ProfileController extends ChangeNotifier {
  UserModel? _userProfile;
  bool _isLoading = false;
  String? _error;

  UserModel? get userProfile => _userProfile;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadUserProfile() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _userProfile = await ApiService.getUserProfile();
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> updateCompanyProfile(CompanyProfile profile) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await ApiService.updateCompanyProfile(profile);
      await loadUserProfile(); // Refresh profile data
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

  Future<bool> updateStudentProfile(StudentProfile profile) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await ApiService.updateStudentProfile(profile);
      await loadUserProfile(); // Refresh profile data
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

  void clearError() {
    _error = null;
    notifyListeners();
  }
}