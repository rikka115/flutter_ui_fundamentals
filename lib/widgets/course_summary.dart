// Kadek Rica Cahyani - 2415051026

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/course_controller.dart';

/// Tahap 7: Menggunakan `Consumer<CourseController>` hanya pada bagian kecil UI
/// (badge jumlah favorit dan chip ringkasan) agar area rebuild terbatas.
class CourseSummary extends StatelessWidget {
  const CourseSummary({
    super.key,
    required this.studentName,
    required this.studentId,
  });

  final String studentName;
  final String studentId;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEE2E2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.favorite_rounded,
                    size: 20,
                    color: Color(0xFFDC2626),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'CourseSummary',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              color: const Color(0xFF1E3A8A),
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      Text(
                        '$studentName ($studentId)',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Consumer dibatasi hanya pada badge status favorit & daftar chip
            Consumer<CourseController>(
              builder: (context, controller, _) {
                debugPrint('Rebuild Consumer badge: ${controller.favoriteCount}');
                final favorites = controller.favorites;
                final totalCourses = controller.courses.length;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEF2F2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.favorite_rounded,
                                size: 14,
                                color: Color(0xFFDC2626),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                '${controller.favoriteCount} dari $totalCourses course difavoritkan',
                                style: const TextStyle(
                                  color: Color(0xFFDC2626),
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (favorites.isNotEmpty)
                          TextButton(
                            onPressed: () => context
                                .read<CourseController>()
                                .clearFavorites(),
                            child: const Text('Reset'),
                          ),
                      ],
                    ),
                    if (favorites.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: favorites
                            .map(
                              (code) => InputChip(
                                avatar: const Icon(
                                  Icons.favorite_rounded,
                                  size: 16,
                                  color: Color(0xFFDC2626),
                                ),
                                label: Text(code),
                                backgroundColor: const Color(0xFFFEF2F2),
                                side: BorderSide.none,
                                onDeleted: () => context
                                    .read<CourseController>()
                                    .toggleFavorite(code),
                                deleteButtonTooltipMessage: 'Hapus dari favorit',
                              ),
                            )
                            .toList(),
                      ),
                    ] else ...[
                      const SizedBox(height: 8),
                      Text(
                        'Belum ada course favorit. Tekan ikon hati pada CourseCard untuk menandai favorit.',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
