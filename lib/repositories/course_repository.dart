// Kadek Rica Cahyani - 2415051026

import 'package:flutter/foundation.dart';

import '../models/course.dart';
import '../services/course_data_source.dart';
import '../services/course_service.dart';

/// Tahap 10: Repository Pattern untuk data course lokal (JSON asset).
/// Menerima CourseService melalui constructor dan menjadi perantara antara
/// CourseController dan CourseService.
class LocalCourseRepository {
  final CourseService service;

  LocalCourseRepository(this.service);

  Future<List<Course>> getCourses({bool simulateError = false}) async {
    final List<Course> result = await service.loadCourses(
      simulateError: simulateError,
    );
    debugPrint('Repository getCourses() memuat ${result.length} course');
    return result;
  }
}

/// Repository untuk integrasi Supabase/REST API yang digunakan oleh CourseProvider.
class CourseRepository {
  CourseRepository(this.dataSource);

  final CourseDataSource dataSource;

  Future<List<Course>> getCourses() => dataSource.getCourses();

  // Alias loadCourses for backwards compatibility
  Future<List<Course>> loadCourses() => getCourses();

  Future<Course> createCourse(Course course) =>
      dataSource.createCourse(course);

  Future<void> updateCourse(int id, Course course) =>
      dataSource.updateCourse(id, course);

  Future<void> deleteCourse(int id) =>
      dataSource.deleteCourse(id);
}
