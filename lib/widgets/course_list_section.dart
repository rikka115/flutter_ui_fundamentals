// Kadek Rica Cahyani - 2415051026

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/course_controller.dart';
import '../screens/detail_page.dart';
import 'course_card.dart';

/// Tahap 11: Widget yang menampilkan 3 kondisi Async State dari CourseController:
/// 1) isLoading == true -> CircularProgressIndicator
/// 2) error != null     -> Pesan error + tombol Coba Lagi
/// 3) Sukses            -> Daftar course (CourseList)
class AsyncCourseSection extends StatelessWidget {
  const AsyncCourseSection({
    super.key,
    required this.studentName,
    required this.studentId,
  });

  final String studentName;
  final String studentId;

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<CourseController>();

    if (controller.isLoading) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 14),
              Text(
                'Memuat data course...',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: const Color(0xFF1E3A8A),
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '$studentName ($studentId)',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final errorMessage = controller.error;
    if (errorMessage != null) {
      return Card(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Color(0xFFFECACA)),
        ),
        color: const Color(0xFFFEF2F2),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                size: 40,
                color: Color(0xFFDC2626),
              ),
              const SizedBox(height: 10),
              Text(
                'Gagal Memuat Data Course',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: const Color(0xFF991B1B),
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                errorMessage,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Color(0xFF7F1D1D), fontSize: 13),
              ),
              const SizedBox(height: 6),
              Text(
                '$studentName ($studentId)',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: const Color(0xFF991B1B),
                ),
              ),
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: () =>
                    context.read<CourseController>().loadCourses(),
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    return const CourseList();
  }
}

class CourseList extends StatelessWidget {
  const CourseList({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<CourseController>();
    final courses = controller.filteredCourses;
    debugPrint('Rebuild CourseList: ${courses.length} items');

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'CourseList & CourseCard',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: const Color(0xFF1E3A8A),
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Tekan ikon hati untuk toggle favorit, atau ketuk kartu untuk membuka DetailPage.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            if (courses.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Center(
                  child: Text(
                    'Tidak ada course yang cocok dengan pencarian/filter.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              )
            else
              ...courses.map((course) {
                final bool isFavorite = controller.isFavorite(course.code);
                return Padding(
                  padding: EdgeInsets.only(
                    bottom: course == courses.last ? 0 : 10,
                  ),
                  child: SizedBox(
                    height: 164,
                    child: CourseCard(
                      course: course,
                      isFavorite: isFavorite,
                      onFavorite: () => context
                          .read<CourseController>()
                          .toggleFavorite(course.code),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => DetailPage(course: course),
                          ),
                        );
                      },
                    ),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}
