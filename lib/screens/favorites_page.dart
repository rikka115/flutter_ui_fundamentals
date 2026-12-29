// Kadek Rica Cahyani - 2415051026

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/course_controller.dart';
import '../widgets/course_card.dart';
import 'detail_page.dart';

/// Tahap 13: Halaman Favorit yang membaca shared state CourseController.favoriteCourses
/// secara reaktif dan tersinkronisasi dua arah dengan HomeScreen dan DetailPage.
class FavoritesPage extends StatelessWidget {
  const FavoritesPage({
    super.key,
    this.studentName = 'Kadek Rica Cahyani',
    this.studentId = '2415051026',
  });

  final String studentName;
  final String studentId;

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<CourseController>();
    final favorites = controller.favoriteCourses;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Course Explorer v2 • Favorit'),
        actions: [
          if (favorites.isNotEmpty)
            TextButton(
              onPressed: () =>
                  context.read<CourseController>().clearFavorites(),
              child: const Text('Reset'),
            ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF1E40AF), Color(0xFF3B82F6)],
                ),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.favorite_rounded,
                    color: Colors.white,
                    size: 26,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Course Explorer v2 • Koleksi Favorit',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${favorites.length} course tersimpan • $studentName ($studentId)',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: favorites.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.favorite_border_rounded,
                            size: 64,
                            color: Theme.of(context).colorScheme.outline,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Belum Ada Course Favorit',
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Tandai ikon hati pada course di halaman Home atau Detail untuk menambahkannya ke daftar favorit.',
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  )
                : LayoutBuilder(
                    builder: (context, constraints) {
                      final width = constraints.maxWidth;
                      final columns = width < 600 ? 1 : (width < 840 ? 2 : 3);

                      return GridView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                        itemCount: favorites.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: columns,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          mainAxisExtent: 174,
                        ),
                        itemBuilder: (context, index) {
                          final item = favorites[index];
                          return CourseCard(
                            course: item,
                            isFavorite: controller.isFavorite(item.code),
                            onFavorite: () => context
                                .read<CourseController>()
                                .toggleFavorite(item.code),
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => DetailPage(
                                    course: item,
                                    studentName: studentName,
                                    studentId: studentId,
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
