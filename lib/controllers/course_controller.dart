// Kadek Rica Cahyani - 2415051026

import 'package:flutter/foundation.dart';

import '../models/course.dart';
import '../repositories/course_repository.dart';

/// Tahap 5 & Tahap 10: ChangeNotifier untuk mengelola state course secara terstruktur.
/// Mengambil data hanya melalui LocalCourseRepository (tidak memanggil CourseService,
/// rootBundle, maupun jsonDecode secara langsung).
class CourseController extends ChangeNotifier {
  CourseController(this.repository);

  final LocalCourseRepository repository;

  final List<Course> _courses = [
    const Course(
      code: 'PTI101',
      title: 'Pemrograman Mobile Flutter',
      credits: 3,
      status: 'active',
    ),
    const Course(
      code: 'PTI204',
      title: 'Struktur Data & Algoritma',
      credits: 3,
      status: 'done',
    ),
    const Course(
      code: 'PTI308',
      title: 'Arsitektur Perangkat Lunak',
      credits: 2,
      status: 'planned',
    ),
    const Course(
      code: 'PTI412',
      title: 'Pengujian & Kualitas Aplikasi',
      credits: 2,
      status: 'active',
    ),
  ];

  final Set<String> _favorites = {};
  String _searchQuery = '';
  bool _onlyFavorites = false;
  bool _isLoading = false;
  bool _hasLoadedFromRepository = false;
  String? _errorMessage;

  /// Daftar seluruh course (read-only).
  List<Course> get courses => List<Course>.unmodifiable(_courses);

  /// Daftar kode course favorit (read-only).
  Set<String> get favorites => Set<String>.unmodifiable(_favorites);

  /// Jumlah course favorit.
  int get favoriteCount => _favorites.length;

  /// Query pencarian aktif saat ini.
  String get searchQuery => _searchQuery;

  /// Apakah filter hanya menampilkan course favorit.
  bool get onlyFavorites => _onlyFavorites;

  bool get isLoading => _isLoading;
  bool get hasLoadedFromRepository => _hasLoadedFromRepository;
  String? get errorMessage => _errorMessage;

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

  /// Tahap 10: Memuat daftar course melalui Repository Pattern (repository.getCourses()).
  Future<void> loadCourses({bool forceReload = false}) async {
    if (_isLoading || (_hasLoadedFromRepository && !forceReload)) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final List<Course> result = await repository.getCourses();
      _courses
        ..clear()
        ..addAll(result);
      _hasLoadedFromRepository = true;
      debugPrint(
        'CourseController menerima ${result.length} course dari Repository: '
        '${result.map((c) => '${c.code} (${c.title})').join(', ')}',
      );
    } on Object catch (error) {
      _errorMessage = error.toString();
      debugPrint('CourseController gagal memuat courses dari Repository: $error');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  bool isFavorite(String courseCode) => _favorites.contains(courseCode);

  void toggleFavorite(String courseCode) {
    if (!_favorites.add(courseCode)) {
      _favorites.remove(courseCode);
    }
    notifyListeners();
  }

  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }

  void toggleOnlyFavorites() {
    _onlyFavorites = !_onlyFavorites;
    notifyListeners();
  }

  void clearFavorites() {
    if (_favorites.isEmpty) return;
    _favorites.clear();
    notifyListeners();
  }

  void clearFilters() {
    if (_searchQuery.isEmpty && !_onlyFavorites) return;
    _searchQuery = '';
    _onlyFavorites = false;
    notifyListeners();
  }
}
