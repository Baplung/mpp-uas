import 'package:flutter_test/flutter_test.dart';
import 'package:uas/models/booking.dart';
import 'package:uas/models/review.dart';
import 'package:uas/models/visit_record.dart';
import 'package:uas/utils/formatters.dart';

void main() {
  group('Format Rupiah', () {
    test('ribuan diberi titik', () {
      expect(formatRupiah(275000), 'Rp 275.000');
      expect(formatRupiah(3850000), 'Rp 3.850.000');
      expect(formatRupiah(50000), 'Rp 50.000');
    });

    test('ringkasan rupiah', () {
      expect(formatRupiahRingkas(425000), '425 rb');
      expect(formatRupiahRingkas(3850000), '3,9 jt');
    });

    test('perubahan persen punya tanda', () {
      expect(formatPerubahanPersen(19.565), '+19,6%');
      expect(formatPerubahanPersen(-20), '-20,0%');
    });
  });

  group('Model Booking', () {
    test('subtotal, diskon, dan round-trip JSON', () {
      final booking = Booking(
        id: 'b1',
        destinationId: 'bromo',
        destinationName: 'Bromo',
        destinationImage: 'assets/images/bromo_choice.jpg',
        location: 'Probolinggo',
        visitDate: DateTime(2026, 12, 1),
        pax: 4,
        pricePerPerson: 275000,
        discountPercent: 5,
        total: 1045000,
        createdAt: DateTime(2026, 11, 20),
      );

      expect(booking.subtotal, 1100000);
      expect(booking.discountValue, 55000);

      final restored = Booking.fromJson(booking.toJson());
      expect(restored.id, 'b1');
      expect(restored.pax, 4);
      expect(restored.total, 1045000);
      expect(restored.visitDate, DateTime(2026, 12, 1));
    });
  });

  group('Model VisitRecord', () {
    test('total dibayar dan round-trip JSON', () {
      final visit = VisitRecord(
        id: 'v1',
        destinationId: 'gudeg',
        destinationName: 'Gudeg Yu Djum',
        destinationImage: 'assets/images/kuliner.jpg',
        visitedAt: DateTime(2025, 8, 17),
        pricePaid: 30000,
        pax: 2,
      );

      expect(visit.totalPaid, 60000);

      final restored = VisitRecord.fromJson(visit.toJson());
      expect(restored.destinationId, 'gudeg');
      expect(restored.pricePaid, 30000);
      expect(restored.totalPaid, 60000);
    });
  });

  group('Model Review', () {
    test('inisial nama dan round-trip JSON', () {
      final review = Review(
        id: 'r1',
        destinationId: 'bromo',
        author: 'Ghazy Praba',
        rating: 5,
        comment: 'Keren!',
        createdAt: DateTime(2026, 11, 1),
        isLocal: true,
      );

      expect(review.initials, 'GP');

      final restored = Review.fromJson(review.toJson());
      expect(restored.author, 'Ghazy Praba');
      expect(restored.rating, 5);
      expect(restored.isLocal, isTrue);
    });

    test('rating di luar rentang di-clamp', () {
      final review = Review.fromJson({
        'id': 'r2',
        'destinationId': 'bromo',
        'author': 'Tamu',
        'rating': 9,
        'comment': 'Ok',
        'createdAt': '2026-11-01T00:00:00.000',
      });
      expect(review.rating, 5);
    });
  });
}
