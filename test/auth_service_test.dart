import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uas/services/auth_service.dart';

void main() {
  setUp(() {
    // Penyimpanan palsu di memori supaya test tidak menyentuh perangkat.
    SharedPreferences.setMockInitialValues({});
  });

  test('akun demo dibuat otomatis dan bisa login', () async {
    final auth = AuthService();
    await auth.ensureSeedUser();

    final user = await auth.login(
      email: AuthService.demoEmail,
      password: AuthService.demoPassword,
    );

    expect(user.email, AuthService.demoEmail);
    expect(user.name, AuthService.demoName);
    expect(auth.currentUser?.id, user.id);
  });

  test('register menyimpan akun, langsung login, dan tidak menyimpan '
      'password asli', () async {
    final auth = AuthService();

    final user = await auth.register(
      name: 'Siti Aminah',
      email: 'Siti@Mail.com',
      password: 'rahasia123',
    );

    expect(user.email, 'siti@mail.com');
    expect(auth.currentUser?.id, user.id);

    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(AuthService.keyUsers) ?? '';
    expect(raw, isNot(contains('rahasia123')));
    expect(raw, contains('passwordHash'));
  });

  test('email duplikat ditolak', () async {
    final auth = AuthService();
    await auth.register(
      name: 'Siti Aminah',
      email: 'siti@mail.com',
      password: 'rahasia123',
    );

    expect(
      () => auth.register(
        name: 'Siti Lain',
        email: 'siti@mail.com',
        password: 'rahasia456',
      ),
      throwsA(isA<AuthException>()),
    );
  });

  test('password salah ditolak dengan pesan umum', () async {
    final auth = AuthService();
    await auth.register(
      name: 'Siti Aminah',
      email: 'siti@mail.com',
      password: 'rahasia123',
    );

    await expectLater(
      auth.login(email: 'siti@mail.com', password: 'salah'),
      throwsA(
        isA<AuthException>().having(
          (error) => error.message,
          'message',
          'Email atau password salah.',
        ),
      ),
    );
  });

  test(
    'session tersimpan dan bisa dipulihkan setelah app dibuka ulang',
    () async {
      final first = AuthService();
      final registered = await first.register(
        name: 'Siti Aminah',
        email: 'siti@mail.com',
        password: 'rahasia123',
      );

      // Instance baru = simulasi aplikasi ditutup lalu dibuka lagi.
      final second = AuthService();
      final restored = await second.restoreSession();

      expect(restored?.id, registered.id);
      expect(second.currentUser?.email, 'siti@mail.com');
    },
  );

  test('logout menghapus session', () async {
    final auth = AuthService();
    await auth.register(
      name: 'Siti Aminah',
      email: 'siti@mail.com',
      password: 'rahasia123',
    );

    await auth.logout();
    expect(auth.currentUser, isNull);

    final reopened = AuthService();
    expect(await reopened.restoreSession(), isNull);
  });

  test('updateProfile mengubah nama dan email', () async {
    final auth = AuthService();
    await auth.register(
      name: 'Siti Aminah',
      email: 'siti@mail.com',
      password: 'rahasia123',
    );

    final updated = await auth.updateProfile(
      name: 'Siti A. Rahma',
      email: 'siti.baru@mail.com',
    );

    expect(updated.name, 'Siti A. Rahma');
    expect(updated.email, 'siti.baru@mail.com');
    expect(updated.initial, 'S');

    final prefs = await SharedPreferences.getInstance();
    expect(
      prefs.getString(AuthService.keyUsers),
      contains('siti.baru@mail.com'),
    );
  });

  test('updateProfile menolak email milik akun lain', () async {
    final auth = AuthService();
    await auth.register(
      name: 'Siti Aminah',
      email: 'siti@mail.com',
      password: 'rahasia123',
    );
    await auth.logout();
    await auth.register(
      name: 'Budi Santoso',
      email: 'budi@mail.com',
      password: 'rahasia123',
    );

    expect(
      () => auth.updateProfile(name: 'Budi S.', email: 'siti@mail.com'),
      throwsA(isA<AuthException>()),
    );
  });

  test('validasi form mengembalikan pesan yang sesuai', () {
    expect(AuthService.validateName(''), isNotNull);
    expect(AuthService.validateName('Ab'), isNotNull);
    expect(AuthService.validateName('Budi'), isNull);

    expect(AuthService.validateEmail('bukan-email'), isNotNull);
    expect(AuthService.validateEmail('budi@mail.com'), isNull);

    expect(AuthService.validatePassword('123'), isNotNull);
    expect(AuthService.validatePassword('123456'), isNull);

    expect(
      AuthService.validatePasswordConfirmation('123457', '123456'),
      isNotNull,
    );
    expect(
      AuthService.validatePasswordConfirmation('123456', '123456'),
      isNull,
    );
  });
}
