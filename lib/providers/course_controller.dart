// Kadek Rica Cahyani - 2415051026

import 'package:flutter/foundation.dart';

import '../models/course.dart';
import '../repositories/course_repository.dart';

/// Tahap 5, 10, 11, 12, & 15: ChangeNotifier untuk mengelola state course,
/// shared favorites, dan async state (isLoading, error, try-catch-finally).
class CourseController extends ChangeNotifier {
  CourseController(this.repository);

  final LocalCourseRepository repository;

  final List<Course> _courses = [];
  final Set<String> _favorites = {};
  String _searchQuery = '';
  bool _onlyFavorites = false;

  // Tahap 11: Async state (loading & error)
  bool _isLoading = false;
  String? _error;

  /// Daftar seluruh course (read-only).
  List<Course> get courses => List<Course>.unmodifiable(_courses);

  /// Daftar kode course favorit (read-only).
  Set<String> get favorites => Set<String>.unmodifiable(_favorites);

  /// Tahap 13: Daftar objek Course yang sedang difavoritkan (Single Source of Truth).
  List<Course> get favoriteCourses => List<Course>.unmodifiable(
        _courses.where((course) => _favorites.contains(course.code)),
      );

  /// Jumlah course favorit.
  int get favoriteCount => _favorites.length;

  /// Query pencarian aktif saat ini.
  String get searchQuery => _searchQuery;

  /// Apakah filter hanya menampilkan course favorit.
  bool get onlyFavorites => _onlyFavorites;

  /// Status proses async sedang berlangsung.
  bool get isLoading => _isLoading;

  /// Pesan error jika loadCourses() gagal, atau null jika berhasil.
  String? get error => _error;

  /// Daftar course hasil filter pencarian dan filter favorit (read-only).
  List<Course> get filteredCourses {
    final normalizedQuery = _searchQuery.trim().toLowerCase();
    final result = _courses.where((course) {
      if (_onlyFavorites && !_favorites.contains(course.code)) {
        return false;
      }
      if (normalizedQuery.isEmpty) return true;
      return course.title.toLowerCase().contains(normalizedQuery) ||
          course.code.toLowerCase().contains(normalizedQuery) ||
          course.status.toLowerCase().contains(normalizedQuery);
    }).toList();
    return List<Course>.unmodifiable(result);
  }

  /// Tahap 11 & 15: Memuat daftar course secara async melalui Repository -> CourseService
  /// dengan alur isLoading -> try -> catch -> finally.
  Future<void> loadCourses({bool simulateError = false}) async {
    if (_isLoading) return;

    _isLoading = true;
    _error = null;
    // Kasus A: notifyListeners() wajib dipanggil agar listener/UI rebuild
    notifyListeners();

    try {
      // Jeda singkat agar state loading (CircularProgressIndicator) mudah diamati
      await Future<void>.delayed(const Duration(milliseconds: 600));

      // Kasus C: Meneruskan simulateError ke Repository -> CourseService
      final List<Course> result = await repository.getCourses(
        simulateError: simulateError,
      );
      _courses
        ..clear()
        ..addAll(result);
      debugPrint(
        'CourseController menerima ${result.length} course dari Repository: '
        '${result.map((c) => '${c.code} (${c.title})').join(', ')}',
      );
    } catch (e) {
      _error = e.toString();
      debugPrint('CourseController error saat loadCourses: $_error');
    } finally {
      _isLoading = false;
      // Kasus A: notifyListeners() wajib dipanggil agar listener/UI rebuild
      notifyListeners();
    }
  }

  bool isFavorite(String courseCode) => _favorites.contains(courseCode);

  void toggleFavorite(String courseCode) {
    if (!_favorites.add(courseCode)) {
      _favorites.remove(courseCode);
    }
    // Kasus A: notifyListeners() wajib dipanggil agar listener/UI rebuild
    notifyListeners();
  }

  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    // Kasus A: notifyListeners() wajib dipanggil agar listener/UI rebuild
    notifyListeners();
  }

  void toggleOnlyFavorites() {
    _onlyFavorites = !_onlyFavorites;
    // Kasus A: notifyListeners() wajib dipanggil agar listener/UI rebuild
    notifyListeners();
  }

  void clearFavorites() {
    if (_favorites.isEmpty) return;
    _favorites.clear();
    // Kasus A: notifyListeners() wajib dipanggil agar listener/UI rebuild
    notifyListeners();
  }

  void clearFilters() {
    if (_searchQuery.isEmpty && !_onlyFavorites) return;
    _searchQuery = '';
    _onlyFavorites = false;
    // Kasus A: notifyListeners() wajib dipanggil agar listener/UI rebuild
    notifyListeners();
  }
}
