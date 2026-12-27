import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class UserProfile {
  final String id;
  final String email;
  final String name;
  final String role;

  const UserProfile({
    required this.id,
    required this.email,
    required this.name,
    required this.role,
  });

  bool get isAdmin => role == 'admin';

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    return UserProfile(
      id: map['id'] as String,
      email: map['email']?.toString() ?? '',
      name: map['name']?.toString() ?? '',
      role: normalizeRole(map['role']),
    );
  }

  static String normalizeRole(Object? value) {
    final normalized = value?.toString().trim().toLowerCase();
    return normalized == 'admin' ? 'admin' : 'student';
  }
}

class ProfileService {
  final SupabaseClient _client = Supabase.instance.client;

  Future<UserProfile?> getMyProfile() async {
    final user = _client.auth.currentUser;
    if (user == null) return null;

    final data = await _client
        .from('profiles')
        .select()
        .eq('id', user.id)
        .maybeSingle();

    return data == null ? null : UserProfile.fromMap(data);
  }

  /// Memastikan baris profil user selalu tersedia di tabel `public.profiles`.
  /// Jika trigger `on_auth_user_created` belum sempat/gagal membuat baris profil,
  /// method ini mencoba membuat baris default (`role: 'student'`) secara aman.
  Future<UserProfile?> ensureProfile({String? name}) async {
    final user = _client.auth.currentUser;
    if (user == null) return null;

    final existing = await getMyProfile();
    if (existing != null) return existing;

    final fallbackName = (name?.trim().isNotEmpty ?? false)
        ? name!.trim()
        : (user.userMetadata?['name']?.toString().trim() ?? '');

    try {
      final inserted = await _client
          .from('profiles')
          .upsert(
            {
              'id': user.id,
              'email': user.email ?? '',
              'name': fallbackName,
              'role': 'student',
            },
            onConflict: 'id',
          )
          .select()
          .maybeSingle();

      return inserted == null ? null : UserProfile.fromMap(inserted);
    } on PostgrestException catch (e, st) {
      debugPrint(
        '[PROFILE] Gagal memastikan baris profiles [${e.code}]: ${e.message}\n$st',
      );
      return null;
    } catch (e, st) {
      debugPrint('[PROFILE] Error tidak terduga saat ensureProfile: $e\n$st');
      return null;
    }
  }

  Future<UserProfile> updateName(String newName) async {
    final user = _client.auth.currentUser;
    if (user == null) {
      throw StateError('Login diperlukan untuk memperbarui nama profil.');
    }

    final name = newName.trim();
    if (name.isEmpty) {
      throw ArgumentError.value(newName, 'newName', 'Nama tidak boleh kosong.');
    }

    final data = await _client
        .from('profiles')
        .update({'name': name})
        .eq('id', user.id)
        .select()
        .maybeSingle();

    if (data == null) {
      throw StateError('Profil tidak ditemukan atau tidak dapat diperbarui.');
    }

    return UserProfile.fromMap(data);
  }
}
