class Itinerary {
  final String id;
  final String destinationId;
  final String destinationName;
  final String destinationImage;
  final String location;
  final DateTime visitDate;
  final String visitTime;
  final int estimatedBudget;
  final String notes;
  bool isCompleted;
  final DateTime createdAt;

  Itinerary({
    required this.id,
    required this.destinationId,
    required this.destinationName,
    required this.destinationImage,
    required this.location,
    required this.visitDate,
    required this.visitTime,
    required this.estimatedBudget,
    required this.notes,
    this.isCompleted = false,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  /// Membaca kembali agenda dari penyimpanan lokal (shared_preferences).
  factory Itinerary.fromJson(Map<String, dynamic> json) {
    return Itinerary(
      id: json['id'] as String,
      destinationId: json['destinationId'] as String? ?? '',
      destinationName: json['destinationName'] as String? ?? '',
      destinationImage: json['destinationImage'] as String? ?? '',
      location: json['location'] as String? ?? '',
      visitDate:
          DateTime.tryParse(json['visitDate'] as String? ?? '') ??
          DateTime.now(),
      visitTime: json['visitTime'] as String? ?? '08:00 WIB',
      estimatedBudget: (json['estimatedBudget'] as num?)?.toInt() ?? 0,
      notes: json['notes'] as String? ?? '',
      isCompleted: json['isCompleted'] as bool? ?? false,
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? ''),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'destinationId': destinationId,
      'destinationName': destinationName,
      'destinationImage': destinationImage,
      'location': location,
      'visitDate': visitDate.toIso8601String(),
      'visitTime': visitTime,
      'estimatedBudget': estimatedBudget,
      'notes': notes,
      'isCompleted': isCompleted,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  String get formattedDate {
    const months = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];
    return '${visitDate.day} ${months[visitDate.month - 1]} ${visitDate.year}';
  }

  String get formattedBudget {
    final buffer = StringBuffer();
    final str = estimatedBudget.toString();
    int count = 0;
    for (int i = str.length - 1; i >= 0; i--) {
      buffer.write(str[i]);
      count++;
      if (count % 3 == 0 && i > 0) {
        buffer.write('.');
      }
    }
    return 'Rp ${buffer.toString().split('').reversed.join('')}';
  }
}
