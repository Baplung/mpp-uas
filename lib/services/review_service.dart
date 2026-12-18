import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/destination.dart';
import '../models/review.dart';

/// Klien ulasan destinasi.
///
/// Sumber remote: DummyJSON (mock REST API publik, tanpa API key). Teks ulasan
/// dipetakan ke kalimat kontekstual wisata agar relevan, sedangkan nama
/// pengulas diambil dari respons API. Jika jaringan gagal, dipakai ulasan
/// cadangan lokal supaya aplikasi tetap bisa didemokan.
class ReviewService {
  http.Client? _client;
  final Duration timeout;
  final Map<String, List<Review>> _cache = {};

  ReviewService({
    http.Client? client,
    this.timeout = const Duration(seconds: 8),
  }) {
    _client = client;
  }

  http.Client get _http => _client ??= http.Client();

  static const _templates = [
    'Pemandangan di sini benar-benar luar biasa, sangat worth it untuk dikunjungi bersama keluarga.',
    'Tempatnya bersih dan terawat. Pemandu wisatanya ramah serta informatif.',
    'Saya datang pagi dan suasananya masih sepi, cocok untuk berfoto tanpa keramaian.',
    'Fasilitasnya lengkap, tetapi tetap disarankan membawa perlengkapan pribadi.',
    'Pengalaman yang menyenangkan, saya ingin kembali lagi pada liburan berikutnya.',
  ];

  Future<List<Review>> fetchFor(
    Destination destination, {
    bool force = false,
  }) async {
    if (!force && _cache.containsKey(destination.id)) {
      return _cache[destination.id]!;
    }

    try {
      final response = await _http.get(_buildUri(destination)).timeout(timeout);
      if (response.statusCode != 200) {
        throw http.ClientException('HTTP ${response.statusCode}');
      }
      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      final comments = (decoded['comments'] as List?) ?? const [];
      final reviews = <Review>[];

      for (final item in comments) {
        if (reviews.length >= 3) break;
        final map = item as Map<String, dynamic>;
        final user = map['user'] as Map<String, dynamic>?;
        final commentId = (map['id'] as num?)?.toInt() ?? reviews.length;
        reviews.add(
          Review(
            id: 'remote_${destination.id}_${map['id']}',
            destinationId: destination.id,
            author: user?['fullName']?.toString() ?? 'Wisatawan',
            rating: 4 + (commentId % 2),
            comment: _templates[commentId % _templates.length],
            createdAt: DateTime.now().subtract(Duration(days: 2 + commentId)),
          ),
        );
      }

      if (reviews.isEmpty) {
        throw const FormatException('Ulasan kosong');
      }

      _cache[destination.id] = reviews;
      return reviews;
    } catch (_) {
      final seeded = seedFor(destination.id);
      _cache[destination.id] = seeded;
      return seeded;
    }
  }

  /// Dokumentasi DummyJSON (bisa di-Ctrl+Click di VS Code):
  /// https://dummyjson.com/docs/comments
  ///
  /// Contoh URL lengkap yang dibentuk method ini (destinasi pertama):
  /// https://dummyjson.com/comments?limit=5&skip=0
  static Uri _buildUri(Destination destination) {
    final postId = _postIdFor(destination.id);
    final skip = (postId - 1) * 5;
    return Uri.https('dummyjson.com', '/comments', {
      'limit': '5',
      'skip': '$skip',
    });
  }

  static int _postIdFor(String destinationId) {
    switch (destinationId) {
      case 'raja_ampat':
        return 2;
      case 'penglipuran':
        return 3;
      case 'gudeg':
        return 4;
      default:
        return 1;
    }
  }

  static List<Review> seedFor(String destinationId) {
    return [
      Review(
        id: 'seed_${destinationId}_1',
        destinationId: destinationId,
        author: 'Ayu Lestari',
        rating: 5,
        comment: _templates[0],
        createdAt: DateTime(2026, 8, 12),
      ),
      Review(
        id: 'seed_${destinationId}_2',
        destinationId: destinationId,
        author: 'Bima Pratama',
        rating: 4,
        comment: _templates[1],
        createdAt: DateTime(2026, 7, 28),
      ),
      Review(
        id: 'seed_${destinationId}_3',
        destinationId: destinationId,
        author: 'Citra Maharani',
        rating: 5,
        comment: _templates[2],
        createdAt: DateTime(2026, 6, 9),
      ),
    ];
  }

  void dispose() => _client?.close();
}
