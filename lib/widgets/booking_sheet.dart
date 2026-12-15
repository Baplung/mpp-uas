import 'package:flutter/material.dart';

import '../models/booking.dart';
import '../models/destination.dart';
import '../models/user_location.dart';
import '../models/visit_record.dart';
import '../services/pricing_service.dart';
import '../utils/formatters.dart';

/// Menampilkan bottom sheet booking. Mengembalikan [Booking] jika dikonfirmasi.
Future<Booking?> showBookingSheet(
  BuildContext context, {
  required Destination destination,
  required UserLocation userLocation,
  VisitRecord? lastVisit,
}) {
  return showModalBottomSheet<Booking>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _BookingSheet(
      destination: destination,
      userLocation: userLocation,
      lastVisit: lastVisit,
    ),
  );
}

class _BookingSheet extends StatefulWidget {
  final Destination destination;
  final UserLocation userLocation;
  final VisitRecord? lastVisit;

  const _BookingSheet({
    required this.destination,
    required this.userLocation,
    this.lastVisit,
  });

  @override
  State<_BookingSheet> createState() => _BookingSheetState();
}

class _BookingSheetState extends State<_BookingSheet> {
  static const _maxPax = 12;

  int _pax = 2;
  late DateTime _visitDate;

  @override
  void initState() {
    super.initState();
    _visitDate = DateTime.now().add(const Duration(days: 3));
  }

  Destination get _destination => widget.destination;

  int get _discountPercent => PricingService.discountPercentForPax(_pax);

  int get _total => PricingService.totalFor(
    pricePerPerson: _destination.priceValue,
    pax: _pax,
  );

  int get _subtotal => PricingService.subtotalFor(
    pricePerPerson: _destination.priceValue,
    pax: _pax,
  );

  int get _discountValue => _subtotal - _total;

  int get _savings => PricingService.savingsVsBest(
    pricePerPerson: _destination.priceValue,
    pax: _pax,
    competitorPrices: _destination.competitorPrices,
  );

