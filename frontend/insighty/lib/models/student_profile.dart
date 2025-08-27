import 'dart:convert';

class StudentProfile {
  final String? studentId;
  final String? university;
  final String? major;
  final int? graduationYear;
  final double? gpa;
  final List<String>? skills;

  StudentProfile({
    this.studentId,
    this.university,
    this.major,
    this.graduationYear,
    this.gpa,
    this.skills,
  });

  factory StudentProfile.fromJson(Map<String, dynamic> json) {
    List<String>? skillsList;
    if (json['skills'] != null) {
      if (json['skills'] is String) {
        // Parse JSON string
        try {
          final dynamic parsed = jsonDecode(json['skills']);
          skillsList = List<String>.from(parsed);
        } catch (e) {
          skillsList = [];
        }
      } else if (json['skills'] is List) {
        skillsList = List<String>.from(json['skills']);
      }
    }

    return StudentProfile(
      studentId: json['student_id'],
      university: json['university'],
      major: json['major'],
      graduationYear: json['graduation_year'],
      gpa: json['gpa']?.toDouble(),
      skills: skillsList,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'student_id': studentId,
      'university': university,
      'major': major,
      'graduation_year': graduationYear,
      'gpa': gpa,
      'skills': skills,
    };
  }
}