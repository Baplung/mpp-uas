import 'package:flutter_test/flutter_test.dart';
import 'package:uas/models/weather.dart';

void main() {
  group('Pemetaan kode cuaca WMO', () {
    test('kode 0 adalah cerah', () {
      final info = describeWeatherCode(0);
      expect(info.condition, 'Cerah');
      expect(info.tips, isNotEmpty);
    });

    test('kode 45/48 adalah kabut', () {
      expect(describeWeatherCode(45).condition, 'Kabut');
      expect(describeWeatherCode(48).condition, 'Kabut');
    });

    test('kode 61-67 adalah hujan', () {
      expect(describeWeatherCode(61).condition, 'Hujan');
      expect(describeWeatherCode(65).condition, 'Hujan');
    });

    test('kode 95 ke atas adalah badai petir', () {
      expect(describeWeatherCode(95).condition, 'Badai Petir');
      expect(describeWeatherCode(99).condition, 'Badai Petir');
    });

    test('kode tidak dikenal tetap punya fallback', () {
      final info = describeWeatherCode(123);
      expect(info.condition, isNotEmpty);
      expect(info.icon, isNotNull);
    });
  });

  group('Parsing respons Open-Meteo', () {
    test('membaca temperature_2m dan weather_code', () {
      final data = WeatherData.fromOpenMeteo({
        'current': {'temperature_2m': 14.3, 'weather_code': 45},
      });

      expect(data.temperatureC, 14.3);
      expect(data.code, 45);
      expect(data.condition, 'Kabut');
      expect(data.isFallback, isFalse);
      expect(data.temperatureLabel, '14°C');
    });

    test('data kosong memakai nilai aman', () {
      final data = WeatherData.fromOpenMeteo(const {});
      expect(data.temperatureC, 28);
      expect(data.code, 0);
      expect(data.summary, contains('°C'));
    });
  });
}
