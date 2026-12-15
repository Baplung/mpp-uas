import 'package:flutter/material.dart';

import '../models/user.dart';
import '../services/auth_service.dart';
import '../utils/formatters.dart';
import '../widgets/auth_fields.dart';

/// Halaman profil yang dibuka dari avatar di Beranda.
///
/// Berisi menu Edit Profil, Booking Saya, Destinasi Tersimpan, Bantuan,
/// Tentang Aplikasi, dan Keluar.
class ProfilePage extends StatefulWidget {
  final AuthService authService;
  final User user;
  final ValueChanged<User> onProfileUpdated;
  final VoidCallback onLogout;

  /// Pindah ke tab MainShell: 3 = Riwayat, 4 = Tersimpan.
  final ValueChanged<int> onOpenTab;

  const ProfilePage({
    super.key,
    required this.authService,
    required this.user,
    required this.onProfileUpdated,
    required this.onLogout,
    required this.onOpenTab,
  });

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late User _user = widget.user;

  Future<void> _editProfile() async {
    final updated = await showModalBottomSheet<User>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) =>
          _EditProfileSheet(authService: widget.authService, user: _user),
    );

    if (updated != null && mounted) {
      setState(() => _user = updated);
      widget.onProfileUpdated(updated);
    }
  }

  void _openTab(int index) {
    Navigator.of(context).pop();
    widget.onOpenTab(index);
  }

  Future<void> _confirmLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Keluar dari akun?'),
        content: const Text(
          'Kamu perlu masuk lagi untuk melihat booking dan destinasi tersimpan.',
          style: TextStyle(fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFBA1A1A),
            ),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    await widget.authService.logout();
    if (!mounted) return;

    // Tutup halaman profil dulu supaya tidak menumpuk di atas LoginPage.
    Navigator.of(context).pop();
    widget.onLogout();
  }

  void _showHelp() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Bantuan'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _HelpItem(
              icon: Icons.place_outlined,
              text:
                  'Ubah lokasi lewat tombol lokasi di Beranda agar jarak dan '
                  'cuaca destinasi ikut menyesuaikan.',
            ),
            SizedBox(height: 12),
            _HelpItem(
              icon: Icons.confirmation_number_outlined,
              text:
                  'Tombol Booking ada di halaman detail destinasi. Diskon '
                  'rombongan aktif otomatis mulai 3 orang.',
            ),
            SizedBox(height: 12),
            _HelpItem(
              icon: Icons.history_rounded,
              text:
                  'Booking dan riwayat kunjungan bisa dilihat lagi di tab '
                  'Riwayat.',
            ),
            SizedBox(height: 12),
            _HelpItem(
              icon: Icons.mail_outline_rounded,
              text: 'Butuh bantuan lain? Hubungi demo@lokatrip.id.',
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  void _showAbout() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Tentang LokaTrip'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'LokaTrip v1.0.0',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
            ),
            SizedBox(height: 8),
            Text(
              'Aplikasi panduan wisata lokal dengan jarak dinamis (Haversine), '
              'cuaca real-time, booking rombongan, dan riwayat kunjungan.',
              style: TextStyle(fontSize: 12, height: 1.5),
            ),
            SizedBox(height: 12),
            Text(
              'Dibuat untuk UAS Mobile Programming Practicum — '
              'Ghazy Praba Aryasatya (240605110099).',
              style: TextStyle(fontSize: 12, height: 1.5),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F9FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF9F9FF),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          tooltip: 'Kembali',
          icon: const Icon(Icons.arrow_back_rounded, color: Color(0xFF111C2D)),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: const Text(
          'Profil Saya',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: Color(0xFF111C2D),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          _buildHeader(),
          const SizedBox(height: 24),
          const Text(
            'Menu',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: Color(0xFF787587),
            ),
          ),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                _ProfileMenuItem(
                  icon: Icons.edit_outlined,
                  label: 'Edit Profil',
                  subtitle: 'Ubah nama dan email',
                  onTap: _editProfile,
                ),
                _ProfileMenuItem(
                  icon: Icons.receipt_long_outlined,
                  label: 'Booking Saya',
                  subtitle: 'Lihat booking dan riwayat kunjungan',
                  onTap: () => _openTab(3),
                ),
                _ProfileMenuItem(
                  icon: Icons.bookmark_outline_rounded,
                  label: 'Destinasi Tersimpan',
                  subtitle: 'Daftar destinasi favoritmu',
                  onTap: () => _openTab(4),
                ),
                _ProfileMenuItem(
                  icon: Icons.help_outline_rounded,
                  label: 'Bantuan',
                  subtitle: 'Panduan singkat pemakaian aplikasi',
                  onTap: _showHelp,
                ),
                _ProfileMenuItem(
                  icon: Icons.info_outline_rounded,
                  label: 'Tentang Aplikasi',
                  subtitle: 'Versi dan informasi pembuat',
                  onTap: _showAbout,
                ),
                _ProfileMenuItem(
                  icon: Icons.logout_rounded,
                  label: 'Keluar',
                  subtitle: 'Akhiri session di perangkat ini',
                  isDestructive: true,
                  showDivider: false,
                  onTap: _confirmLogout,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Akun ini tersimpan lokal di perangkat. Password disimpan sebagai '
            'hash SHA-256, bukan teks asli.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              height: 1.5,
              color: Color(0xFF787587),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF5B46E8), Color(0xFF8B7BFF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF5B46E8).withValues(alpha: 0.28),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 62,
            height: 62,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.22),
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.5),
                width: 2,
              ),
            ),
            child: Center(
              child: Text(
                _user.initial,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _user.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  _user.email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Bergabung ${formatTanggal(_user.createdAt)}',
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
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

class _ProfileMenuItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final VoidCallback onTap;
  final bool isDestructive;
  final bool showDivider;

  const _ProfileMenuItem({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.onTap,
    this.isDestructive = false,
    this.showDivider = true,
  });

  @override
  Widget build(BuildContext context) {
    final color = isDestructive
        ? const Color(0xFFBA1A1A)
        : const Color(0xFF111C2D);

    return Column(
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: isDestructive
                        ? const Color(0xFFFFDAD6)
                        : const Color(0xFFEEF2FF),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    icon,
                    size: 19,
                    color: isDestructive
                        ? const Color(0xFFBA1A1A)
                        : const Color(0xFF5B46E8),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: color,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xFF787587),
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 20,
                  color: const Color(0xFF787587).withValues(alpha: 0.7),
                ),
              ],
            ),
          ),
        ),
        if (showDivider) const Divider(height: 1, indent: 66, endIndent: 16),
      ],
    );
  }
}

