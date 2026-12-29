// Kadek Rica Cahyani - 2415051026

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/course.dart';
import '../providers/course_controller.dart';
import '../providers/course_provider.dart';
import '../widgets/course_list_section.dart';
import '../widgets/course_summary.dart';
import '../widgets/model_course_card.dart';
import '../widgets/student_header.dart';
import '../widgets/summary_card.dart';

typedef HomePage = HomeScreen;

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    this.studentName = 'Kadek Rica Cahyani',
    this.studentId = '2415051026',
  });

  final String studentName;
  final String studentId;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const Color _royalBlue = Color(0xFF1D4ED8);

  // Tahap 1: Contoh Local State sederhana menggunakan setState()
  bool _showCourseSummary = false;

  // Tahap 15 (Kasus D): Local async state dengan pengecekan mounted sebelum setState()
  bool _isRunningLocalAsync = false;
  String? _localAsyncStatus;

  // Tahap 6: CourseController dikelola oleh ChangeNotifierProvider di MultiProvider
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Tahap 10 & 11: Alur UI -> CourseController -> LocalCourseRepository -> CourseService
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<CourseController>().loadCourses();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _toggleCourseSummary() {
    setState(() {
      _showCourseSummary = !_showCourseSummary;
    });
  }

  Future<void> _runLocalAsyncSimulation() async {
    if (_isRunningLocalAsync) return;
    setState(() {
      _isRunningLocalAsync = true;
      _localAsyncStatus = 'Menjalankan simulasi async lokal (1 detik)...';
    });

    await Future<void>.delayed(const Duration(seconds: 1));

    // Kasus D: cek mounted sebelum setState setelah async
    if (!mounted) return;

    setState(() {
      _isRunningLocalAsync = false;
      _localAsyncStatus =
          'Simulasi async lokal selesai aman (mounted = true) • ${widget.studentName} (${widget.studentId})';
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CourseProvider>();

    // Tahap 8: Contoh data JSON (Map<String, dynamic>) yang di-parse ke model Course
    const Map<String, dynamic> sampleCourseJson = {
      'code': 'PTI310',
      'title': 'State Management & Architecture',
      'credits': 3,
      'status': 'active',
    };
    final Course parsedCourse = Course.fromJson(sampleCourseJson);

    final int totalCredits = provider.courses.fold(
      0,
      (sum, course) => sum + course.credits,
    );
    final int activeCount = provider.courses
        .where((c) => c.status.toLowerCase() == 'active')
        .length;
    final int doneCount = provider.courses
        .where((c) => c.status.toLowerCase() == 'done')
        .length;
    final int plannedCount = provider.courses
        .where((c) => c.status.toLowerCase() == 'planned')
        .length;

    return Scaffold(
      appBar: AppBar(title: const Text('Course Explorer v2')),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final String layoutName = width < 600
              ? 'Compact'
              : width < 840
              ? 'Medium'
              : 'Expanded';

          final int columnCount = width < 600
              ? 1
              : width < 840
              ? 2
              : 3;

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            children: [
              StudentHeader(
                studentName: widget.studentName,
                studentId: widget.studentId,
              ),
              const SizedBox(height: 24),
              Text(
                'Selamat datang',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: const Color(0xFF1E3A8A),
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Ringkasan aktivitas belajarmu ada di sini.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Text(
                    'Ringkasan',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: const Color(0xFF1E3A8A),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    layoutName,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              GridView(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columnCount,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  mainAxisExtent: 88,
                ),
                children: const [
                  TotalCourseCountCard(),
                  FavoriteCountCard(),
                  SummaryCard(
                    title: 'Platform',
                    value: 'Flutter & Backend',
                    icon: Icons.cloud_done,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // Tahap 8: Card hasil parsing Course.fromJson(sampleCourseJson)
              ModelCourseCard(
                course: parsedCourse,
                studentName: widget.studentName,
                studentId: widget.studentId,
              ),
              const SizedBox(height: 16),
              // Tahap 1: Widget dengan Local State (show/hide ringkasan detail course)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 12,
                        runSpacing: 10,
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEFF6FF),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  _showCourseSummary
                                      ? Icons.visibility_rounded
                                      : Icons.visibility_off_outlined,
                                  size: 20,
                                  color: _royalBlue,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Ringkasan Detail Course',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(
                                          color: const Color(0xFF1E3A8A),
                                          fontWeight: FontWeight.w700,
                                        ),
                                  ),
                                  Text(
                                    'Local State • setState()',
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall
                                        ?.copyWith(
                                          color: Theme.of(
                                            context,
                                          ).colorScheme.onSurfaceVariant,
                                        ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          OutlinedButton.icon(
                            onPressed: _toggleCourseSummary,
                            icon: Icon(
                              _showCourseSummary
                                  ? Icons.expand_less_rounded
                                  : Icons.expand_more_rounded,
                              size: 18,
                            ),
                            label: Text(
                              _showCourseSummary ? 'Sembunyikan' : 'Tampilkan',
                            ),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 38),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (_showCourseSummary) ...[
                        const SizedBox(height: 14),
                        const Divider(height: 1, color: Color(0xFFDBEAFE)),
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            Chip(
                              label: Text('Total SKS: $totalCredits'),
                              backgroundColor: const Color(0xFFEFF6FF),
                              side: BorderSide.none,
                            ),
                            Chip(
                              label: Text('Active: $activeCount'),
                              backgroundColor: const Color(0xFFDCFCE7),
                              side: BorderSide.none,
                            ),
                            Chip(
                              label: Text('Done: $doneCount'),
                              backgroundColor: const Color(0xFFDBEAFE),
                              side: BorderSide.none,
                            ),
                            Chip(
                              label: Text('Planned: $plannedCount'),
                              backgroundColor: const Color(0xFFFEF3C7),
                              side: BorderSide.none,
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Mahasiswa: ${widget.studentName} (${widget.studentId})\n'
                          'Detail ringkasan ini hanya mengatur visibilitas di halaman ini menggunakan local state setState().',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurfaceVariant,
                                height: 1.45,
                              ),
                        ),
                      ] else ...[
                        const SizedBox(height: 10),
                        Text(
                          'Tekan tombol Tampilkan untuk melihat ringkasan detail SKS dan status course.',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurfaceVariant,
                              ),
                        ),
                      ],
                      const SizedBox(height: 12),
                      const Divider(height: 1, color: Color(0xFFDBEAFE)),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          OutlinedButton.icon(
                            onPressed: _isRunningLocalAsync
                                ? null
                                : _runLocalAsyncSimulation,
                            icon: _isRunningLocalAsync
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.timer_outlined, size: 18),
                            label: Text(
                              _isRunningLocalAsync
                                  ? 'Memproses Async...'
                                  : 'Simulasi Async Lokal',
                            ),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 38),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                            ),
                          ),
                          if (_localAsyncStatus case final status?)
                            Text(
                              status,
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    color: const Color(0xFF15803D),
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              // Tahap 7 & Tahap 11: Provider untuk Async State (loading, error, success)
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    'CourseController (Async State)',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: const Color(0xFF1E3A8A),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () =>
                            context.read<CourseController>().loadCourses(),
                        icon: const Icon(Icons.refresh_rounded, size: 18),
                        label: const Text('Muat Ulang'),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 38),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => context
                            .read<CourseController>()
                            .loadCourses(simulateError: true),
                        icon: const Icon(
                          Icons.error_outline_rounded,
                          size: 18,
                          color: Color(0xFFDC2626),
                        ),
                        label: const Text(
                          'Simulasikan Error',
                          style: TextStyle(color: Color(0xFFDC2626)),
                        ),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Color(0xFFFECACA)),
                          minimumSize: const Size(0, 38),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 8),
              CourseSummary(
                studentName: widget.studentName,
                studentId: widget.studentId,
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Builder(
                    builder: (context) {
                      final controller = context.watch<CourseController>();
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TextField(
                            controller: _searchController,
                            onChanged: (value) => context
                                .read<CourseController>()
                                .setSearchQuery(value),
                            decoration: InputDecoration(
                              hintText:
                                  'Cari judul, kode, atau status course...',
                              prefixIcon: const Icon(Icons.search_rounded),
                              suffixIcon: controller.searchQuery.isNotEmpty
                                  ? IconButton(
                                      tooltip: 'Hapus pencarian',
                                      icon: const Icon(Icons.close_rounded),
                                      onPressed: () {
                                        _searchController.clear();
                                        context
                                            .read<CourseController>()
                                            .setSearchQuery('');
                                      },
                                    )
                                  : null,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              FilterChip(
                                avatar: Icon(
                                  controller.onlyFavorites
                                      ? Icons.favorite_rounded
                                      : Icons.favorite_border_rounded,
                                  size: 16,
                                  color: controller.onlyFavorites
                                      ? const Color(0xFFDC2626)
                                      : null,
                                ),
                                label: const Text('Hanya Favorit'),
                                selected: controller.onlyFavorites,
                                onSelected: (_) => context
                                    .read<CourseController>()
                                    .toggleOnlyFavorites(),
                              ),
                              Text(
                                'Menampilkan ${controller.filteredCourses.length} dari ${controller.courses.length} course',
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.onSurfaceVariant,
                                    ),
                              ),
                            ],
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 12),
              AsyncCourseSection(
                studentName: widget.studentName,
                studentId: widget.studentId,
              ),
              const SizedBox(height: 24),
              Text(
                'Materi yang dipelajari',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: const Color(0xFF1E3A8A),
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              const Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  Chip(
                    avatar: Icon(Icons.api_rounded, size: 17),
                    label: Text('REST API'),
                    backgroundColor: Color(0xFFEFF6FF),
                    side: BorderSide.none,
                  ),
                  Chip(
                    avatar: Icon(Icons.sync_alt_rounded, size: 17),
                    label: Text('HTTP CRUD'),
                    backgroundColor: Color(0xFFEFF6FF),
                    side: BorderSide.none,
                  ),
                  Chip(
                    avatar: Icon(Icons.cloud_outlined, size: 17),
                    label: Text('Supabase'),
                    backgroundColor: Color(0xFFEFF6FF),
                    side: BorderSide.none,
                  ),
                  Chip(
                    avatar: Icon(Icons.storage_rounded, size: 17),
                    label: Text('PostgreSQL'),
                    backgroundColor: Color(0xFFEFF6FF),
                    side: BorderSide.none,
                  ),
                  Chip(
                    avatar: Icon(Icons.layers_outlined, size: 17),
                    label: Text('Repository Pattern'),
                    backgroundColor: Color(0xFFEFF6FF),
                    side: BorderSide.none,
                  ),
                  Chip(
                    avatar: Icon(Icons.devices_rounded, size: 17),
                    label: Text('Responsive UI'),
                    backgroundColor: Color(0xFFEFF6FF),
                    side: BorderSide.none,
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFDBEAFE)),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.info_outline, color: _royalBlue),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Course Data Manager membantu mengelola materi dan progres perkuliahan.',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
