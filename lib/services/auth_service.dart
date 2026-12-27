import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'profile_service.dart';

class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  SupabaseClient get _client => Supabase.instance.client;

  User? get currentUser => _client.auth.currentUser;
  Session? get currentSession => _client.auth.currentSession;

  bool get isLoggedIn => currentSession != null;

  Future<AuthResponse> register({
    required String email,
    required String password,
    String name = '',
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    final cleanName = name.trim();

    debugPrint('[AUTH] Mencoba register email=$cleanEmail');
    final res = await _client.auth.signUp(
      email: cleanEmail,
      password: password,
      data: {'name': cleanName},
    );

    debugPrint(
      '[AUTH] Hasil signUp: userId=${res.user?.id}, '
      'hasSession=${res.session != null}, '
      'identities=${res.user?.identities?.length}',
    );

    if (res.session != null) {
      await ProfileService().ensureProfile(name: cleanName);
    }

    return res;
  }

  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    final cleanEmail = email.trim().toLowerCase();

    debugPrint('[AUTH] Mencoba login email=$cleanEmail');
    final res = await _client.auth.signInWithPassword(
      email: cleanEmail,
      password: password,
    );

    debugPrint(
      '[AUTH] Hasil login: userId=${res.user?.id}, '
      'hasSession=${res.session != null}',
    );

    if (res.session != null) {
      await ProfileService().ensureProfile();
    }

    return res;
  }

  Future<void> logout() => _client.auth.signOut();

  /// Cek apakah Supabase mengembalikan duplicate-user tersembunyi
  /// (terjadi saat Confirm email aktif dan email sudah pernah terdaftar).
  bool isDuplicateSignUpResponse(AuthResponse res) {
    final identities = res.user?.identities;
    return res.user != null && identities != null && identities.isEmpty;
  }

  /// Mencatat error asli ke console dan mengubahnya menjadi pesan informatif
  /// yang tetap menampilkan pesan asli dari Supabase / jaringan.
  String formatAuthError(
    Object error, [
    StackTrace? stackTrace,
    String action = 'Auth',
  ]) {
    debugPrint('[AUTH][$action] Error asli: $error');
    if (stackTrace != null) {
      debugPrint('[AUTH][$action] StackTrace:\n$stackTrace');
    }

    if (error is AuthException) {
      final msg = error.message;
      final lower = msg.toLowerCase();
      final code = error.code ?? '';
      final status = error.statusCode ?? '-';

      debugPrint(
        '[AUTH][$action] AuthException status=$status code=$code message=$msg',
      );

      if (code == 'email_not_confirmed' ||
          lower.contains('email not confirmed')) {
        return 'Email belum dikonfirmasi ($msg). Cek inbox/spam atau matikan '
            '"Confirm email" di Dashboard Supabase.';
      }
      if (code == 'over_email_send_rate_limit' ||
          status == '429' ||
          lower.contains('rate limit')) {
        return 'Batas pengiriman email tercapai ($msg). Matikan "Confirm email" '
            'di Dashboard Supabase atau tunggu beberapa menit.';
      }
      if (code == 'user_already_exists' ||
          lower.contains('already registered') ||
          lower.contains('already exists')) {
        return 'Email sudah terdaftar ($msg). Silakan login atau gunakan email lain.';
      }
      if (code == 'invalid_credentials' ||
          lower.contains('invalid login credentials')) {
        return 'Email atau password salah ($msg). Jika lupa password, buat akun baru dengan email lain.';
      }
      if (lower.contains('database error saving new user')) {
        return 'Gagal menyimpan user baru di database Supabase ($msg). '
            'Periksa trigger handle_new_user & tabel profiles di SQL Editor.';
      }
      if (lower.contains('signup') && lower.contains('disabled')) {
        return 'Pendaftaran akun baru dinonaktifkan di Supabase ($msg). '
            'Aktifkan "Allow new users to sign up" di Dashboard Supabase.';
      }

      final detail = code.isNotEmpty ? '$status/$code' : status;
      return 'Auth Error [$detail]: $msg';
    }

    if (error is PostgrestException) {
      debugPrint(
        '[AUTH][$action] PostgrestException code=${error.code} '
        'details=${error.details} message=${error.message}',
      );
      return 'Database/RLS Error [${error.code ?? '-'}]: ${error.message}';
    }

    return '$action gagal: $error';
  }
}
