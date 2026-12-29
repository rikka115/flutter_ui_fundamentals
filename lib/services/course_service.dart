// Kadek Rica Cahyani - 2415051026

import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/course.dart';

/// Tahap 9: Service / Data Source yang menangani pembacaan asset JSON
/// dan parsing data menjadi List<Course> menggunakan Course.fromJson().
class CourseService {
  static const String assetPath = 'assets/data/student_data.json';

  Future<List<Course>> loadCourses() async {
    final String jsonString = await rootBundle.loadString(assetPath);
    final Map<String, dynamic> decoded =
        jsonDecode(jsonString) as Map<String, dynamic>;
    final List<dynamic> rawCourses =
        (decoded['courses'] as List<dynamic>?) ?? <dynamic>[];

    return rawCourses
        .whereType<Map<String, dynamic>>()
        .map(Course.fromJson)
        .toList();
  }
}
