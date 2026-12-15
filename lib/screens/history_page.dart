import 'package:flutter/material.dart';

import '../data/destinations.dart';
import '../models/booking.dart';
import '../models/user_location.dart';
import '../models/visit_record.dart';
import '../services/pricing_service.dart';
import '../utils/formatters.dart';
import '../widgets/booking_sheet.dart';

/// Tab Riwayat: daftar kunjungan, perbandingan harga, booking mendatang,
/// dan aksi "Booking Lagi".
class HistoryPage extends StatelessWidget {
  final List<Booking> bookings;
  final List<VisitRecord> visits;
  final UserLocation userLocation;
  final ValueChanged<Booking> onBook;

  const HistoryPage({
    super.key,
    required this.bookings,
    required this.visits,
    required this.userLocation,
    required this.onBook,
  });

  List<VisitRecord> get _sortedVisits {
    final sorted = List.of(visits)
      ..sort((a, b) => b.visitedAt.compareTo(a.visitedAt));
    return sorted;
  }

  List<Booking> get _upcomingBookings {
    final upcoming = bookings.where((booking) => booking.isUpcoming).toList()
      ..sort((a, b) => a.visitDate.compareTo(b.visitDate));
    return upcoming;
  }

  int get _totalSpend =>
      visits.fold<int>(0, (sum, visit) => sum + visit.totalPaid);

  String get _favoriteDestination {
    if (visits.isEmpty) return '-';
    final counts = <String, int>{};
    for (final visit in visits) {
      counts.update(
        visit.destinationName,
        (value) => value + 1,
        ifAbsent: () => 1,
      );
    }
    return counts.entries.reduce((a, b) => b.value > a.value ? b : a).key;
  }

  Future<void> _rebook(BuildContext context, VisitRecord visit) async {
    final destination = allDestinations.firstWhere(
      (dest) => dest.id == visit.destinationId,
      orElse: () => allDestinations.first,
    );
    final booking = await showBookingSheet(
      context,
      destination: destination,
      userLocation: userLocation,
      lastVisit: visit,
    );
    if (booking == null || !context.mounted) return;
    onBook(booking);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Booking ${destination.name} untuk ${booking.pax} orang berhasil dibuat.',
        ),
        backgroundColor: const Color(0xFF5B46E8),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final visits = _sortedVisits;
    final upcoming = _upcomingBookings;

