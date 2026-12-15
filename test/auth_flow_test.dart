import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uas/app/lokatrip_app.dart';
import 'package:uas/models/destination.dart';
import 'package:uas/models/review.dart';
import 'package:uas/models/weather.dart';
import 'package:uas/services/review_service.dart';
import 'package:uas/services/weather_service.dart';

/// Service palsu agar widget test tidak memanggil jaringan.
class _FakeWeatherService extends WeatherService {
  @override
  Future<WeatherData> fetchFor(
    Destination destination, {
    bool force = false,
  }) async {
    return WeatherData.fromDestination(destination);
  }

  @override
  Future<Map<String, WeatherData>> fetchAll(
    List<Destination> destinations, {
    bool force = false,
  }) async {
    return {
      for (final destination in destinations)
        destination.id: WeatherData.fromDestination(destination),
    };
  }

  @override
  void dispose() {}
}

class _FakeReviewService extends ReviewService {
  @override
  Future<List<Review>> fetchFor(
    Destination destination, {
    bool force = false,
  }) async {
    return ReviewService.seedFor(destination.id);
  }

  @override
  void dispose() {}
}

Future<void> _pumpApp(WidgetTester tester) async {
  // Viewport lebih tinggi supaya seluruh form login terlihat tanpa scroll.
  tester.view.physicalSize = const Size(420, 900);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    LokaTripApp(
      weatherService: _FakeWeatherService(),
      reviewService: _FakeReviewService(),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _loginDemo(WidgetTester tester) async {
  await tester.tap(find.text('Masuk dengan Akun Demo'));
  await tester.pumpAndSettle();
}

Future<void> _openProfile(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('profile-avatar')));
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('halaman login tampil saat belum ada session', (tester) async {
    await _pumpApp(tester);

    expect(find.text('Masuk ke LokaTrip'), findsOneWidget);
    expect(find.textContaining('Akun demo:'), findsOneWidget);
    expect(find.textContaining('Selamat datang,'), findsNothing);
  });

  testWidgets('login dengan akun demo masuk ke Beranda', (tester) async {
    await _pumpApp(tester);
    await _loginDemo(tester);

    expect(find.text('Selamat datang, Demo'), findsOneWidget);
    expect(find.byKey(const Key('profile-avatar')), findsOneWidget);
    expect(find.text('Beranda'), findsOneWidget);
  });

  testWidgets('register akun baru langsung masuk ke Beranda', (tester) async {
    await _pumpApp(tester);

    await tester.tap(find.text('Daftar'));
    await tester.pumpAndSettle();
    expect(find.text('Buat Akun'), findsOneWidget);

    final fields = find.byType(TextFormField);
    expect(fields, findsNWidgets(4));
    await tester.enterText(fields.at(0), 'Rina Wulandari');
    await tester.enterText(fields.at(1), 'rina@mail.com');
    await tester.enterText(fields.at(2), 'rahasia123');
    await tester.enterText(fields.at(3), 'rahasia123');

    await tester.tap(find.widgetWithText(FilledButton, 'Daftar'));
    await tester.pumpAndSettle();

    expect(find.text('Selamat datang, Rina'), findsOneWidget);
  });

  testWidgets('register dengan email demo menampilkan pesan error', (
    tester,
  ) async {
    await _pumpApp(tester);

    await tester.tap(find.text('Daftar'));
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Rina Wulandari');
    await tester.enterText(fields.at(1), 'demo@lokatrip.id');
    await tester.enterText(fields.at(2), 'rahasia123');
    await tester.enterText(fields.at(3), 'rahasia123');

    await tester.tap(find.widgetWithText(FilledButton, 'Daftar'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Email sudah terdaftar'), findsOneWidget);
    expect(find.text('Buat Akun'), findsOneWidget);
  });

  testWidgets('avatar membuka profil, menu lengkap, dan bisa logout', (
    tester,
  ) async {
    await _pumpApp(tester);
    await _loginDemo(tester);
    await _openProfile(tester);

    expect(find.text('Profil Saya'), findsOneWidget);
    expect(find.text('Edit Profil'), findsOneWidget);
    expect(find.text('Booking Saya'), findsOneWidget);
    expect(find.text('Destinasi Tersimpan'), findsOneWidget);
    expect(find.text('Bantuan'), findsOneWidget);
    expect(find.text('Tentang Aplikasi'), findsOneWidget);
    expect(find.text('Keluar'), findsOneWidget);

    await tester.tap(find.text('Keluar'));
    await tester.pumpAndSettle();
    expect(find.text('Keluar dari akun?'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Keluar'));
    await tester.pumpAndSettle();

    expect(find.text('Masuk ke LokaTrip'), findsOneWidget);
    expect(find.textContaining('Selamat datang,'), findsNothing);
  });

  testWidgets('edit profil memperbarui nama di header dan sapaan', (
    tester,
  ) async {
    await _pumpApp(tester);
    await _loginDemo(tester);
    await _openProfile(tester);

    await tester.tap(find.text('Edit Profil'));
    await tester.pumpAndSettle();
    expect(find.text('Simpan Perubahan'), findsOneWidget);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Demo Baru');
    await tester.tap(find.widgetWithText(FilledButton, 'Simpan Perubahan'));
    await tester.pumpAndSettle();

    expect(find.text('Demo Baru'), findsOneWidget);

    await tester.tap(find.byTooltip('Kembali'));
    await tester.pumpAndSettle();
    expect(find.text('Selamat datang, Demo'), findsOneWidget);
  });

  testWidgets('menu Booking Saya membuka tab Riwayat', (tester) async {
    await _pumpApp(tester);
    await _loginDemo(tester);
    await _openProfile(tester);

    await tester.tap(find.text('Booking Saya'));
    await tester.pumpAndSettle();

    expect(find.text('Riwayat & Booking'), findsOneWidget);
  });
}
