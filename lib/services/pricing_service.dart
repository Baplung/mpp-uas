/// Aturan harga: diskon rombongan, total booking, dan perbandingan kompetitor.
class PricingService {
  const PricingService._();

  /// Diskon bertingkat berdasarkan jumlah personil.
  /// 1-2 orang: 0%, 3-4 orang: 5%, 5 orang ke atas: 10%.
  static int discountPercentForPax(int pax) {
    if (pax >= 5) return 10;
    if (pax >= 3) return 5;
    return 0;
  }

  static int subtotalFor({required int pricePerPerson, required int pax}) {
    return pricePerPerson * pax;
  }

  static int totalFor({required int pricePerPerson, required int pax}) {
    final discount = discountPercentForPax(pax);
    final subtotal = subtotalFor(pricePerPerson: pricePerPerson, pax: pax);
    return (subtotal * (100 - discount) / 100).round();
  }

  static int discountValueFor({required int pricePerPerson, required int pax}) {
    return subtotalFor(pricePerPerson: pricePerPerson, pax: pax) -
        totalFor(pricePerPerson: pricePerPerson, pax: pax);
  }

  /// Total harga tiap kompetitor untuk jumlah personil yang sama.
  static Map<String, int> competitorTotals({
    required Map<String, int> competitorPrices,
    required int pax,
  }) {
    return competitorPrices.map(
      (platform, price) => MapEntry(platform, price * pax),
    );
  }

  /// Kompetitor dengan total termurah.
  static MapEntry<String, int>? bestCompetitor({
    required Map<String, int> competitorPrices,
    required int pax,
  }) {
    final totals = competitorTotals(
      competitorPrices: competitorPrices,
      pax: pax,
    );
    if (totals.isEmpty) return null;
    return totals.entries.reduce(
      (current, next) => next.value < current.value ? next : current,
    );
  }

  /// Selisih harga LokaTrip dibanding kompetitor termurah (positif = lebih murah).
  static int savingsVsBest({
    required int pricePerPerson,
    required int pax,
    required Map<String, int> competitorPrices,
  }) {
    final best = bestCompetitor(competitorPrices: competitorPrices, pax: pax);
    if (best == null) return 0;
    return best.value - totalFor(pricePerPerson: pricePerPerson, pax: pax);
  }

  /// Perubahan harga dalam persen. Positif berarti harga naik.
  static double priceChangePercent({
    required int oldPrice,
    required int newPrice,
  }) {
    if (oldPrice <= 0) return 0;
    return (newPrice - oldPrice) / oldPrice * 100;
  }
}
