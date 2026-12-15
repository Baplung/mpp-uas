import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user.dart';

/// Kesalahan autentikasi dengan pesan yang aman ditampilkan ke pengguna.
///
/// `Exception` adalah kelas dasar untuk error di Dart; kita bikin versi
/// sendiri supaya pesannya bisa langsung dipakai di form.
class AuthException implements Exception {
  final String message;
  const AuthException(this.message);

  @override
  String toString() => message;
}

/// Autentikasi lokal tanpa backend.
///
/// Akun disimpan sebagai JSON di `shared_preferences`, dan session (id user
/// yang sedang login) disimpan di key terpisah agar aplikasi bisa auto-login.
class AuthService {
  static const String keyUsers = 'lokatrip_users';
  static const String keySession = 'lokatrip_session';

  /// Akun demo supaya penguji bisa langsung masuk tanpa mendaftar.
  static const String demoEmail = 'demo@lokatrip.id';
  static const String demoPassword = '123456';
  static const String demoName = 'Demo LokaTrip';

  static final RegExp _emailPattern = RegExp(r'^[\w.+-]+@[\w-]+\.[\w.-]+$');

  User? _currentUser;
  User? get currentUser => _currentUser;

  // ---------------------------------------------------------------------------
  // Validasi (static agar bisa dipakai form dan unit test sekaligus)
  // ---------------------------------------------------------------------------

  static String? validateName(String? value) {
    final name = (value ?? '').trim();
    if (name.isEmpty) return 'Nama lengkap wajib diisi.';
    if (name.length < 3) return 'Nama minimal 3 karakter.';
    return null;
  }

  static String? validateEmail(String? value) {
    final email = (value ?? '').trim();
    if (email.isEmpty) return 'Email wajib diisi.';
    if (!_emailPattern.hasMatch(email)) return 'Format email belum benar.';
    return null;
  }

  static String? validatePassword(String? value) {
    final password = value ?? '';
    if (password.isEmpty) return 'Password wajib diisi.';
    if (password.length < 6) return 'Password minimal 6 karakter.';
    return null;
  }

  static String? validatePasswordConfirmation(String? value, String password) {
    if ((value ?? '').isEmpty) return 'Konfirmasi password wajib diisi.';
    if (value != password) return 'Konfirmasi password tidak sama.';
    return null;
  }

  // ---------------------------------------------------------------------------
  // Alur utama
  // ---------------------------------------------------------------------------

  /// Membuat akun demo bila belum ada, supaya demo UAS tidak perlu register.
  Future<void> ensureSeedUser() async {
    try {
      final users = await _loadUsers();
      if (users.any((user) => user.email == demoEmail)) return;

      final salt = _generateSalt();
      users.add(
        User(
          id: _generateId(),
          name: demoName,
          email: demoEmail,
          passwordHash: _hash(demoPassword, salt),
          salt: salt,
          createdAt: DateTime.now(),
        ),
      );
      await _saveUsers(users);
    } catch (_) {
      // Penyimpanan tidak tersedia (mis. environment uji tertentu).
    }
  }

  /// Membaca session tersimpan. Mengembalikan null bila belum pernah login.
  Future<User?> restoreSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final id = prefs.getString(keySession);
      if (id == null || id.isEmpty) return null;

      final users = await _loadUsers();
      for (final user in users) {
        if (user.id == id) {
          _currentUser = user;
          return user;
        }
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<User> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final nameError = validateName(name);
    if (nameError != null) throw AuthException(nameError);

    final emailError = validateEmail(email);
    if (emailError != null) throw AuthException(emailError);

    final passwordError = validatePassword(password);
    if (passwordError != null) throw AuthException(passwordError);

    final normalizedEmail = email.trim().toLowerCase();
    final users = await _loadUsers();

    if (users.any((user) => user.email == normalizedEmail)) {
      throw const AuthException(
        'Email sudah terdaftar. Silakan masuk dengan akun tersebut.',
      );
    }

    final salt = _generateSalt();
    final user = User(
      id: _generateId(),
      name: name.trim(),
      email: normalizedEmail,
      passwordHash: _hash(password, salt),
      salt: salt,
      createdAt: DateTime.now(),
    );

    users.add(user);
    await _saveUsers(users);

    // Register langsung membuat session supaya pengguna tidak login dua kali.
    _currentUser = user;
    await _saveSession(user.id);
    return user;
  }

  Future<User> login({required String email, required String password}) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (normalizedEmail.isEmpty || password.isEmpty) {
      throw const AuthException('Email dan password wajib diisi.');
    }

    final users = await _loadUsers();
    User? matched;
    for (final user in users) {
      if (user.email == normalizedEmail) {
        matched = user;
        break;
      }
    }

    // Pesan sengaja disamakan agar tidak membocorkan email mana yang terdaftar.
    if (matched == null ||
        _hash(password, matched.salt) != matched.passwordHash) {
      throw const AuthException('Email atau password salah.');
    }

    _currentUser = matched;
    await _saveSession(matched.id);
    return matched;
  }

  Future<User> updateProfile({
    required String name,
    required String email,
  }) async {
    final current = _currentUser;
    if (current == null) {
      throw const AuthException('Sesi berakhir. Silakan masuk kembali.');
    }

    final nameError = validateName(name);
    if (nameError != null) throw AuthException(nameError);

    final emailError = validateEmail(email);
    if (emailError != null) throw AuthException(emailError);

    final normalizedEmail = email.trim().toLowerCase();
    final users = await _loadUsers();
    final index = users.indexWhere((user) => user.id == current.id);
    if (index == -1) {
      throw const AuthException('Akun tidak ditemukan. Silakan masuk kembali.');
    }

    final emailTaken = users.any(
      (user) => user.id != current.id && user.email == normalizedEmail,
    );
    if (emailTaken) {
      throw const AuthException('Email sudah dipakai akun lain.');
    }

    final updated = users[index].copyWith(
      name: name.trim(),
      email: normalizedEmail,
    );
    users[index] = updated;
    await _saveUsers(users);

    _currentUser = updated;
    return updated;
  }

  Future<void> logout() async {
    _currentUser = null;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(keySession);
    } catch (_) {
      // Abaikan: yang penting state di memori sudah kosong.
    }
  }

  // ---------------------------------------------------------------------------
  // Helper penyimpanan & hash
  // ---------------------------------------------------------------------------

  Future<List<User>> _loadUsers() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(keyUsers);
      if (raw == null || raw.isEmpty) return [];

      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];

      return decoded.whereType<Map>().map((item) {
        return User.fromJson(
          item.map((key, value) => MapEntry(key.toString(), value)),
        );
      }).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> _saveUsers(List<User> users) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      keyUsers,
      jsonEncode(users.map((user) => user.toJson()).toList()),
    );
  }

  Future<void> _saveSession(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(keySession, userId);
  }

  /// SHA-256 dari "salt:password". Hash satu arah: tidak bisa dibalik jadi
  /// password asli, jadi lebih aman daripada menyimpan plain text.
  static String _hash(String password, String salt) {
    return sha256.convert(utf8.encode('$salt:$password')).toString();
  }

  /// Salt acak 16 byte (32 karakter hex) supaya dua password sama tetap
  /// menghasilkan hash berbeda.
  static String _generateSalt() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    return bytes.map((byte) => byte.toRadixString(16).padLeft(2, '0')).join();
  }

  static String _generateId() {
    final random = Random.secure();
    final suffix = random.nextInt(1 << 32).toRadixString(16);
    return 'user_${DateTime.now().millisecondsSinceEpoch}_$suffix';
  }
}