    return SafeArea(
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Riwayat & Booking',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF111C2D),
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Pantau harga destinasi yang pernah kamu kunjungi.',
                    style: TextStyle(fontSize: 12, color: Color(0xFF474555)),
                  ),
                  const SizedBox(height: 16),
                  // IntrinsicHeight membuat ketiga kartu sama tinggi, karena
                  // kartu "Favorit" bisa memakai dua baris teks.
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: _statCard(
                            icon: Icons.check_circle_outline_rounded,
                            label: 'Kunjungan',
                            value: '${visits.length}',
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _statCard(
                            icon: Icons.account_balance_wallet_outlined,
                            label: 'Total Belanja',
                            value: formatRupiahRingkas(_totalSpend),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _statCard(
                            icon: Icons.favorite_border_rounded,
                            label: 'Favorit',
                            value: _favoriteDestination,
                            compact: true,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          if (upcoming.isNotEmpty) ...[
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(20, 24, 20, 8),
                child: Text(
                  'Booking Mendatang',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF111C2D),
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate((context, index) {
                  return _bookingCard(upcoming[index]);
                }, childCount: upcoming.length),
              ),
            ),
          ],

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Riwayat Kunjungan',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF111C2D),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${visits.length} catatan',
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF787587),
                    ),
                  ),
                ],
              ),
            ),
          ),

          if (visits.isEmpty)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: Padding(
                padding: EdgeInsets.all(40),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.history_toggle_off_rounded,
                      size: 64,
                      color: Color(0xFFB9B6C9),
                    ),
                    SizedBox(height: 12),
                    Text(
                      'Belum ada riwayat kunjungan',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF474555),
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate((context, index) {
                  return _visitCard(context, visits[index]);
                }, childCount: visits.length),
              ),
            ),
        ],
      ),
    );
  }

  Widget _visitCard(BuildContext context, VisitRecord visit) {
    final destination = allDestinations.firstWhere(
      (dest) => dest.id == visit.destinationId,
      orElse: () => allDestinations.first,
    );
    final currentPrice = destination.priceValue;
    final change = PricingService.priceChangePercent(
      oldPrice: visit.pricePaid,
      newPrice: currentPrice,
    );
    final isIncrease = change > 0;
    final isFlat = change.abs() < 0.05;
    final badgeColor = isFlat
        ? const Color(0xFF787587)
        : isIncrease
        ? const Color(0xFFC62828)
        : const Color(0xFF006C49);
    final badgeBg = isFlat
        ? const Color(0xFFF1F1F6)
        : isIncrease
        ? const Color(0xFFFFEBEE)
        : const Color(0xFFE8F7F0);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.asset(
                  visit.destinationImage,
                  width: 58,
                  height: 58,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      visit.destinationName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF111C2D),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Terakhir: ${formatKunjungan(visit.visitedAt, visit.pax)}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF787587),
                      ),
                    ),
                    Text(
                      'Total dibayar ${formatRupiah(visit.totalPaid)}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF474555),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isFlat
                          ? Icons.remove_rounded
                          : isIncrease
                          ? Icons.trending_up_rounded
                          : Icons.trending_down_rounded,
                      size: 13,
                      color: badgeColor,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      isFlat ? 'Stabil' : formatPerubahanPersen(change),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: badgeColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFF9F9FF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Harga saat itu',
                        style: TextStyle(
                          fontSize: 10,
                          color: Color(0xFF787587),
                        ),
                      ),
                      Text(
                        formatRupiah(visit.pricePaid),
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF474555),
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_rounded,
                  size: 16,
                  color: Color(0xFFB9B6C9),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text(
                        'Harga sekarang',
                        style: TextStyle(
                          fontSize: 10,
                          color: Color(0xFF787587),
                        ),
                      ),
                      Text(
                        formatRupiah(currentPrice),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF4225D0),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  isFlat
                      ? 'Harga belum berubah sejak kunjungan terakhirmu.'
                      : isIncrease
                      ? 'Harga naik ${formatRupiah(currentPrice - visit.pricePaid)} per orang.'
                      : 'Harga turun ${formatRupiah(visit.pricePaid - currentPrice)} per orang.',
                  style: TextStyle(
                    fontSize: 11,
                    color: badgeColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: () => _rebook(context, visit),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF4225D0),
                  side: const BorderSide(color: Color(0xFFC7BFFF)),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  minimumSize: const Size(0, 34),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Booking Lagi',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _bookingCard(Booking booking) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF2F3FF),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFDDD9FF)),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset(
              booking.destinationImage,
              width: 48,
              height: 48,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  booking.destinationName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF111C2D),
                  ),
                ),
                Text(
                  '${formatTanggal(booking.visitDate)} • ${booking.pax} orang',
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF474555),
                  ),
                ),
                Text(
                  'Total ${formatRupiah(booking.total)}'
                  '${booking.discountPercent > 0 ? ' (diskon ${booking.discountPercent}%)' : ''}',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF4225D0),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Text(
              'Akan datang',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: Color(0xFF4225D0),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statCard({
    required IconData icon,
    required String label,
    required String value,
    bool compact = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEDEDF5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: const Color(0xFF5B46E8)),
          const SizedBox(height: 6),
          Text(
            value,
            // Nama destinasi favorit bisa panjang (misalnya "Taman Nasional
            // Bromo Tengger Semeru"), jadi kartu kecil diberi dua baris.
            maxLines: compact ? 2 : 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: compact ? 11 : 15,
              height: 1.25,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF111C2D),
            ),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 10, color: Color(0xFF787587)),
          ),
        ],
      ),
    );
  }
}
