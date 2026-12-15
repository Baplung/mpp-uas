import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:uas/data/destinations.dart';

void main() {
  // Permintaan aslab: setiap kategori minimal punya 2 destinasi.
  test('setiap kategori punya minimal 2 destinasi', () {
    final jumlahPerKategori = <String, int>{};
    for (final destinasi in allDestinations) {
      jumlahPerKategori[destinasi.category] =
          (jumlahPerKategori[destinasi.category] ?? 0) + 1;
    }

    const kategoriWajib = ['Alam', 'Pantai', 'Budaya', 'Kuliner', 'Wahana'];
    for (final kategori in kategoriWajib) {
      expect(
        jumlahPerKategori[kategori] ?? 0,
        greaterThanOrEqualTo(2),
        reason: 'Kategori $kategori kurang dari 2 destinasi',
      );
    }
  });

  test('id destinasi unik dan file gambar benar-benar ada', () {
    final daftarId = allDestinations.map((d) => d.id).toSet();
    expect(
      daftarId.length,
      allDestinations.length,
      reason: 'Ada id destinasi yang dobel',
    );

    for (final destinasi in allDestinations) {
      expect(
        File(destinasi.imagePath).existsSync(),
        isTrue,
        reason: 'File gambar tidak ditemukan: ${destinasi.imagePath}',
      );
    }
  });

  test('koordinat dan harga semua destinasi masuk akal', () {
    for (final destinasi in allDestinations) {
      expect(
        destinasi.latitude,
        inInclusiveRange(-11, 6),
        reason: 'Latitude ${destinasi.name} di luar Indonesia',
      );
      expect(
        destinasi.longitude,
        inInclusiveRange(95, 141),
        reason: 'Longitude ${destinasi.name} di luar Indonesia',
      );
      expect(
        destinasi.priceValue,
        greaterThan(0),
        reason: 'Harga ${destinasi.name} harus lebih dari 0',
      );
    }
  });
}
