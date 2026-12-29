// Kadek Rica Cahyani - 2415051026

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app_keys.dart';
import '../config/supabase_config.dart';
import '../providers/profile_provider.dart';
import '../services/auth_service.dart';
import '../services/profile_service.dart';
import '../services/rls_security_test.dart';

typedef ProfilePage = ProfileScreen;

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    this.studentName = 'Kadek Rica Cahyani',
    this.studentId = '2415051026',
  });

  final String studentName;
  final String studentId;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const Color _royalBlue = Color(0xFF1D4ED8);

  final formKey = GlobalKey<FormState>();
  late final TextEditingController nameController;
  late final TextEditingController nimController;
  final feedbackController = TextEditingController();

  bool isSubmitting = false;
  bool isRunningRlsTest = false;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.studentName);
    nimController = TextEditingController(text: widget.studentId);
  }

  String _displayName(UserProfile? profile) {
    final name = profile?.name.trim() ?? '';
    return name.isNotEmpty ? name : widget.studentName;
  }

  @override
  void dispose() {
    nameController.dispose();
    nimController.dispose();
    feedbackController.dispose();
    super.dispose();
  }

  Future<void> submitForm() async {
    if (isSubmitting) return;

    FocusScope.of(context).unfocus();
    if (!(formKey.currentState?.validate() ?? false)) return;

    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Konfirmasi'),
          content: const Text('Apakah kamu yakin ingin mengirim feedback?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Kirim'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted || isSubmitting) return;

    setState(() {
      isSubmitting = true;
    });

    await Future<void>.delayed(const Duration(seconds: 1));

    if (!mounted) return;

    setState(() {
      isSubmitting = false;
    });

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Feedback berhasil dikirim!')));

    feedbackController.clear();
  }

  Future<void> editProfileName(UserProfile profile) async {
    final controller = TextEditingController(text: _displayName(profile));
    final dialogFormKey = GlobalKey<FormState>();
    final newName = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Ubah nama profil'),
        content: Form(
          key: dialogFormKey,
          child: TextFormField(
            controller: controller,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            maxLength: 80,
            decoration: const InputDecoration(
              labelText: 'Nama lengkap',
              prefixIcon: Icon(Icons.person_outline),
            ),
            validator: (value) => value == null || value.trim().isEmpty
                ? 'Nama tidak boleh kosong'
                : null,
            onFieldSubmitted: (value) {
              if (dialogFormKey.currentState?.validate() ?? false) {
                Navigator.pop(dialogContext, value.trim());
              }
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              if (dialogFormKey.currentState?.validate() ?? false) {
                Navigator.pop(dialogContext, controller.text.trim());
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    controller.dispose();

    if (newName == null || newName.trim().isEmpty || !mounted) return;
    try {
      await context.read<ProfileProvider>().updateName(newName);
      if (mounted) {
        messengerKey.currentState?.showSnackBar(
          const SnackBar(content: Text('Nama profil berhasil diperbarui.')),
        );
      }
    } on Object catch (error) {
      debugPrint('[ERROR] Gagal memperbarui nama profil: $error');
      if (mounted) {
        messengerKey.currentState?.showSnackBar(
          SnackBar(content: Text('Nama profil gagal diperbarui: $error')),
        );
      }
    }
  }

  Future<void> confirmLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(Icons.logout_rounded),
        title: const Text('Keluar dari akun?'),
        content: const Text(
          'Sesi akun ini akan diakhiri dan kamu perlu login kembali.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await AuthService.instance.logout();
    } on Object catch (error) {
      debugPrint('[ERROR] Logout gagal: $error');
      if (mounted) {
        messengerKey.currentState?.showSnackBar(
          SnackBar(content: Text('Logout gagal: $error')),
        );
      }
    }
  }

  Future<void> runRlsSecurityTest() async {
    if (isRunningRlsTest) return;
    setState(() => isRunningRlsTest = true);
    try {
      await RlsSecurityTest.runAsStudent();
    } on Object catch (error) {
      debugPrint('[ERROR] Uji RLS gagal dijalankan: $error');
      if (mounted) {
        messengerKey.currentState?.showSnackBar(
          SnackBar(content: Text('Uji RLS gagal dijalankan: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => isRunningRlsTest = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final profileState = context.watch<ProfileProvider>();
    final profile = profileState.profile;
    final role = profileState.role;
    final displayName = _displayName(profile);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil Saya'),
        actions: [
          if (SupabaseConfig.isConfigured)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: IconButton.filledTonal(
                tooltip: 'Logout',
                icon: const Icon(Icons.logout_rounded),
                onPressed: confirmLogout,
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Form(
                key: formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _ProfileHeroCard(
                      displayName: displayName,
                      studentId: widget.studentId,
                      role: role,
                      onEdit: profile == null || profileState.isUpdatingName
                          ? null
                          : () => editProfileName(profile),
                      isSaving: profileState.isUpdatingName,
                    ),
                    if (SupabaseConfig.isConfigured) ...[
                      const SizedBox(height: 16),
                      if (profileState.isLoading)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 20),
                          child: Center(child: CircularProgressIndicator()),
                        )
                      else if (profile != null)
                        _AccountDetailsCard(
                          displayName: displayName,
                          email: profile.email.isEmpty
                              ? 'Email tidak tersedia'
                              : profile.email,
                          role: role,
                        )
                      else if (profileState.error != null)
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Text(
                              'Profil gagal dimuat: ${profileState.error}',
                            ),
                          ),
                        ),
                      if (kDebugMode && profile?.role == 'student') ...[
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          onPressed: isRunningRlsTest
                              ? null
                              : runRlsSecurityTest,
                          icon: isRunningRlsTest
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.security_outlined),
                          label: Text(
                            isRunningRlsTest
                                ? 'Menguji RLS...'
                                : 'Uji keamanan RLS (debug)',
                          ),
                        ),
                      ],
                    ],
                    const SizedBox(height: 18),
                    Card(
                      color: Theme.of(context).colorScheme.surface,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: const BorderSide(color: Color(0xFFDBEAFE)),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                const CircleAvatar(
                                  foregroundColor: _royalBlue,
                                  backgroundColor: Color(0xFFEFF6FF),
                                  child: Icon(
                                    Icons.chat_bubble_outline_rounded,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Kirim Feedback',
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleLarge
                                            ?.copyWith(
                                              color: const Color(0xFF1E3A8A),
                                              fontWeight: FontWeight.w700,
                                            ),
                                      ),
                                      Text(
                                        'Bagikan saran untuk pengembangan aplikasi.',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(
                                              color: Theme.of(context)
                                                  .colorScheme
                                                  .onSurfaceVariant,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            TextFormField(
                              controller: nameController,
                              textCapitalization: TextCapitalization.words,
                              decoration: const InputDecoration(
                                labelText: 'Nama',
                                prefixIcon: Icon(Icons.person_outline),
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Nama wajib diisi';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 14),
                            TextFormField(
                              controller: nimController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'NIM',
                                prefixIcon: Icon(Icons.badge_outlined),
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'NIM wajib diisi';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 14),
                            TextFormField(
                              controller: feedbackController,
                              minLines: 3,
                              maxLines: 5,
                              decoration: const InputDecoration(
                                labelText: 'Feedback',
                                hintText: 'Tulis minimal 5 karakter',
                                alignLabelWithHint: true,
                                prefixIcon: Padding(
                                  padding: EdgeInsets.only(bottom: 48),
                                  child: Icon(
                                    Icons.chat_bubble_outline_rounded,
                                    color: _royalBlue,
                                  ),
                                ),
                              ),
                              validator: (value) {
                                if (value == null || value.trim().length < 5) {
                                  return 'Feedback minimal 5 karakter';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 18),
                            SizedBox(
                              height: 48,
                              width: double.infinity,
                              child: FilledButton.icon(
                                onPressed: isSubmitting ? null : submitForm,
                                style: FilledButton.styleFrom(
                                  backgroundColor: _royalBlue,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                icon: isSubmitting
                                    ? const SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : const Icon(Icons.send_rounded),
                                label: Text(
                                  isSubmitting
                                      ? 'Mengirim...'
                                      : 'Kirim Feedback',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ProfileHeroCard extends StatelessWidget {
  const _ProfileHeroCard({
    required this.displayName,
    required this.studentId,
    required this.role,
    required this.onEdit,
    required this.isSaving,
  });

  final String displayName;
  final String studentId;
  final String role;
  final VoidCallback? onEdit;
  final bool isSaving;

  @override
  Widget build(BuildContext context) {
    final isAdmin = role == 'admin';

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1E40AF), Color(0xFF3B82F6)],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1D4ED8).withValues(alpha: 0.18),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const CircleAvatar(
                radius: 32,
                backgroundColor: Colors.white,
                foregroundColor: Color(0xFF1E3A8A),
                child: Icon(Icons.person_rounded, size: 34),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      displayName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        height: 1.15,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'NIM: $studentId • Pendidikan Teknik Informatika',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 9),
                    _RoleBadge(isAdmin: isAdmin),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              IconButton(
                tooltip: 'Edit nama profil',
                onPressed: onEdit,
                style: IconButton.styleFrom(
                  foregroundColor: Colors.white,
                  backgroundColor: Colors.white.withValues(alpha: 0.14),
                ),
                icon: isSaving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.edit_rounded),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoleBadge extends StatelessWidget {
  const _RoleBadge({required this.isAdmin});

  final bool isAdmin;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isAdmin ? Icons.verified_user_rounded : Icons.school_rounded,
            size: 14,
            color: Colors.white,
          ),
          const SizedBox(width: 5),
          Text(
            'ROLE: ${isAdmin ? 'ADMIN' : 'STUDENT'}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.45,
            ),
          ),
        ],
      ),
    );
  }
}

class _AccountDetailsCard extends StatelessWidget {
  const _AccountDetailsCard({
    required this.displayName,
    required this.email,
    required this.role,
  });

  final String displayName;
  final String email;
  final String role;

  @override
  Widget build(BuildContext context) {
    final isAdmin = role == 'admin';

    return Card(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFDBEAFE)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.manage_accounts_outlined, color: Color(0xFF1E3A8A)),
                SizedBox(width: 9),
                Text(
                  'Informasi Akun',
                  style: TextStyle(
                    color: Color(0xFF1E3A8A),
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            _AccountInfoRow(
              icon: Icons.badge_rounded,
              label: 'Nama Lengkap',
              value: displayName,
              valueWeight: FontWeight.w700,
            ),
            _AccountInfoRow(
              icon: Icons.email_rounded,
              label: 'Email Terdaftar',
              value: email,
              valueWeight: FontWeight.w600,
            ),
            _AccountInfoRow(
              icon: Icons.admin_panel_settings_rounded,
              label: 'Hak Akses (Role)',
              value: isAdmin
                  ? 'Admin (Kelola Semua Course)'
                  : 'Student (Lihat & Favorit Course)',
              valueWeight: FontWeight.w700,
              isLast: true,
            ),
          ],
        ),
      ),
    );
  }
}

class _AccountInfoRow extends StatelessWidget {
  const _AccountInfoRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.valueWeight,
    this.isLast = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final FontWeight valueWeight;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: 9, bottom: isLast ? 8 : 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 19, color: const Color(0xFF1D4ED8)),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: Color(0xFF64748B),
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    color: const Color(0xFF0F172A),
                    fontSize: 13,
                    fontWeight: valueWeight,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
