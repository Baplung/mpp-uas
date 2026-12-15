import 'dart:async';
import 'dart:convert';

import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

import '../models/user_location.dart';

/// Kesalahan pengambilan lokasi dengan pesan yang aman ditampilkan ke UI.
class LocationException implements Exception {
  final String message;
  const LocationException(this.message);

  @override
  String toString() => message;
}

/// Mengambil lokasi pengguna secara real-time dari GPS perangkat, lalu
/// mengubah koordinat menjadi nama kota lewat API reverse geocoding.
///
/// API yang dipakai: BigDataCloud (gratis, tanpa API key, mendukung CORS
/// sehingga tetap jalan di Flutter Web). Bila API gagal, lokasi tetap
/// dikembalikan memakai koordinat saja.
class LocationService {
  static const String _reverseGeocodeUrl =
      'https://api.bigdatacloud.net/data/reverse-geocode-client';
  static const Duration _httpTimeout = Duration(seconds: 8);
  static const Duration _gpsTimeout = Duration(seconds: 15);

  /// Cek izin tanpa memunculkan dialog (dipakai untuk auto-sync saat app dibuka).
  Future<bool> hasPermission() async {
    try {
      final permission = await Geolocator.checkPermission();
      return permission == LocationPermission.always ||
          permission == LocationPermission.whileInUse;
    } catch (_) {
      // Plugin tidak tersedia (mis. di unit test) -> anggap belum diizinkan.
      return false;
    }
  }

  /// Ambil posisi sekarang. Melempar [LocationException] bila GPS mati atau
  /// izin ditolak, supaya UI bisa menampilkan pesan yang jelas.
  Future<UserLocation> getCurrentLocation() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw const LocationException(
          'GPS belum aktif. Nyalakan lokasi di pengaturan perangkat.',
        );
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied) {
        throw const LocationException(
          'Izin lokasi ditolak. Kamu masih bisa memilih lokasi manual.',
        );
      }
      if (permission == LocationPermission.deniedForever) {
        throw const LocationException(
          'Izin lokasi diblokir permanen. Aktifkan lewat pengaturan aplikasi.',
        );
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: _gpsTimeout,
        ),
      );

      final place = await _reverseGeocode(
        position.latitude,
        position.longitude,
      );

      return buildLocation(
        latitude: position.latitude,
        longitude: position.longitude,
        place: place,
      );
    } on LocationException {
      rethrow;
    } on TimeoutException {
      throw const LocationException(
        'GPS terlalu lama merespons. Coba lagi di area terbuka.',
      );
    } catch (_) {
      throw const LocationException(
        'Gagal mengambil lokasi perangkat. Silakan coba lagi.',
      );
    }
  }

  /// Memanggil API reverse geocoding. Null bila offline / API error.
  Future<Map<String, dynamic>?> _reverseGeocode(
    double latitude,
    double longitude,
  ) async {
    try {
      final uri = Uri.parse(_reverseGeocodeUrl).replace(
        queryParameters: {
          'latitude': latitude.toString(),
          'longitude': longitude.toString(),
          'localityLanguage': 'id',
        },
      );

      final response = await http.get(uri).timeout(_httpTimeout);
      if (response.statusCode != 200) return null;

      final decoded = jsonDecode(response.body);
      return decoded is Map<String, dynamic> ? decoded : null;
    } catch (_) {
      return null;
    }
  }

  /// Susun [UserLocation] dari koordinat GPS + respons API.
  ///
  /// Dibuat static agar bisa diuji tanpa memanggil GPS/API sungguhan.
  static UserLocation buildLocation({
    required double latitude,
    required double longitude,
    Map<String, dynamic>? place,
  }) {
    String? pick(String key) {
      final value = place?[key];
      if (value is String && value.trim().isNotEmpty) return value.trim();
      return null;
    }

    final city = pick('city') ?? pick('locality');
    final region = pick('countryName') ?? pick('principalSubdivision');

    final label = city ?? 'Lokasi Saya';
    final name = city == null
        ? 'Lokasi Saya (${latitude.toStringAsFixed(4)}, '
              '${longitude.toStringAsFixed(4)})'
        : (region != null && region != city ? '$city, $region' : city);

    return UserLocation(
      id: 'gps_current',
      name: name,
      label: label,
      latitude: latitude,
      longitude: longitude,
    );
  }
}
