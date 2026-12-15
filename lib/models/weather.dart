import 'package:flutter/material.dart';

import 'destination.dart';

/// Ringkasan kondisi cuaca yang siap ditampilkan di UI.
class WeatherData {
  final int code;
  final double temperatureC;
  final String condition;
  final String tips;
  final IconData icon;
  final bool isFallback;
  final DateTime fetchedAt;

  const WeatherData({
    required this.code,
    required this.temperatureC,
    required this.condition,
    required this.tips,
    required this.icon,
    required this.fetchedAt,
    this.isFallback = false,
  });

  String get temperatureLabel => '${temperatureC.round()}°C';

  String get summary => '$condition • $temperatureLabel';

  static WeatherData fromDestination(Destination destination) {
    final match = RegExp(r'-?\d+(?:[.,]\d+)?')
        .firstMatch(destination.weatherTemp);
    final parsed = match == null
        ? 28.0
        : double.tryParse(match.group(0)!.replaceAll(',', '.')) ?? 28.0;
    return WeatherData(
      code: -1,
      temperatureC: parsed,
      condition: destination.weatherCondition,
      tips: destination.weatherTips,
      icon: destination.weatherIcon,
      isFallback: true,
      fetchedAt: DateTime.now(),
    );
  }

  /// Parsing respons Open-Meteo (`current.temperature_2m` & `current.weather_code`).
  static WeatherData fromOpenMeteo(Map<String, dynamic> json) {
    final current = json['current'] as Map<String, dynamic>? ?? const {};
    final code = (current['weather_code'] as num?)?.toInt() ?? 0;
    final temperature = (current['temperature_2m'] as num?)?.toDouble() ?? 28;
    final info = describeWeatherCode(code);
    return WeatherData(
      code: code,
      temperatureC: temperature,
      condition: info.condition,
      tips: info.tips,
      icon: info.icon,
      fetchedAt: DateTime.now(),
    );
  }
}

/// Pemetaan kode cuaca WMO (dipakai Open-Meteo) ke teks & ikon Indonesia.
class WeatherCodeInfo {
  final String condition;
  final String tips;
  final IconData icon;

  const WeatherCodeInfo({
    required this.condition,
    required this.tips,
    required this.icon,
  });
}

WeatherCodeInfo describeWeatherCode(int code) {
  if (code == 0) {
    return const WeatherCodeInfo(
      condition: 'Cerah',
      tips: 'Cuaca cerah, waktu yang tepat untuk beraktivitas di luar ruangan.',
      icon: Icons.wb_sunny_rounded,
    );
  }
  if (code == 1) {
    return const WeatherCodeInfo(
      condition: 'Cerah Berawan',
      tips: 'Sesekali tertutup awan, tetap nyaman untuk berwisata.',
      icon: Icons.wb_sunny_outlined,
    );
  }
  if (code == 2) {
    return const WeatherCodeInfo(
      condition: 'Berawan',
      tips: 'Langit berawan, cocok untuk jalan santai tanpa terik berlebih.',
      icon: Icons.wb_cloudy_rounded,
    );
  }
  if (code == 3) {
    return const WeatherCodeInfo(
      condition: 'Mendung',
      tips: 'Siapkan jaket tipis, udara cenderung lebih sejuk.',
      icon: Icons.cloud_rounded,
    );
  }
  if (code == 45 || code == 48) {
    return const WeatherCodeInfo(
      condition: 'Kabut',
      tips: 'Jarak pandang terbatas, hati-hati jika berkendara.',
      icon: Icons.foggy,
    );
  }
  if (code >= 51 && code <= 57) {
    return const WeatherCodeInfo(
      condition: 'Gerimis',
      tips: 'Bawa jas hujan atau payung lipat untuk berjaga-jaga.',
      icon: Icons.grain_rounded,
    );
  }
  if (code >= 61 && code <= 67) {
    return const WeatherCodeInfo(
      condition: 'Hujan',
      tips: 'Sediakan payung dan alas kaki anti air saat beraktivitas.',
      icon: Icons.water_drop_rounded,
    );
  }
  if (code >= 71 && code <= 77) {
    return const WeatherCodeInfo(
      condition: 'Hujan Salju',
      tips:
          'Suhu sangat rendah, gunakan pakaian berlapis dan pelindung kepala.',
      icon: Icons.ac_unit_rounded,
    );
  }
  if (code >= 80 && code <= 82) {
    return const WeatherCodeInfo(
      condition: 'Hujan Lokal',
      tips: 'Hujan bisa datang tiba-tiba, siapkan perlindungan ekstra.',
      icon: Icons.umbrella_rounded,
    );
  }
  if (code == 85 || code == 86) {
    return const WeatherCodeInfo(
      condition: 'Hujan Salju Lokal',
      tips: 'Hindari area terbuka saat hujan turun.',
      icon: Icons.ac_unit_rounded,
    );
  }
  if (code >= 95) {
    return const WeatherCodeInfo(
      condition: 'Badai Petir',
      tips: 'Sebaiknya tunda aktivitas luar ruangan sampai cuaca membaik.',
      icon: Icons.thunderstorm_rounded,
    );
  }
  return const WeatherCodeInfo(
    condition: 'Cerah Berawan',
    tips: 'Pantau kondisi cuaca sebelum berangkat ke destinasi.',
    icon: Icons.wb_cloudy_outlined,
  );
}
