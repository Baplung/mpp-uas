import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/destination.dart';
import '../models/weather.dart';

/// Klien cuaca real-time menggunakan Open-Meteo (gratis, tanpa API key).
class WeatherService {
  http.Client? _client;
  final Duration timeout;
  final Map<String, WeatherData> _cache = {};

  WeatherService({
    http.Client? client,
    this.timeout = const Duration(seconds: 8),
  }) {
    _client = client;
  }

  http.Client get _http => _client ??= http.Client();

  Map<String, WeatherData> get cache => Map.unmodifiable(_cache);

  Future<WeatherData> fetchFor(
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
      final data = WeatherData.fromOpenMeteo(decoded);
      _cache[destination.id] = data;
      return data;
    } catch (_) {
      final fallback = WeatherData.fromDestination(destination);
      _cache[destination.id] = fallback;
      return fallback;
    }
  }

  Future<Map<String, WeatherData>> fetchAll(
    List<Destination> destinations, {
    bool force = false,
  }) async {
    final results = await Future.wait(
      destinations.map((dest) => fetchFor(dest, force: force)),
    );
    return {
      for (var i = 0; i < destinations.length; i++)
        destinations[i].id: results[i],
    };
  }

  /// Dokumentasi Open-Meteo (bisa di-Ctrl+Click di VS Code):
  /// https://open-meteo.com/en/docs
  ///
  /// Contoh URL lengkap yang dibentuk method ini untuk Bromo:
  /// https://api.open-meteo.com/v1/forecast?latitude=-7.9425&longitude=112.953&current=temperature_2m,weather_code&timezone=auto
  static Uri _buildUri(Destination destination) {
    return Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': destination.latitude.toString(),
      'longitude': destination.longitude.toString(),
      'current': 'temperature_2m,weather_code',
      'timezone': 'auto',
    });
  }

  void dispose() => _client?.close();
}
