import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';
import '../services/api_service.dart';
import '../models/user_model.dart';

class AuthController extends ChangeNotifier {
  UserModel? _currentUser;
  bool _isLoading = false;
  String? _error;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _currentUser != null;

  AuthController() {
    // Listen to auth state changes
    AuthService.authStateChanges.listen((User? user) {
      if (user != null) {
        _loadUserProfile();
      } else {
        _currentUser = null;
        notifyListeners();
      }
    });
  }

  Future<void> _loadUserProfile() async {
    try {
      _currentUser = await ApiService.getUserProfile();
      notifyListeners();
    } catch (e) {
      print('Error loading user profile: $e');
      // User might not be registered in our system yet
    }
  }

  Future<bool> signUp(String email, String password, String displayName, String userType) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Create Firebase user
      final userCredential = await AuthService.signUpWithEmailPassword(email, password);
      
      // Update Firebase profile
      await AuthService.updateProfile(displayName: displayName);

      // Register user in our database
      await ApiService.registerUser({
        'email': email,
        'display_name': displayName,
        'user_type': userType,
      });

      // Load user profile
      await _loadUserProfile();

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

  Future<bool> signIn(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await AuthService.signInWithEmailPassword(email, password);
      await _loadUserProfile();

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

  Future<void> signOut() async {
    await AuthService.signOut();
    _currentUser = null;
    notifyListeners();
  }

  Future<bool> sendPasswordResetEmail(String email) async {
    try {
      await AuthService.sendPasswordResetEmail(email);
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
}