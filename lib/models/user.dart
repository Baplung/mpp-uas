/// Akun pengguna LokaTrip yang disimpan secara lokal.
///
/// Password **tidak** disimpan dalam bentuk asli. Yang disimpan hanya
/// `passwordHash` (hasil SHA-256 dari salt + password) dan `salt` acak.
class User {
  final String id;
  final String name;
  final String email;
  final String passwordHash;
  final String salt;
  final DateTime createdAt;

  const User({
    required this.id,
    required this.name,
    required this.email,
    required this.passwordHash,
    required this.salt,
    required this.createdAt,
  });

  /// Huruf pertama nama untuk ditampilkan di avatar, mis. "Ghazy" -> "G".
  String get initial {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return '?';
    return trimmed[0].toUpperCase();
  }

  /// Nama depan saja, dipakai untuk sapaan "Selamat datang, Ghazy".
  String get firstName {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return name;
    return trimmed.split(RegExp(r'\s+')).first;
  }

  User copyWith({String? name, String? email}) {
    return User(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      passwordHash: passwordHash,
      salt: salt,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'passwordHash': passwordHash,
      'salt': salt,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      passwordHash: json['passwordHash'] as String? ?? '',
      salt: json['salt'] as String? ?? '',
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}
