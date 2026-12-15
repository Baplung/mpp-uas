import 'package:flutter_test/flutter_test.dart';
import 'package:uas/services/pricing_service.dart';

void main() {
  group('Diskon rombongan', () {
    test('1-2 orang tanpa diskon', () {
      expect(PricingService.discountPercentForPax(1), 0);
      expect(PricingService.discountPercentForPax(2), 0);
    });

    test('3-4 orang diskon 5%', () {
      expect(PricingService.discountPercentForPax(3), 5);
      expect(PricingService.discountPercentForPax(4), 5);
    });

    test('5 orang ke atas diskon 10%', () {
      expect(PricingService.discountPercentForPax(5), 10);
      expect(PricingService.discountPercentForPax(12), 10);
    });
  });

  group('Total pembayaran', () {
    test('tanpa diskon', () {
      expect(PricingService.totalFor(pricePerPerson: 275000, pax: 2), 550000);
    });

    test('dengan diskon 5%', () {
      expect(PricingService.totalFor(pricePerPerson: 275000, pax: 4), 1045000);
    });

    test('dengan diskon 10%', () {
      expect(PricingService.totalFor(pricePerPerson: 275000, pax: 5), 1237500);
    });

    test('nilai diskon sesuai selisih subtotal', () {
      const pax = 5;
      const price = 100000;
      final discount = PricingService.discountValueFor(
        pricePerPerson: price,
        pax: pax,
      );
      expect(discount, 50000);
    });
  });

  group('Perbandingan kompetitor', () {
    const competitors = {'Traveloka': 310000, 'Klook': 295000};

    test('total kompetitor dikali jumlah personil', () {
      final totals = PricingService.competitorTotals(
        competitorPrices: competitors,
        pax: 3,
      );
      expect(totals['Traveloka'], 930000);
      expect(totals['Klook'], 885000);
    });

    test('kompetitor termurah terdeteksi', () {
      final best = PricingService.bestCompetitor(
        competitorPrices: competitors,
        pax: 2,
      );
      expect(best?.key, 'Klook');
      expect(best?.value, 590000);
    });

    test('hemat dibanding kompetitor termurah', () {
      // LokaTrip 275.000 x 2 = 550.000 vs Klook 295.000 x 2 = 590.000
      final savings = PricingService.savingsVsBest(
        pricePerPerson: 275000,
        pax: 2,
        competitorPrices: competitors,
      );
      expect(savings, 40000);
    });
  });

  group('Perubahan harga', () {
    test('harga naik dihitung positif', () {
      final change = PricingService.priceChangePercent(
        oldPrice: 230000,
        newPrice: 275000,
      );
      expect(change, closeTo(19.565, 0.01));
    });

    test('harga turun dihitung negatif', () {
      final change = PricingService.priceChangePercent(
        oldPrice: 50000,
        newPrice: 40000,
      );
      expect(change, -20);
    });

    test('harga lama nol tidak menyebabkan pembagian nol', () {
      expect(
        PricingService.priceChangePercent(oldPrice: 0, newPrice: 10000),
        0,
      );
    });
  });
}
