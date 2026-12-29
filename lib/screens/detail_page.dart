// Kadek Rica Cahyani - 2415051026

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/course.dart';
import '../providers/course_controller.dart';

/// Tahap 13: Halaman Detail Course yang membaca dan mengubah status favorit
/// secara reaktif melalui CourseController (Shared State lintas screen).
class DetailPage extends StatelessWidget {
  const DetailPage({
    super.key,
    required this.course,
    this.studentName = 'Kadek Rica Cahyani',
    this.studentId = '2415051026',
  });

  final Course course;
  final String studentName;
  final String studentId;

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'active':
        return const Color(0xFF15803D);
      case 'done':
        return const Color(0xFF1D4ED8);
      case 'planned':
      default:
        return const Color(0xFFB45309);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isFavorite = context.watch<CourseController>().isFavorite(
      course.code,
    );
    final Color statusColor = _statusColor(course.status);

    return Scaffold(
      appBar: AppBar(
        title: Text('Course Explorer v2 • ${course.code}'),
        actions: [
          IconButton(
            tooltip: isFavorite ? 'Hapus dari Favorit' : 'Tambah ke Favorit',
            icon: Icon(
              isFavorite
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
              color: isFavorite ? const Color(0xFFDC2626) : null,
            ),
            onPressed: () =>
                context.read<CourseController>().toggleFavorite(course.code),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF1E40AF), Color(0xFF3B82F6)],
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              course.code,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: isFavorite
                                  ? const Color(0xFFFEE2E2)
                                  : Colors.white.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  isFavorite
                                      ? Icons.favorite_rounded
                                      : Icons.favorite_border_rounded,
                                  size: 14,
                                  color: isFavorite
                                      ? const Color(0xFFDC2626)
                                      : Colors.white,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  isFavorite
                                      ? 'Difavoritkan'
                                      : 'Belum Difavoritkan',
                                  style: TextStyle(
                                    color: isFavorite
                                        ? const Color(0xFFDC2626)
                                        : Colors.white,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        course.title,
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '$studentName ($studentId)',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Informasi Lengkap Course',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                color: const Color(0xFF1E3A8A),
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                        const SizedBox(height: 14),
                        _DetailRow(label: 'Kode Course', value: course.code),
                        const Divider(height: 20, color: Color(0xFFEFF6FF)),
                        _DetailRow(label: 'Judul Course', value: course.title),
                        const Divider(height: 20, color: Color(0xFFEFF6FF)),
                        _DetailRow(
                          label: 'Jumlah SKS',
                          value: '${course.credits} SKS',
                        ),
                        const Divider(height: 20, color: Color(0xFFEFF6FF)),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Status',
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onSurfaceVariant,
                                  ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: statusColor.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                course.status.toUpperCase(),
                                style: TextStyle(
                                  color: statusColor,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: 20, color: Color(0xFFEFF6FF)),
                        _DetailRow(
                          label: 'Status Favorit',
                          value: isFavorite
                              ? 'Difavoritkan'
                              : 'Belum Difavoritkan',
                        ),
                        const Divider(height: 20, color: Color(0xFFEFF6FF)),
                        _DetailRow(
                          label: 'Mahasiswa',
                          value: '$studentName ($studentId)',
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  height: 48,
                  child: FilledButton.icon(
                    onPressed: () => context
                        .read<CourseController>()
                        .toggleFavorite(course.code),
                    style: FilledButton.styleFrom(
                      backgroundColor: isFavorite
                          ? const Color(0xFFDC2626)
                          : const Color(0xFF1D4ED8),
                    ),
                    icon: Icon(
                      isFavorite
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                    ),
                    label: Text(
                      isFavorite ? 'Hapus dari Favorit' : 'Tambahkan ke Favorit',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(width: 16),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(
              color: Color(0xFF1E3A8A),
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}
