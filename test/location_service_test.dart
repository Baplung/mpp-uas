import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uas/models/user_location.dart';
import 'package:uas/services/location_service.dart';
import 'package:uas/widgets/location_picker_dialog.dart';

class _FakeLocationService extends LocationService {
  @override
  Future<UserLocation> getCurrentLocation() async {
    return const UserLocation(
      id: 'gps_current',
      name: 'Malang, Indonesia',
      label: 'Malang',
      latitude: -7.9525,
      longitude: 112.6145,
    );
  }
}

class _FailingLocationService extends LocationService {
  @override
  Future<UserLocation> getCurrentLocation() async {
    throw const LocationException('Izin lokasi ditolak. Pilih manual.');
  }
}

Future<void> _openPicker(
  WidgetTester tester, {
  required LocationService locationService,
  required ValueChanged<UserLocation> onSelect,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => Center(
            child: ElevatedButton(
              onPressed: () => LocationPickerSheet.show(
                context,
                currentLocation: availableLocations.first,
                onSelectLocation: onSelect,
                locationService: locationService,
              ),
              child: const Text('Buka'),
            ),
          ),
        ),
      ),
    ),
  );

  await tester.tap(find.text('Buka'));
  await tester.pumpAndSettle();
}

void main() {
  group('LocationService.buildLocation', () {
    test('memakai city dan negara dari API', () {
      final location = LocationService.buildLocation(
        latitude: -7.9525,
        longitude: 112.6145,
        place: {
          'city': 'Malang',
          'principalSubdivision': 'Jawa',
          'countryName': 'Indonesia',
        },
      );

      expect(location.id, 'gps_current');
      expect(location.label, 'Malang');
      expect(location.name, 'Malang, Indonesia');
      expect(location.latitude, -7.9525);
      expect(location.longitude, 112.6145);
    });

    test('fallback ke locality bila city kosong', () {
      final location = LocationService.buildLocation(
        latitude: -7.95,
        longitude: 112.61,
        place: {'city': '', 'locality': 'Sumbersari'},
      );

      expect(location.label, 'Sumbersari');
      expect(location.name, 'Sumbersari');
    });

    test('tetap mengembalikan koordinat saat API gagal', () {
      final location = LocationService.buildLocation(
        latitude: -7.95,
        longitude: 112.61,
      );

      expect(location.id, 'gps_current');
      expect(location.label, 'Lokasi Saya');
      expect(location.name, contains('-7.9500'));
      expect(location.name, contains('112.6100'));
    });
  });

  testWidgets('tombol GPS memakai hasil deteksi dan menutup sheet', (
    tester,
  ) async {
    UserLocation? selected;

    await _openPicker(
      tester,
      locationService: _FakeLocationService(),
      onSelect: (location) => selected = location,
    );

    expect(find.text('Gunakan Lokasi Saat Ini'), findsOneWidget);
    expect(find.text('atau pilih manual'), findsOneWidget);

    await tester.tap(find.text('Gunakan Lokasi Saat Ini'));
    await tester.pumpAndSettle();

    expect(selected?.id, 'gps_current');
    expect(selected?.name, 'Malang, Indonesia');
    expect(find.text('Gunakan Lokasi Saat Ini'), findsNothing);
  });

  testWidgets('pesan error tampil saat izin lokasi ditolak', (tester) async {
    UserLocation? selected;

    await _openPicker(
      tester,
      locationService: _FailingLocationService(),
      onSelect: (location) => selected = location,
    );

    await tester.tap(find.text('Gunakan Lokasi Saat Ini'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Izin lokasi ditolak'), findsOneWidget);
    expect(selected, isNull);
    // Sheet tetap terbuka agar pengguna bisa memilih manual.
    expect(find.text('atau pilih manual'), findsOneWidget);
  });
}
