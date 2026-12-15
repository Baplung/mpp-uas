import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/booking.dart';
import '../models/itinerary.dart';
import '../models/review.dart';
import '../models/visit_record.dart';

/// Penyimpanan lokal sederhana (shared_preferences) untuk booking, riwayat
/// kunjungan, agenda (itinerary), dan ulasan yang ditulis pengguna.
class StorageService {
  static const _keyBookings = 'lokatrip_bookings';
  static const _keyVisits = 'lokatrip_visits';
  static const _keyReviews = 'lokatrip_local_reviews';
  static const _keyItineraries = 'lokatrip_itineraries';

  Future<List<Booking>> loadBookings() async {
    final raw = await _readList(_keyBookings);
    return raw.map(Booking.fromJson).toList();
  }

  Future<void> saveBookings(List<Booking> bookings) async {
    await _writeList(_keyBookings, bookings.map((b) => b.toJson()).toList());
  }

  Future<List<VisitRecord>> loadVisits() async {
    final raw = await _readList(_keyVisits);
    return raw.map(VisitRecord.fromJson).toList();
  }

  Future<void> saveVisits(List<VisitRecord> visits) async {
    await _writeList(_keyVisits, visits.map((v) => v.toJson()).toList());
  }

  Future<List<Itinerary>> loadItineraries() async {
    final raw = await _readList(_keyItineraries);
    return raw.map(Itinerary.fromJson).toList();
  }

  Future<void> saveItineraries(List<Itinerary> itineraries) async {
    await _writeList(
      _keyItineraries,
      itineraries.map((i) => i.toJson()).toList(),
    );
  }

  Future<List<Review>> loadLocalReviews() async {
    final raw = await _readList(_keyReviews);
    return raw.map(Review.fromJson).toList();
  }

  Future<void> saveLocalReviews(List<Review> reviews) async {
    await _writeList(_keyReviews, reviews.map((r) => r.toJson()).toList());
  }

  Future<List<Map<String, dynamic>>> _readList(String key) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(key);
      if (raw == null || raw.isEmpty) return [];
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      return decoded.whereType<Map>().map((e) {
        return e.map((key, value) => MapEntry(key.toString(), value));
      }).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> _writeList(String key, List<Map<String, dynamic>> items) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(key, jsonEncode(items));
    } catch (_) {
      // Penyimpanan lokal tidak tersedia (misal pada beberapa environment uji).
    }
  }

  /// Contoh riwayat kunjungan awal supaya fitur perbandingan harga langsung
  /// bisa didemonstrasikan saat aplikasi pertama kali dibuka.
  static List<VisitRecord> seededVisits() {
    return [
      VisitRecord(
        id: 'visit_seed_bromo',
        destinationId: 'bromo',
        destinationName: 'Taman Nasional Bromo Tengger Semeru',
        destinationImage: 'assets/images/bromo_choice.jpg',
        visitedAt: DateTime(2024, 7, 14),
        pricePaid: 230000,
        pax: 2,
      ),
      VisitRecord(
        id: 'visit_seed_penglipuran',
        destinationId: 'penglipuran',
        destinationName: 'Desa Wisata Penglipuran',
        destinationImage: 'assets/images/kota_lama.jpg',
        visitedAt: DateTime(2025, 2, 2),
        pricePaid: 40000,
        pax: 3,
      ),
      VisitRecord(
        id: 'visit_seed_gudeg',
        destinationId: 'gudeg',
        destinationName: 'Gudeg Yu Djum Wijilan',
        destinationImage: 'assets/images/kuliner.jpg',
        visitedAt: DateTime(2025, 8, 17),
        pricePaid: 30000,
        pax: 2,
      ),
      VisitRecord(
        id: 'visit_seed_raja_ampat',
        destinationId: 'raja_ampat',
        destinationName: 'Kepulauan Raja Ampat',
        destinationImage: 'assets/images/pantai3warna.jpg',
        visitedAt: DateTime(2023, 12, 20),
        pricePaid: 3400000,
        pax: 2,
      ),
    ];
  }
}
