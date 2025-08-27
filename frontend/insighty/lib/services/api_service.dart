import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';
import '../models/feedback_model.dart';
import '../models/feedback_category.dart';
import '../models/analytics_model.dart';
import '../models/company_profile.dart';
import '../models/student_profile.dart';
import '../models/feedback_reply.dart';

class ApiService {
  static const String baseUrl = 'http://localhost:8000/api';
  static const String _contentType = 'application/json';

  static Future<Map<String, String>> _getHeaders() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw Exception('User not authenticated');
    }

    final token = await user.getIdToken();
    return {
      'Content-Type': _contentType,
      'Authorization': 'Bearer $token',
    };
  }

  static Future<Map<String, dynamic>> _handleResponse(http.Response response) async {
    final Map<String, dynamic> data = json.decode(response.body);
    
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return data;
    } else {
      throw Exception(data['detail'] ?? 'API Error: ${response.statusCode}');
    }
  }

  // User Management APIs
  static Future<Map<String, dynamic>> registerUser(Map<String, dynamic> userData) async {
    final headers = await _getHeaders();
    final response = await http.post(
      Uri.parse('$baseUrl/users/register'),
      headers: headers,
      body: json.encode(userData),
    );
    return _handleResponse(response);
  }

  static Future<UserModel> getUserProfile() async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse('$baseUrl/users/profile'),
      headers: headers,
    );
    final data = await _handleResponse(response);
    return UserModel.fromJson(data);
  }

  static Future<Map<String, dynamic>> updateCompanyProfile(CompanyProfile profile) async {
    final headers = await _getHeaders();
    final response = await http.put(
      Uri.parse('$baseUrl/users/company-profile'),
      headers: headers,
      body: json.encode(profile.toJson()),
    );
    return _handleResponse(response);
  }

  static Future<Map<String, dynamic>> updateStudentProfile(StudentProfile profile) async {
    final headers = await _getHeaders();
    final response = await http.put(
      Uri.parse('$baseUrl/users/student-profile'),
      headers: headers,
      body: json.encode(profile.toJson()),
    );
    return _handleResponse(response);
  }

  // Feedback APIs
  static Future<Map<String, dynamic>> createFeedback(FeedbackModel feedback) async {
    final headers = await _getHeaders();
    final response = await http.post(
      Uri.parse('$baseUrl/feedback'),
      headers: headers,
      body: json.encode(feedback.toJson()),
    );
    return _handleResponse(response);
  }

  static Future<List<FeedbackModel>> getFeedback({
    int limit = 10,
    int offset = 0,
    int? categoryId,
    int? rating,
  }) async {
    final headers = await _getHeaders();
    
    String queryString = 'limit=$limit&offset=$offset';
    if (categoryId != null) queryString += '&category_id=$categoryId';
    if (rating != null) queryString += '&rating=$rating';
    
    final response = await http.get(
      Uri.parse('$baseUrl/feedback?$queryString'),
      headers: headers,
    );
    
    final data = await _handleResponse(response);
    return (data['feedback'] as List)
        .map((f) => FeedbackModel.fromJson(f))
        .toList();
  }

  static Future<FeedbackModel> getFeedbackDetail(int feedbackId) async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse('$baseUrl/feedback/$feedbackId'),
      headers: headers,
    );
    final data = await _handleResponse(response);
    return FeedbackModel.fromJson(data);
  }

  static Future<Map<String, dynamic>> createFeedbackReply(int feedbackId, FeedbackReply reply) async {
    final headers = await _getHeaders();
    final response = await http.post(
      Uri.parse('$baseUrl/feedback/$feedbackId/reply'),
      headers: headers,
      body: json.encode(reply.toJson()),
    );
    return _handleResponse(response);
  }

  static Future<Map<String, dynamic>> reactToFeedback(int feedbackId, String reactionType) async {
    final headers = await _getHeaders();
    final response = await http.post(
      Uri.parse('$baseUrl/feedback/$feedbackId/react'),
      headers: headers,
      body: json.encode({'reaction_type': reactionType}),
    );
    return _handleResponse(response);
  }

  static Future<Map<String, dynamic>> removeReaction(int feedbackId, String reactionType) async {
    final headers = await _getHeaders();
    final response = await http.delete(
      Uri.parse('$baseUrl/feedback/$feedbackId/react/$reactionType'),
      headers: headers,
    );
    return _handleResponse(response);
  }

  // Categories and Tags APIs
  static Future<List<FeedbackCategory>> getFeedbackCategories() async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse('$baseUrl/categories'),
      headers: headers,
    );
    final data = await _handleResponse(response);
    return (data['categories'] as List)
        .map((c) => FeedbackCategory.fromJson(c))
        .toList();
  }

  static Future<List<String>> getFeedbackTags() async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse('$baseUrl/tags'),
      headers: headers,
    );
    final data = await _handleResponse(response);
    return (data['tags'] as List).map((t) => t['tag_name'] as String).toList();
  }

  // Analytics APIs
  static Future<AnalyticsData> getDashboardAnalytics() async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse('$baseUrl/analytics/dashboard'),
      headers: headers,
    );
    final data = await _handleResponse(response);
    return AnalyticsData.fromJson(data);
  }

  static Future<Map<String, dynamic>> getUserAnalytics() async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse('$baseUrl/analytics/user-feedback'),
      headers: headers,
    );
    return _handleResponse(response);
  }

  // Search APIs
  static Future<List<FeedbackModel>> searchFeedback(String query, {int limit = 10, int offset = 0}) async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse('$baseUrl/search/feedback?q=${Uri.encodeQueryComponent(query)}&limit=$limit&offset=$offset'),
      headers: headers,
    );
    final data = await _handleResponse(response);
    return (data['results'] as List)
        .map((f) => FeedbackModel.fromJson(f))
        .toList();
  }

  static Future<List<Map<String, dynamic>>> searchUsers(String query, {String? userType, int limit = 10}) async {
    final headers = await _getHeaders();
    
    String queryString = 'q=${Uri.encodeQueryComponent(query)}&limit=$limit';
    if (userType != null) queryString += '&user_type=$userType';
    
    final response = await http.get(
      Uri.parse('$baseUrl/users/search?$queryString'),
      headers: headers,
    );
    final data = await _handleResponse(response);
    return List<Map<String, dynamic>>.from(data['users']);
  }

  // Report API
  static Future<Map<String, dynamic>> reportFeedback(int feedbackId, String reason, String? description) async {
    final headers = await _getHeaders();
    final response = await http.post(
      Uri.parse('$baseUrl/feedback/$feedbackId/report'),
      headers: headers,
      body: json.encode({
        'report_reason': reason,
        'report_description': description,
      }),
    );
    return _handleResponse(response);
  }
}