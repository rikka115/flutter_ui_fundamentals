// Kadek Rica Cahyani - 2415051026

/// Tahap 8: Model data Course untuk parsing JSON (fromJson) dan serialisasi (toJson).
class Course {
  final int? id;
  final String code;
  final String title;
  final int credits;
  final String status;

  const Course({
    this.id,
    required this.code,
    required this.title,
    required this.credits,
    this.status = 'planned',
  });

  factory Course.fromJson(Map<String, dynamic> json) {
    final dynamic rawCredits = json['credits'];
    final int parsedCredits = rawCredits is num
        ? rawCredits.toInt()
        : int.tryParse(rawCredits?.toString() ?? '') ?? 0;

    return Course(
      id: (json['id'] as num?)?.toInt(),
      code: (json['code'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      credits: parsedCredits,
      status: (json['status']?.toString().isNotEmpty ?? false)
          ? json['status'].toString()
          : 'planned',
    );
  }

  Map<String, dynamic> toJson() => {
        'code': code,
        'title': title,
        'credits': credits,
        'status': status,
      };
}
