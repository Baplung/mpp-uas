/// Data pemesanan (booking) destinasi beserta rincian harga per personil.
class Booking {
  final String id;
  final String destinationId;
  final String destinationName;
  final String destinationImage;
  final String location;
  final DateTime visitDate;
  final int pax;
  final int pricePerPerson;
  final int discountPercent;
  final int total;
  final DateTime createdAt;

  const Booking({
    required this.id,
    required this.destinationId,
    required this.destinationName,
    required this.destinationImage,
    required this.location,
    required this.visitDate,
    required this.pax,
    required this.pricePerPerson,
    required this.discountPercent,
    required this.total,
    required this.createdAt,
  });

  int get subtotal => pricePerPerson * pax;

  int get discountValue => subtotal - total;

  bool get isUpcoming =>
      visitDate.isAfter(DateTime.now().subtract(const Duration(days: 1)));

  double get discountFraction => discountPercent / 100;

  Map<String, dynamic> toJson() => {
    'id': id,
    'destinationId': destinationId,
    'destinationName': destinationName,
    'destinationImage': destinationImage,
    'location': location,
    'visitDate': visitDate.toIso8601String(),
    'pax': pax,
    'pricePerPerson': pricePerPerson,
    'discountPercent': discountPercent,
    'total': total,
    'createdAt': createdAt.toIso8601String(),
  };

  factory Booking.fromJson(Map<String, dynamic> json) {
    return Booking(
      id: json['id']?.toString() ?? '',
      destinationId: json['destinationId']?.toString() ?? '',
      destinationName: json['destinationName']?.toString() ?? '',
      destinationImage: json['destinationImage']?.toString() ?? '',
      location: json['location']?.toString() ?? '',
      visitDate:
          DateTime.tryParse(json['visitDate']?.toString() ?? '') ??
          DateTime.now(),
      pax: (json['pax'] as num?)?.toInt() ?? 1,
      pricePerPerson: (json['pricePerPerson'] as num?)?.toInt() ?? 0,
      discountPercent: (json['discountPercent'] as num?)?.toInt() ?? 0,
      total: (json['total'] as num?)?.toInt() ?? 0,
      createdAt:
          DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
          DateTime.now(),
    );
  }
}