  MapEntry<String, int>? get _bestCompetitor => PricingService.bestCompetitor(
    competitorPrices: _destination.competitorPrices,
    pax: _pax,
  );

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _visitDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => _visitDate = picked);
  }

  void _confirm() {
    final booking = Booking(
      id: 'booking_${DateTime.now().millisecondsSinceEpoch}',
      destinationId: _destination.id,
      destinationName: _destination.fullName,
      destinationImage: _destination.imagePath,
      location: _destination.location,
      visitDate: _visitDate,
      pax: _pax,
      pricePerPerson: _destination.priceValue,
      discountPercent: _discountPercent,
      total: _total,
      createdAt: DateTime.now(),
    );
    Navigator.pop(context, booking);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.fromLTRB(
        20,
        12,
        20,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFE0E0E0),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Image.asset(
                    _destination.imagePath,
                    width: 56,
                    height: 56,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Booking Destinasi',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF111C2D),
                        ),
                      ),
                      Text(
                        _destination.fullName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF787587),
                        ),
                      ),
                      Text(
                        '${_destination.location} • ${widget.userLocation.formatDistanceTo(_destination.latitude, _destination.longitude)} dari ${widget.userLocation.label}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xFF5B46E8),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            if (widget.lastVisit != null) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF7E6),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFFFE0A3)),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.history_rounded,
                      size: 18,
                      color: Color(0xFF9A6700),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Kamu pernah ke sini ${formatTanggal(widget.lastVisit!.visitedAt)} '
                        'dengan ${formatRupiah(widget.lastVisit!.pricePaid)}/orang.',
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: Color(0xFF6B4E00),
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 18),
            const Text(
              'Tanggal Kunjungan',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Color(0xFF474555),
              ),
            ),
            const SizedBox(height: 6),
            InkWell(
              onTap: _pickDate,
              borderRadius: BorderRadius.circular(14),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFF9F9FF),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFE5E7EB)),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.calendar_month_rounded,
                      color: Color(0xFF5B46E8),
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        formatTanggalLengkap(_visitDate),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Icon(
                      Icons.expand_more_rounded,
                      size: 18,
                      color: Color(0xFF787587),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Jumlah Personil',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF474555),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _discountPercent > 0
                            ? 'Diskon rombongan $_discountPercent% aktif'
                            : 'Tambah 3 orang untuk dapat diskon 5%',
                        style: TextStyle(
                          fontSize: 11,
                          color: _discountPercent > 0
                              ? const Color(0xFF006C49)
                              : const Color(0xFF787587),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFFF2F3FF),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      _stepButton(
                        icon: Icons.remove_rounded,
                        enabled: _pax > 1,
                        onTap: () => setState(() => _pax--),
                      ),
                      SizedBox(
                        width: 42,
                        child: Text(
                          '$_pax',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF111C2D),
                          ),
                        ),
                      ),
                      _stepButton(
                        icon: Icons.add_rounded,
                        enabled: _pax < _maxPax,
                        onTap: () => setState(() => _pax++),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFF9F9FF),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: Column(
                children: [
                  _priceRow(
                    'Harga per orang',
                    formatRupiah(_destination.priceValue),
                  ),
                  const SizedBox(height: 6),
                  _priceRow('Jumlah personil', '$_pax orang'),
                  const SizedBox(height: 6),
                  _priceRow('Subtotal', formatRupiah(_subtotal)),
                  if (_discountValue > 0) ...[
                    const SizedBox(height: 6),
                    _priceRow(
                      'Diskon rombongan ($_discountPercent%)',
                      '-${formatRupiah(_discountValue)}',
                      valueColor: const Color(0xFF006C49),
                    ),
                  ],
                  const Divider(height: 18),
                  Row(
                    children: [
                      const Text(
                        'Total bayar',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF111C2D),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          formatRupiah(_total),
                          textAlign: TextAlign.end,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF4225D0),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),
            Row(
              children: [
                const Icon(
                  Icons.compare_arrows_rounded,
                  size: 18,
                  color: Color(0xFF5B46E8),
                ),
                const SizedBox(width: 6),
                const Expanded(
                  child: Text(
                    'Perbandingan Harga Kompetitor',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF111C2D),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '$_pax orang',
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF787587),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: Column(
                children: [
                  _competitorRow(
                    name: 'LokaTrip',
                    total: _total,
                    isBest: _savings > 0,
                    highlight: true,
                  ),
                  for (final entry in PricingService.competitorTotals(
                    competitorPrices: _destination.competitorPrices,
                    pax: _pax,
                  ).entries)
                    _competitorRow(
                      name: entry.key,
                      total: entry.value,
                      isBest: _bestCompetitor?.key == entry.key,
                    ),
                ],
              ),
            ),
            if (_savings > 0) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F7F0),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.savings_rounded,
                      size: 18,
                      color: Color(0xFF006C49),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Kamu hemat ${formatRupiah(_savings)} dibanding ${_bestCompetitor?.key ?? 'kompetitor'} untuk $_pax orang.',
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: Color(0xFF006C49),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 6),
            const Text(
              'Harga kompetitor merupakan data sampel untuk perbandingan.',
              style: TextStyle(fontSize: 10, color: Color(0xFF9CA3AF)),
            ),

            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _confirm,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF5B46E8),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  'Booking Sekarang • ${formatRupiah(_total)}',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _stepButton({
    required IconData icon,
    required bool enabled,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Icon(
          icon,
          size: 18,
          color: enabled ? const Color(0xFF4225D0) : const Color(0xFFC7C5D2),
        ),
      ),
    );
  }

  Widget _priceRow(String label, String value, {Color? valueColor}) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12, color: Color(0xFF474555)),
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.end,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: valueColor ?? const Color(0xFF111C2D),
            ),
          ),
        ),
      ],
    );
  }

  Widget _competitorRow({
    required String name,
    required int total,
    required bool isBest,
    bool highlight = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: highlight ? const Color(0xFFF2F3FF) : Colors.transparent,
        borderRadius: highlight
            ? const BorderRadius.vertical(top: Radius.circular(16))
            : null,
      ),
      child: Row(
        children: [
          Icon(
            highlight
                ? Icons.travel_explore_rounded
                : Icons.storefront_outlined,
            size: 16,
            color: highlight
                ? const Color(0xFF4225D0)
                : const Color(0xFF787587),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: highlight ? FontWeight.w700 : FontWeight.w500,
                color: const Color(0xFF111C2D),
              ),
            ),
          ),
          if (isBest) ...[
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: const Color(0xFF6CFFBB),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'Termurah',
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF002113),
                ),
              ),
            ),
          ],
          const SizedBox(width: 8),
          Text(
            formatRupiah(total),
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: highlight
                  ? const Color(0xFF4225D0)
                  : const Color(0xFF111C2D),
            ),
          ),
        ],
      ),
    );
  }
}
