import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uas/models/destination.dart';
import 'package:uas/models/review.dart';
import 'package:uas/models/weather.dart';
import 'package:uas/screens/main_shell.dart';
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

Future<void> _pumpApp(WidgetTester tester, {int initialIndex = 0}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: MainShell(
        initialIndex: initialIndex,
        weatherService: _FakeWeatherService(),
        reviewService: _FakeReviewService(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Beranda menampilkan status GPS dan rekomendasi', (tester) async {
    await _pumpApp(tester);

    expect(find.textContaining('Selamat datang,'), findsOneWidget);
    expect(find.textContaining('Lokasi GPS Aktif'), findsOneWidget);
  });

  testWidgets('Navigasi ke tab Jadwal (Rencana Wisata)', (tester) async {
    await _pumpApp(tester);

    await tester.tap(find.text('Jadwal'));
    await tester.pumpAndSettle();

    expect(find.text('Rencana Wisata'), findsOneWidget);
    expect(find.text('Total Jadwal'), findsOneWidget);
  });

  testWidgets('Navigasi ke tab Eksplorasi dan Tersimpan', (tester) async {
    await _pumpApp(tester);

    await tester.tap(find.text('Eksplorasi'));
    await tester.pumpAndSettle();
    expect(find.text('Cari destinasi atau kota...'), findsOneWidget);

    await tester.tap(find.text('Tersimpan'));
    await tester.pumpAndSettle();
    expect(find.textContaining('destinasi disimpan'), findsOneWidget);
  });

  testWidgets('Tab Riwayat menampilkan statistik dan riwayat kunjungan', (
    tester,
  ) async {
    await _pumpApp(tester);

    await tester.tap(find.text('Riwayat'));
    await tester.pumpAndSettle();

    expect(find.text('Riwayat & Booking'), findsOneWidget);
    expect(find.text('Riwayat Kunjungan'), findsOneWidget);
    expect(find.text('Kunjungan'), findsOneWidget);
    expect(find.text('Booking Lagi'), findsWidgets);
  });

  testWidgets('Booking dari detail menambah booking mendatang', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await _pumpApp(tester);
    final bromoCard = find.text('Taman Nasional Bromo Tengger Semeru');
    await tester.scrollUntilVisible(
      bromoCard,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(bromoCard);
    await tester.pumpAndSettle();
    await tester.tap(bromoCard);
    await tester.pumpAndSettle();

    expect(find.text('Ulasan Wisatawan'), findsOneWidget);

    await tester.tap(find.text('Booking'));
    await tester.pumpAndSettle();
    expect(find.text('Booking Destinasi'), findsOneWidget);

    // Tambah personil menjadi 3 agar diskon rombongan aktif.
    await tester.tap(find.byIcon(Icons.add_rounded));
    await tester.pumpAndSettle();
    expect(find.textContaining('Diskon rombongan 5% aktif'), findsOneWidget);

    final bookingButton = find.textContaining('Booking Sekarang');
    await tester.ensureVisible(bookingButton);
    await tester.pumpAndSettle();
    await tester.tap(bookingButton);
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Riwayat'));
    await tester.pumpAndSettle();

    expect(find.text('Booking Mendatang'), findsOneWidget);
    expect(find.text('Akan datang'), findsOneWidget);
  });
}