class _HelpItem extends StatelessWidget {
  final IconData icon;
  final String text;

  const _HelpItem({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: const Color(0xFF5B46E8)),
        const SizedBox(width: 8),
        Expanded(
          child: Text(text, style: const TextStyle(fontSize: 12, height: 1.5)),
        ),
      ],
    );
  }
}

/// Form edit nama & email di dalam bottom sheet.
class _EditProfileSheet extends StatefulWidget {
  final AuthService authService;
  final User user;

  const _EditProfileSheet({required this.authService, required this.user});

  @override
  State<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<_EditProfileSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController = TextEditingController(
    text: widget.user.name,
  );
  late final TextEditingController _emailController = TextEditingController(
    text: widget.user.email,
  );

  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final updated = await widget.authService.updateProfile(
        name: _nameController.text,
        email: _emailController.text,
      );
      if (!mounted) return;
      Navigator.of(context).pop(updated);
    } on AuthException catch (error) {
      if (!mounted) return;
      setState(() => _error = error.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = 'Gagal menyimpan perubahan. Coba lagi.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Container(
        decoration: const BoxDecoration(
          color: Color(0xFFF9F9FF),
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFD5D3E0),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                const Text(
                  'Edit Profil',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF111C2D),
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Perubahan hanya tersimpan di perangkat ini.',
                  style: TextStyle(fontSize: 12, color: Color(0xFF474555)),
                ),
                const SizedBox(height: 18),
                AuthTextField(
                  controller: _nameController,
                  label: 'Nama lengkap',
                  hint: 'Nama kamu',
                  icon: Icons.person_outline_rounded,
                  textInputAction: TextInputAction.next,
                  validator: AuthService.validateName,
                  enabled: !_loading,
                ),
                const SizedBox(height: 14),
                AuthTextField(
                  controller: _emailController,
                  label: 'Email',
                  hint: 'nama@email.com',
                  icon: Icons.mail_outline_rounded,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.done,
                  validator: AuthService.validateEmail,
                  enabled: !_loading,
                  onFieldSubmitted: (_) => _save(),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 14),
                  AuthErrorBanner(message: _error!),
                ],
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: _loading ? null : _save,
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF5B46E8),
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: _loading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          'Simpan Perubahan',
                          style: TextStyle(fontWeight: FontWeight.w700),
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
