/// Catatan kunjungan yang sudah pernah dilakukan pengguna.
class VisitRecord {
  final String id;
  final String destinationId;
  final String destinationName;
  final String destinationImage;
  final DateTime visitedAt;
  final int pricePaid;
  final int pax;

  const VisitRecord({
    required this.id,
    required this.destinationId,
    required this.destinationName,
    required this.destinationImage,
    required this.visitedAt,
    required this.pricePaid,
    required this.pax,
  });

  int get totalPaid => pricePaid * pax;

  Map<String, dynamic> toJson() => {
    'id': id,
    'destinationId': destinationId,
    'destinationName': destinationName,
    'destinationImage': destinationImage,
    'visitedAt': visitedAt.toIso8601String(),
    'pricePaid': pricePaid,
    'pax': pax,
  };

  factory VisitRecord.fromJson(Map<String, dynamic> json) {
    return VisitRecord(
      id: json['id']?.toString() ?? '',
      destinationId: json['destinationId']?.toString() ?? '',
      destinationName: json['destinationName']?.toString() ?? '',
      destinationImage: json['destinationImage']?.toString() ?? '',
      visitedAt:
          DateTime.tryParse(json['visitedAt']?.toString() ?? '') ??
          DateTime.now(),
      pricePaid: (json['pricePaid'] as num?)?.toInt() ?? 0,
      pax: (json['pax'] as num?)?.toInt() ?? 1,
    );
  }
}
