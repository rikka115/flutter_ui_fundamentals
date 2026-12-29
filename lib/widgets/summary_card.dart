// Kadek Rica Cahyani - 2415051026

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/course_controller.dart';

class SummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const SummaryCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(icon, size: 22, color: const Color(0xFF1D4ED8)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: const Color(0xFF1E3A8A),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Widget kecil untuk menampilkan jumlah course dari CourseController.
class TotalCourseCountCard extends StatelessWidget {
  const TotalCourseCountCard({super.key});

  @override
  Widget build(BuildContext context) {
    final int totalCourses = context.watch<CourseController>().courses.length;
    return SummaryCard(
      title: 'Total Course',
      value: totalCourses.toString(),
      icon: Icons.menu_book,
    );
  }
}

/// Tahap 7: Widget kecil terpisah yang menggunakan `context.watch<CourseController>()`
/// khusus untuk menampilkan jumlah favorit.
class FavoriteCountCard extends StatelessWidget {
  const FavoriteCountCard({super.key});

  @override
  Widget build(BuildContext context) {
    final int favoriteCount = context.watch<CourseController>().favoriteCount;
    debugPrint('Rebuild FavoriteCount (watch): $favoriteCount');
    return SummaryCard(
      title: 'Favorit',
      value: favoriteCount.toString(),
      icon: Icons.favorite,
    );
  }
}
