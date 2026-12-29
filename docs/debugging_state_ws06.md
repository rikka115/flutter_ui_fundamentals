# Dokumentasi Debugging State Management (Worksheet Pertemuan 6 — Tahap 15)

- **Nama:** Kadek Rica Cahyani
- **NIM:** 2415051026
- **Aplikasi:** Course Explorer v2 (`flutter_ui_fundamentals`)

---

## Ringkasan 4 Kasus Debugging

### Kasus A — Lupa Memanggil `notifyListeners()` pada `ChangeNotifier`
- **Lokasi Kode:** `lib/providers/course_controller.dart` (`CourseController`)
- **Skenario Uji:** Mengubah state pada `CourseController` (misalnya `toggleFavorite()`, `loadCourses()`, `setSearchQuery()`, `toggleOnlyFavorites()`, `clearFavorites()`, atau `clearFilters()`) tanpa memanggil `notifyListeners()`.
- **Gejala / Error:** Tidak muncul error runtime di console, tetapi UI tidak ikut berubah meskipun data internal (`_favorites`, `_courses`, `_isLoading`) sebenarnya sudah berubah. Widget yang mendengarkan via `context.watch` atau `Consumer` tetap menampilkan tampilan lama hingga terjadi rebuild dari pemicu lain.
- **Cara Perbaikan:** Memastikan setiap method yang mengubah state di `CourseController` memanggil `notifyListeners()` setelah mutasi state selesai (termasuk di awal dan blok `finally` pada `loadCourses()`).

---

### Kasus B — Membaca Provider dari `BuildContext` di Atas `ChangeNotifierProvider`
- **Lokasi Kode:** `lib/main.dart` (`MultiProvider`)
- **Skenario Uji:** Memanggil `Provider.of<CourseController>(context)`, `context.watch<CourseController>()`, atau `context.read<CourseController>()` menggunakan `BuildContext` yang berada sejajar atau di atas `MultiProvider` / `ChangeNotifierProvider`.
- **Gejala / Error:** Aplikasi melempar runtime error **`ProviderNotFoundException: Error: Could not find the correct Provider<CourseController> above this ... Widget`**.
- **Cara Perbaikan:** Menempatkan `MultiProvider` di root aplikasi (`runApp(MultiProvider(... child: const MyApp()))`) dan memastikan seluruh pemanggilan `context.watch` / `context.read` / `Consumer` dilakukan pada `BuildContext` milik widget turunan di bawah `MultiProvider` (atau membungkus bagian terkait dengan `Builder`).

---

### Kasus C — Error pada Lapisan `CourseService` Tidak Ditangani
- **Lokasi Kode:**
  - `lib/services/course_service.dart` (`CourseService.loadCourses({bool simulateError = false})`)
  - `lib/repositories/course_repository.dart` (`LocalCourseRepository.getCourses({bool simulateError = false})`)
  - `lib/providers/course_controller.dart` (`CourseController.loadCourses({bool simulateError = false})`)
  - `lib/widgets/course_list_section.dart` (`AsyncCourseSection`)
- **Skenario Uji:** Menekan tombol **Simulasikan Error** di halaman Home sehingga `CourseService.loadCourses(simulateError: true)` melempar `Exception('Gagal memuat data dari CourseService (Simulasi Kasus C)')`.
- **Gejala / Error:** Jika tidak ada penanganan `try–catch–finally`, exception async menjadi *unhandled exception*, indikator loading (`isLoading`) bisa terjebak `true` selamanya, dan pengguna tidak mendapatkan informasi error atau cara memulihkannya.
- **Cara Perbaikan:** Membungkus pemanggilan `await repository.getCourses(simulateError: simulateError)` di dalam `try–catch–finally` pada `CourseController.loadCourses()`, menyimpan pesan ke `_error`, mereset `_isLoading = false` di `finally`, memanggil `notifyListeners()`, dan menampilkan kartu error beserta tombol **Coba Lagi** di `AsyncCourseSection`.

---

### Kasus D — Memanggil `setState()` Setelah Proses `async` Saat Widget Sudah Unmounted
- **Lokasi Kode:** `lib/screens/home_screen.dart` (`_HomeScreenState._runLocalAsyncSimulation()`)
- **Skenario Uji:** Menekan tombol **Simulasi Async Lokal** yang menjalankan `await Future.delayed(const Duration(seconds: 1))`, lalu widget ditutup/dipindah sebelum proses `Future` selesai.
- **Gejala / Error:** Tanpa pengecekan `mounted`, pemanggilan `setState(...)` setelah `await` pada widget yang sudah di-dispose memicu error **`FlutterError: setState() called after dispose()`**.
- **Cara Perbaikan:** Menambahkan guard `if (!mounted) return;` tepat setelah `await` dan sebelum memanggil `setState(...)`, sehingga pembaruan state lokal hanya dijalankan bila widget masih terpasang di widget tree (`mounted == true`).
